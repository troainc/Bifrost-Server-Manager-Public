import base64
import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from uuid import uuid4

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location("linked", ROOT / "scripts/linked-panel-updates.py")
linked = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(linked)


class LinkedPanelUpdates(unittest.TestCase):
    def setUp(self):
        self.fixture = tempfile.TemporaryDirectory()
        self.addCleanup(self.fixture.cleanup)
        self.root = Path(self.fixture.name)
        self.key = self.root / "fixture.pem"
        subprocess.run(["openssl", "genpkey", "-algorithm", "ed25519", "-out", str(self.key)], check=True)
        public = subprocess.run(
            ["openssl", "pkey", "-in", str(self.key), "-pubout"], check=True, capture_output=True,
        ).stdout.decode("ascii")
        der = subprocess.run(
            ["openssl", "pkey", "-pubin", "-outform", "DER"], input=public.encode(), check=True, capture_output=True,
        ).stdout
        self.pin = {
            "publicKey": public, "keyId": "ed25519-sha256:" + hashlib.sha256(der).hexdigest(),
            **{key: str(uuid4()) for key in ("controllerId", "nodeId", "hostId")},
        }
        self.now = 1796918400000
        self.current = "v0.1.0-installtest.54"
        self.target = "v0.1.0-alpha.56.13"
        self.payload = {
            **{key: self.pin[key] for key in ("controllerId", "nodeId", "hostId", "keyId")},
            "purpose": "bifrost-instance-panel-update-v1", "requestId": str(uuid4()),
            "channel": "testing", "installed": self.current, "target": self.target,
            "issuedAt": self.now, "expiresAt": self.now + 15 * 60_000,
        }

    def sign(self, payload, fields=linked.SIGNED_FIELDS):
        message = self.root / "intent.json"
        message.write_bytes(json.dumps([payload[key] for key in fields], separators=(",", ":")).encode())
        sig = subprocess.run(
            ["openssl", "pkeyutl", "-sign", "-inkey", str(self.key), "-rawin", "-in", str(message)],
            check=True, capture_output=True,
        ).stdout
        return {"payload": payload, "signature": base64.urlsafe_b64encode(sig).decode().rstrip("=")}

    def verify(self, value, pin=None, last=-1, now=None, target=None):
        return linked.checked_request(value, pin or self.pin, self.current, "testing",
                                      target or self.target, last, self.now if now is None else now)

    def test_maintenance_accepts_only_signed_paired_bounded_operations(self):
        fields = linked.MAINTENANCE_FIELDS
        scope = {k: self.payload[k] for k in fields if k in self.payload}
        scope.update(purpose="bifrost-panel-maintenance-v1", action="archive",
                     argument="20261210T120000Z-112233445566", expectedRetention=3)
        def verify(op, last=-1):
            signed = self.sign(op, fields)
            return linked.checked_maintenance(signed, self.pin, self.current, "testing", last, self.now)
        self.assertEqual(verify(scope), scope)
        self.assertIsNone(verify(scope, self.now))
        for change in [dict(argument="../folder"), dict(action="delete"), dict(action="retention", argument="1"),
                       dict(action="retention", argument="11"), dict(hostId=str(uuid4())), dict(expiresAt=self.now)]:
            self.assertIsNone(verify(dict(scope, **change)))
        for op in [dict(scope, action="check", argument="", expectedRetention=0), dict(scope, action="retention", argument="5")]:
            self.assertEqual(verify(op), op)
        altered = self.sign(scope, fields)
        altered["payload"] = dict(scope, argument="20261211T120000Z-112233445566")
        self.assertIsNone(linked.checked_maintenance(altered, self.pin, self.current, "testing", -1, self.now))

    def test_independent_parent_key_and_exact_signed_release(self):
        self.assertEqual(linked.pin_identity(self.pin, self.pin["keyId"]), self.pin)
        self.assertEqual(self.verify(self.sign(self.payload)), self.payload)
        with self.assertRaises(ValueError):
            linked.pin_identity(self.pin, "ed25519-sha256:" + "0" * 64)
        self.assertIsNone(self.verify(self.sign(self.payload), target="v0.1.0-alpha.56.14"))

    def test_cross_pairing_tampering_and_unsupported_payload_are_refused(self):
        signed = self.sign(self.payload)
        for key in ("controllerId", "nodeId", "hostId"):
            self.assertIsNone(self.verify(signed, pin={**self.pin, key: str(uuid4())}))
        changed = {**signed, "payload": {**self.payload, "requestId": str(uuid4())}}
        self.assertIsNone(self.verify(changed))
        self.assertIsNone(self.verify({**signed, "script": "fixture only"}))

    def test_expiry_future_and_replayed_receipt_are_refused(self):
        signed = self.sign(self.payload)
        self.assertIsNone(self.verify(signed, now=self.payload["expiresAt"]))
        self.assertIsNone(self.verify(signed, now=self.now - 30_001))
        self.assertIsNone(self.verify(signed, last=self.payload["issuedAt"]))

    def test_downgrade_is_refused_even_with_a_matching_signed_intent(self):
        target = "v0.1.0-installtest.53"
        signed = self.sign({**self.payload, "target": target})
        self.assertIsNone(self.verify(signed, target=target))


if __name__ == "__main__":
    unittest.main()
