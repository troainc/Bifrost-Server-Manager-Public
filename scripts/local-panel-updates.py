"""Process a single local administrator request. Never enable scheduled upgrades."""
import fcntl
import hashlib
import hmac
import importlib.util
import json
import os
from pathlib import Path
import re
import secrets
import subprocess
import sys
import time
import urllib.error
import urllib.request

spec = importlib.util.spec_from_file_location("local_bridge", Path(__file__).with_name("linked-panel-updates.py"))
bridge = importlib.util.module_from_spec(spec)
spec.loader.exec_module(bridge)
updater = bridge.updater
UNIT = "bifrost-local-panel-update"
UUID = re.compile(r"[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}")
STAGES = {"downloading", "verifying", "staging-images", "loading-images", "checkpointing",
          "checkpoint-after-staging", "checkpoint-saved", "restarting"}


def now():
    return time.time_ns() // 1000000


def allowed(root):
    values = updater.environment(root)
    linked = root / "linked-update-policy.json"
    return (values.get("BIFROST_NODE_ROLE") == "instance" and
            not (linked.exists() and bridge.read_json(linked).get("enabled") is True))


def share(root, name, value):
    # The panel gets read-only access to this directory inside a 0700 installation.
    path = updater.protected(root / "panel-updater", True) / name
    bridge.write_json(path, value)
    path.chmod(0o644)


def configure(root, *, preserve_disabled=False):
    if not allowed(root):
        return
    # A non-interactive install or repair may not inherit a login session.
    runtime = f"/run/user/{os.getuid()}"
    os.environ.setdefault("XDG_RUNTIME_DIR", runtime)
    os.environ.setdefault("DBUS_SESSION_BUS_ADDRESS", "unix:path=" + runtime + "/bus")
    units = Path.home() / ".config/systemd/user"
    for directory in (Path.home() / ".config", units.parent, units):
        directory.mkdir(mode=0o700, exist_ok=True)
        updater.protected(directory, True)
    timer_path = units / (UNIT + ".timer")
    if preserve_disabled and timer_path.exists():
        updater.protected(timer_path)
        enabled = subprocess.run(["systemctl", "--user", "is-enabled", "--quiet", UNIT + ".timer"], timeout=15)
        if enabled.returncode:
            return
    driver = updater.protected(root / "scripts/local-panel-updates.py")
    if not re.fullmatch(r"[/A-Za-z0-9._-]+", str(driver)):
        raise ValueError("Unsupported systemd path.")
    credential = root / "panel-updater/local-key.json"
    if not credential.exists():
        share(root, credential.name, {"key": secrets.token_hex(32)})
    else:
        updater.protected(credential)
    service = (
        "[Unit]\nDescription=Check for a local Bifrost administrator request\n"
        f"[Service]\nType=oneshot\nExecStart=/usr/bin/python3 -B {driver} poll\n"
        "TimeoutStartSec=70min\nUMask=0077\nNoNewPrivileges=yes\n"
    )
    timer = (
        "[Unit]\nDescription=Listen for local Bifrost panel requests\n"
        "[Timer]\nOnActiveSec=2s\nOnUnitInactiveSec=15s\nAccuracySec=1s\n"
        "[Install]\nWantedBy=timers.target\n"
    )
    for suffix, data in (("service", service), ("timer", timer)):
        updater.write_private(units / (UNIT + "." + suffix), data.encode())
    subprocess.run(["systemctl", "--user", "daemon-reload"], check=True, timeout=30)
    subprocess.run(["systemctl", "--user", "enable", "--now", UNIT + ".timer"], check=True, timeout=30)


def exchange(root, installed, phase, request_id=""):
    # Authenticate both ends without sending the local secret to a loopback listener.
    actual, port = bridge.current_install(root)
    if not allowed(root) or installed != actual:
        raise ValueError("Local update authority changed.")
    key = bytes.fromhex(bridge.read_json(root / "panel-updater/local-key.json")["key"])
    nonce = secrets.token_hex(32)
    challenge = "|".join((nonce, phase, installed, request_id))
    def mac(message):
        return hmac.new(key, message.encode(), hashlib.sha256).hexdigest()
    body = dict(nonce=nonce, phase=phase, installed=installed, id=request_id, proof=mac(challenge))
    req = urllib.request.Request(f"http://127.0.0.1:{port}/api/platform/local-panel-update",
                                 data=json.dumps(body).encode(), headers={"Content-Type": "application/json"})
    client = urllib.request.build_opener(urllib.request.ProxyHandler({}), bridge.NoRedirect())
    with client.open(req, timeout=10) as response:
        raw = response.read(2049)
    if len(raw) > 2048:
        raise ValueError("Oversized response.")
    reply = json.loads(raw)
    payload = reply["payload"]
    if not hmac.compare_digest(mac(challenge + "|" + payload), reply["proof"]):
        raise ValueError("Unverified response.")
    return json.loads(payload)


def validate(intent, installed):
    if set(intent) != {"id", "installed", "target", "channel", "expires"} or not UUID.fullmatch(intent["id"]):
        raise ValueError("Invalid request.")
    channel = intent["channel"]
    if (intent["installed"] != installed or channel not in ("stable", "testing")
            or not now() < intent["expires"] <= now() + 300000
            or updater.version(intent["target"], channel) <= updater.version(installed, channel)):
        raise ValueError("Stale or incompatible request.")


def stage(root, request_id, marker):
    if marker not in STAGES or not UUID.fullmatch(request_id):
        raise ValueError("Invalid stage.")
    receipt = bridge.read_json(root / "panel-updater/local-status.json")
    if receipt["id"] != request_id or receipt["state"] in ("failed", "applied"):
        raise ValueError("Request changed.")
    share(root, "local-status.json", dict(receipt, state=marker, at=now()))


def poll(root):
    if not allowed(root):
        return
    installed, _ = bridge.current_install(root)
    try:
        intent = exchange(root, installed, "poll")
    except urllib.error.HTTPError as error:
        # The timer can start before first-run license activation. No request
        # can be authorized while the panel requires activation.
        if error.code == 402:
            return
        raise
    if intent is None:
        return
    validate(intent, installed)
    request_id = intent["id"]
    target = intent["target"]
    def record(state, reason=None):
        share(root, "local-status.json", dict(id=request_id, target=target, installed=installed,
                                              state=state, reason=reason, at=now()))
    def confirm(current, selected, channel):
        validate(intent, current)
        if (selected != target or channel != intent["channel"] or
                exchange(root, current, "confirm", request_id) != intent):
            raise ValueError("Request no longer active.")
        record("downloading")
    record("preflight")
    try:
        updater.check(root, apply=True, exact_target=target, before_apply=confirm,
                      local_request=(request_id, intent["channel"]))
        if updater.environment(root).get("BIFROST_VERSION") != target:
            raise ValueError("Requested update did not complete.")
    except Exception as error:
        record("failed", updater.failure_code(error))
        raise
    record("applied")


def main():
    os.umask(0o077)
    root = updater.protected(Path.home() / ".local/share/bifrost", True)
    if os.getuid() == 0:
        raise ValueError("Run as the panel account.")
    if sys.argv[1:] in (["configure"], ["upgrade"]):
        configure(root, preserve_disabled=sys.argv[1] == "upgrade")
    elif sys.argv[1:2] == ["stage"] and len(sys.argv) == 4:
        stage(root, *sys.argv[2:])
    elif sys.argv[1:] == ["poll"]:
        fd = os.open(root / "automatic-update.lock", os.O_RDWR | os.O_CREAT | os.O_NOFOLLOW, 0o600)
        try:
            updater.protected(root / "automatic-update.lock")
            fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
            poll(root)
        finally:
            os.close(fd)
    else:
        raise SystemExit("Use configure or poll.")


if __name__ == "__main__":
    try:
        main()
    except BlockingIOError:
        # Another updater owns the lock. A later poll can still pick up a live request.
        if sys.argv[1:] != ["poll"]:
            raise
    except Exception as error:
        raise SystemExit("Local panel update needs attention (" + updater.failure_code(error) + ").")
