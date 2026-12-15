#!/usr/bin/env python3
"""Apply an exact signed panel release on request from a locally approved Controller."""
import argparse
import base64
import fcntl
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import secrets
import subprocess
import tempfile
import time
import urllib.request

SPEC = importlib.util.spec_from_file_location(
    "bifrost_signed_updater", Path(__file__).with_name("automatic-panel-updates.py")
)
updater = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(updater)

UNIT = "bifrost-linked-panel-update"
KEY_ID = re.compile(r"ed25519-sha256:[a-f0-9]{64}")
UUID = re.compile(r"[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}")
SIGNED_FIELDS = (
    "purpose", "requestId", "controllerId", "nodeId", "hostId", "keyId",
    "channel", "installed", "target", "issuedAt", "expiresAt",
)


def read_json(path):
    contents = updater.protected(path).read_bytes()
    if len(contents) > 8192:
        raise ValueError("Oversized local updater state.")
    return json.loads(contents)


def write_json(path, value):
    updater.write_private(path, (json.dumps(value, separators=(",", ":")) + "\n").encode())


def current_install(root):
    values = updater.environment(root)
    if values.get("BIFROST_HTTP_BIND", "127.0.0.1") not in ("127.0.0.1", ""):
        raise ValueError("Instance updater requires the installer’s private IPv4 loopback service.")
    port = int(values.get("BIFROST_HTTP_PORT", "8080") or "8080")
    if not 1 <= port <= 65535:
        raise ValueError("Invalid loopback port.")
    return values["BIFROST_VERSION"], port


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, request, file, code, msg, headers, target):
        raise ValueError("The loopback updater service redirected the request.")


def exchange(port, token, installed, channel, target=None, outcome=None, diagnostics=None):
    report = {"installed": installed, "channel": channel, "target": target}
    if diagnostics is not None:
        report["diagnostics"] = diagnostics
    if outcome is not None:
        report["outcome"] = {"requestId": outcome["requestId"], "state": outcome["state"]}
    request = urllib.request.Request(
        f"http://127.0.0.1:{port}/api/platform/linked-panel-update",
        data=json.dumps(report).encode(), method="POST",
        headers={"Authorization": f"Bearer {token}", "Content-Type": "application/json"},
    )
    opener = urllib.request.build_opener(urllib.request.ProxyHandler({}), NoRedirect())
    with opener.open(request, timeout=10) as response:
        data = response.read(8193)
    if not data or len(data) > 8192:
        raise ValueError("Invalid loopback updater response.")
    return json.loads(data)


def pin_identity(identity, expected_key_id):
    if not isinstance(identity, dict) or set(identity) != {"controllerId", "nodeId", "hostId", "keyId", "publicKey"}:
        raise ValueError("The local panel has no trusted parent Controller identity.")
    if any(not isinstance(identity[key], str) or not UUID.fullmatch(identity[key])
           for key in ("controllerId", "nodeId", "hostId")):
        raise ValueError("Invalid Instance identity.")
    pem = identity["publicKey"]
    if not isinstance(pem, str) or len(pem) > 512 or "PRIVATE" in pem:
        raise ValueError("Invalid parent Controller key.")
    der = subprocess.run(
        ["openssl", "pkey", "-pubin", "-outform", "DER"],
        input=pem.encode(), capture_output=True, check=True, timeout=15,
    ).stdout
    actual = "ed25519-sha256:" + hashlib.sha256(der).hexdigest()
    if (len(der) != 44 or not der.startswith(bytes.fromhex("302a300506032b6570032100"))
            or actual != expected_key_id or identity["keyId"] != expected_key_id):
        raise ValueError("The local pairing key differs from the approved Controller key.")
    return identity


def checked_request(value, pin, installed, channel, target, last_issued, now=None):
    if not isinstance(value, dict) or set(value) != {"payload", "signature"}:
        return None
    payload = value["payload"]
    signature = value["signature"]
    now = time.time_ns() // 1_000_000 if now is None else now
    if (not isinstance(payload, dict) or set(payload) != set(SIGNED_FIELDS)
            or not isinstance(signature, str) or not re.fullmatch(r"[A-Za-z0-9_-]{86}", signature)
            or not isinstance(payload["requestId"], str) or not UUID.fullmatch(payload["requestId"])
            or payload["purpose"] != "bifrost-instance-panel-update-v1"
            or any(payload[key] != pin[key] for key in ("controllerId", "nodeId", "hostId", "keyId"))
            or not target or payload["target"] != target or payload["installed"] != installed
            or payload["channel"] != channel or type(payload["issuedAt"]) is not int
            or type(payload["expiresAt"]) is not int
            or not last_issued < payload["issuedAt"] <= now + 30_000
            or payload["expiresAt"] <= now or payload["expiresAt"] != payload["issuedAt"] + 15 * 60_000):
        return None
    if updater.version(target, channel) <= updater.version(installed, channel):
        return None
    return verify_payload(payload, signature, pin, SIGNED_FIELDS)


def verify_payload(payload, signature, pin, fields):
    body = json.dumps([payload[key] for key in fields], separators=(",", ":")).encode()
    with tempfile.TemporaryDirectory(prefix="bifrost-verify-intent-") as scratch:
        key_file, data_file, sig_file = (Path(scratch) / name for name in ("parent.pem", "intent", "signature"))
        key_file.write_text(pin["publicKey"], encoding="ascii")
        data_file.write_bytes(body)
        sig_file.write_bytes(base64.urlsafe_b64decode(signature + "=="))
        valid = subprocess.run(
            ["openssl", "pkeyutl", "-verify", "-pubin", "-inkey", str(key_file),
             "-rawin", "-in", str(data_file), "-sigfile", str(sig_file)],
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=15,
        )
    return payload if valid.returncode == 0 else None


def configure(root, enabled, channel=None, key_id=None):
    units = Path.home() / ".config/systemd/user"
    for directory in (Path.home() / ".config", units.parent, units):
        directory.mkdir(mode=0o700, exist_ok=True)
        updater.protected(directory, True)
    bridge = updater.protected(root / "panel-updater", True) / "bridge.json"
    policy = root / "linked-update-policy.json"
    if not enabled:
        if policy.exists():
            current = read_json(policy)
            write_json(policy, {"enabled": False, "channel": current["channel"]})
        if bridge.exists():
            updater.protected(bridge).unlink()
        timer = units / f"{UNIT}.timer"
        if timer.exists():
            subprocess.run(["systemctl", "--user", "disable", "--now", timer.name], check=True, timeout=30)
        return
    if not key_id or not KEY_ID.fullmatch(key_id):
        raise ValueError("Provide the parent Controller’s Ed25519 key fingerprint.")
    if policy.exists() and read_json(policy).get("enabled") is True:
        raise ValueError("Disable the previous local policy before replacing its pairing.")
    installed, port = current_install(root)
    updater.version(installed, channel)
    token = secrets.token_urlsafe(48)
    write_json(bridge, {"token": token})
    # The installation root is mode 0700. Only the Control Plane mounts this
    # directory, read-only, and its non-root container UID reads the token file.
    bridge.chmod(0o644)
    try:
        identity = pin_identity(exchange(port, token, installed, channel)["identity"], key_id)
        write_json(root / "linked-update-identity.json", identity)
        driver = updater.protected(root / "scripts/linked-panel-updates.py")
        if any(ord(char) < 32 for char in str(driver)):
            raise ValueError("Invalid path for systemd.")
        quoted = '"' + str(driver).replace("\\", "\\\\").replace('"', '\\"').replace("%", "%%").replace("$", "$$") + '"'
        service = (
            "[Unit]\nDescription=Bifrost paired Instance panel updater\n"
            f"[Service]\nType=oneshot\nExecStart=/usr/bin/python3 {quoted} poll\n"
            "TimeoutStartSec=70min\nUMask=0077\nNoNewPrivileges=yes\n"
        )
        timer = (
            "[Unit]\nDescription=Check for requested Bifrost panel updates\n"
            "[Timer]\nOnBootSec=30s\nOnUnitInactiveSec=60s\nAccuracySec=10s\n"
            "[Install]\nWantedBy=timers.target\n"
        )
        updater.write_private(units / f"{UNIT}.service", service.encode())
        updater.write_private(units / f"{UNIT}.timer", timer.encode())
        write_json(policy, {"enabled": True, "channel": channel})
        subprocess.run(["systemctl", "--user", "daemon-reload"], check=True, timeout=30)
        subprocess.run(["systemctl", "--user", "enable", "--now", f"{UNIT}.timer"], check=True, timeout=30)
    except Exception:
        write_json(policy, {"enabled": False, "channel": channel})
        updater.protected(bridge).unlink(missing_ok=True)
        raise


MAINTENANCE_FIELDS = SIGNED_FIELDS[:8] + ("action", "argument", "expectedRetention", "issuedAt", "expiresAt")
CHECK_ERRORS = (ValueError, OSError, subprocess.SubprocessError, TypeError, KeyError, AttributeError)


def checked_maintenance(value, pin, installed, channel, last_issued, now=None):
    if not isinstance(value, dict) or set(value) != {"payload", "signature"}:
        return None
    p, signature = value["payload"], value["signature"]
    now = time.time_ns() // 1_000_000 if now is None else now
    if (not isinstance(p, dict) or set(p) != set(MAINTENANCE_FIELDS)
            or not isinstance(signature, str) or not re.fullmatch(r"[A-Za-z0-9_-]{86}", signature)
            or p["purpose"] != "bifrost-panel-maintenance-v1"
            or not isinstance(p["requestId"], str) or not UUID.fullmatch(p["requestId"])
            or any(p[k] != pin[k] for k in ("controllerId", "nodeId", "hostId", "keyId"))
            or p["installed"] != installed or p["channel"] != channel
            or type(p["issuedAt"]) is not int or type(p["expiresAt"]) is not int
            or not last_issued < p["issuedAt"] <= now + 30_000 or p["expiresAt"] <= now
            or p["expiresAt"] != p["issuedAt"] + 900_000
            or type(p["expectedRetention"]) is not int or not isinstance(p["argument"], str)):
        return None
    action, argument = p["action"], p["argument"]
    if action == "check":
        if argument != "" or p["expectedRetention"] != 0:
            return None
    elif not (2 <= p["expectedRetention"] <= 10 and (
            (action == "archive" and updater.recovery.CHECKPOINT_ID.fullmatch(argument))
            or (action == "retention" and re.fullmatch(r"[2-9]|10", argument)))):
        return None
    return verify_payload(p, signature, pin, MAINTENANCE_FIELDS)


def readiness(root, installed, channel, force=False):
    """Keep contact time distinct from release checks, including failed checks."""
    path = root / "linked-readiness.json"
    cached = read_json(path) if path.exists() else {}
    now = time.time_ns() // 1_000_000
    same = cached.get("installed") == installed and cached.get("channel") == channel
    delay = 300_000 if cached.get("reason") else 900_000
    if force or not same or not 0 <= now - cached.get("checkedAt", 0) < delay:
        target = reason = None
        success = cached.get("successfulAt") if same else None
        try:
            updater.check(root, linked=True)
            status = read_json(root / "linked-update-check.json")
            if status["installed"] != installed or status["channel"] != channel or status["event"] not in ("ready", "current"):
                raise ValueError("Local update state changed.")
            target = status.get("target")
            success = now
        except CHECK_ERRORS as error:
            reason = updater.failure_code(error)
        cached = dict(installed=installed, channel=channel, checkedAt=now, successfulAt=success, target=target, reason=reason)
        write_json(path, cached)
    info = {key: cached[key] for key in ("checkedAt", "successfulAt", "reason")}
    try:
        info["checkpoints"] = updater.recovery.inventory(root)
    except CHECK_ERRORS as error:
        info["checkpoints"] = None
        info["reason"] = "recovery-required" if updater.failure_code(error) == "recovery-required" else "checkpoint-review-required"
    return (None if info["reason"] else cached["target"]), info


def maintain(root, operation, policy, pin):
    engine = updater.recovery
    with engine.installation_lock(root, inherit=False):
        if (read_json(root / "linked-update-policy.json") != policy
                or read_json(root / "linked-update-identity.json") != pin
                or current_install(root)[0] != operation["installed"]
                or operation["expiresAt"] <= time.time_ns() // 1_000_000
                or engine.inventory(root)["retain"] != operation["expectedRetention"]):
            raise ValueError("Review retained checkpoints.")
        if operation["action"] == "archive":
            engine.archive_checkpoints(root, selected=operation["argument"])
        elif operation["action"] == "retention":
            engine.atomic_json(root / "checkpoint-retention.json", int(operation["argument"]))


def report_result(info, receipt):
    if receipt:
        info["result"] = {key: receipt[key] for key in ("requestId", "state", "reason")}
    return info


def journal_completed(root):
    journal = root / "update-journal.json"
    return journal.exists() and read_json(journal).get("phase") == "complete"


def poll(root):
    policy_file = root / "linked-update-policy.json"
    policy = read_json(policy_file)
    if policy.get("enabled") is not True:
        return
    installed, port = current_install(root)
    token = read_json(root / "panel-updater/bridge.json")["token"]
    pin = read_json(root / "linked-update-identity.json")
    channel = policy["channel"]
    receipt_path = root / "linked-update-receipt.json"
    receipt = read_json(receipt_path) if receipt_path.exists() else None
    if receipt and receipt["state"] == "applying":
        receipt["state"] = "applied" if installed == receipt["target"] and journal_completed(root) else "failed"
        write_json(receipt_path, receipt)
    maintenance_path = root / "linked-maintenance-receipt.json"
    previous = read_json(maintenance_path) if maintenance_path.exists() else None
    target, info = readiness(root, installed, channel)
    report_result(info, previous)
    received = exchange(port, token, installed, channel, target, receipt, info)
    if received.get("identity") != pin:
        raise ValueError("Instance pairing has changed; approve a new link locally.")
    operation = checked_maintenance(received.get("maintenance"), pin, installed, channel,
                                    previous["issuedAt"] if previous else -1)
    if operation and not received.get("request"):
        # Reserve before mutation. An interrupted action cannot be replayed.
        result = dict(requestId=operation["requestId"], issuedAt=operation["issuedAt"],
                      state="failed", reason="maintenance-interrupted")
        write_json(maintenance_path, result)
        reason = None
        if operation["action"] != "check":
            try:
                maintain(root, operation, policy, pin)
            except CHECK_ERRORS as error:
                reason = updater.failure_code(error)
        target, info = readiness(root, installed, channel, force=True)
        if operation["action"] == "check":
            reason = info["reason"]
        result.update(state="failed" if reason else "done", reason=reason)
        write_json(maintenance_path, result)
        exchange(port, token, installed, channel, target, receipt, report_result(info, result))
        return
    payload = checked_request(
        received.get("request"), pin, installed, channel, target, receipt["issuedAt"] if receipt else -1,
    )
    if payload is None:
        return

    def before_apply(still_installed, exact_target, local_channel):
        if read_json(policy_file) != policy or read_json(root / "linked-update-identity.json") != pin:
            raise ValueError("Local linked-update authority changed during preflight.")
        latest = exchange(port, token, still_installed, local_channel, exact_target, receipt, info)
        if latest.get("identity") != pin or latest.get("request") != received["request"]:
            raise ValueError("Request was withdrawn or expired during preflight.")
        if checked_request(latest["request"], pin, still_installed, local_channel, exact_target,
                           receipt["issuedAt"] if receipt else -1) is None:
            raise ValueError("Panel update request expired during local preflight.")
        applying = {key: payload[key] for key in ("requestId", "issuedAt", "target")}
        applying["state"] = "applying"
        write_json(receipt_path, applying)
        exchange(port, token, still_installed, local_channel, exact_target, applying, info)

    updater.check(root, apply=True, linked=True, exact_target=target, before_apply=before_apply)
    new_install, _ = current_install(root)
    applied = read_json(receipt_path)
    if new_install != payload["target"] or not journal_completed(root):
        raise ValueError("The Instance could not confirm the completed update and its saved checkpoint.")
    applied["state"] = "applied"
    write_json(receipt_path, applied)
    next_target, updated = readiness(root, new_install, channel, force=True)
    exchange(port, token, new_install, channel, next_target, applied, report_result(updated, previous))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=("enable", "disable", "poll", "status"))
    parser.add_argument("--channel", choices=("stable", "testing"))
    parser.add_argument("--controller-key-id")
    args = parser.parse_args()
    if os.getuid() == 0:
        raise ValueError("Use the non-root bifrost service account.")
    root = Path.home() / ".local/share/bifrost"
    updater.environment(root)
    if args.command == "enable":
        if not args.channel:
            parser.error("enable requires --channel.")
        configure(root, True, args.channel, args.controller_key_id)
    elif args.command == "disable":
        configure(root, False)
    elif args.command == "status":
        for path in (root / "linked-update-policy.json", root / "linked-update-receipt.json", root / "linked-readiness.json", root / "linked-maintenance-receipt.json"):
            if path.exists():
                print(json.dumps(read_json(path)))
    else:
        fd = os.open(root / "automatic-update.lock", os.O_RDWR | os.O_CREAT | os.O_NOFOLLOW, 0o600)
        with os.fdopen(fd, "r+") as lock:
            updater.protected(root / "automatic-update.lock")
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            poll(root)


if __name__ == "__main__":
    try:
        main()
    except Exception as error:
        raise SystemExit(f"Linked panel updater needs attention ({updater.failure_code(error)}). Review local status and checkpoints.")
