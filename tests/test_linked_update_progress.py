import json
import os
import pathlib
import subprocess
import sys
import tempfile
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
REPORTER = (ROOT / "update.sh").read_text().split("<<'LINKED_PROGRESS_PY'", 1)[1].split("\nLINKED_PROGRESS_PY", 1)[0].split("\n", 1)[1]
INSTALLED = "v0.1.0-alpha.56.17"
TARGET = "v0.1.0-alpha.56.20"


class LinkedProgress(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.addCleanup(self.directory.cleanup)
        self.root = pathlib.Path(self.directory.name).resolve()
        (self.root / "scripts").mkdir()
        (self.root / "panel-updater").mkdir()
        # Simulate the existing bridge without network, credentials or update commands.
        (self.root / "scripts/linked-panel-updates.py").write_text(
            "import json, pathlib\n"
            "def read_json(path): return json.loads(path.read_text())\n"
            f"def current_install(root): return {INSTALLED!r}, 8080\n"
            "def exchange(port, token, installed, channel, target, receipt, diagnostics):\n"
            "    pathlib.Path('seen.json').write_text(json.dumps([port, installed, channel, target, receipt, diagnostics]))\n"
        )
        for file in ("automatic-panel-updates.py", "update-recovery.py"):
            (self.root / "scripts" / file).touch()
        self.write("linked-update-policy.json", {"enabled": True, "channel": "testing"})
        self.write("linked-update-receipt.json", {"state": "applying", "requestId": "fixture", "issuedAt": 1000, "target": TARGET})
        self.write("linked-update-check.json", {"event": "started", "at": "2026-12-16T12:00:00+00:00",
                                                "installed": INSTALLED, "target": TARGET, "channel": "testing"})
        self.write("linked-readiness.json", {"checkedAt": 1, "successfulAt": 1})
        self.write("panel-updater/bridge.json", {"token": "fixture"})

    def write(self, path, value):
        (self.root / path).write_text(json.dumps(value))

    def run_reporter(self, stage):
        return subprocess.run([sys.executable, "-B", "-", str(self.root), INSTALLED, TARGET, stage],
                              input=REPORTER, text=True, cwd=self.root, capture_output=True)

    @unittest.skipUnless(os.name == "posix", "Requires Linux updater file ownership")
    def test_matching_applying_receipt_reports_a_bounded_milestone(self):
        result = self.run_reporter("checkpoint-saved")
        self.assertEqual(result.returncode, 0, result.stderr)
        report = json.loads((self.root / "seen.json").read_text())
        self.assertEqual(report[3:5], [TARGET, {"state": "applying", "requestId": "fixture", "issuedAt": 1000, "target": TARGET}])
        self.assertEqual(report[5]["reason"], "progress-checkpoint-saved")

    @unittest.skipUnless(os.name == "posix", "Requires Linux updater file ownership")
    def test_terminal_receipt_or_unknown_stage_cannot_report_progress(self):
        self.write("linked-update-receipt.json", {"state": "applied", "target": TARGET})
        self.assertEqual(self.run_reporter("verifying").returncode, 0)
        self.assertNotEqual(self.run_reporter("invented-stage").returncode, 0)
        self.assertFalse((self.root / "seen.json").exists())
