"""Run only with temporary directories and synthetic requests."""
import importlib.util
import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location("local", Path(__file__).resolve().parents[1] / "scripts/local-panel-updates.py")
local = importlib.util.module_from_spec(spec)
spec.loader.exec_module(local)


class LocalPanelTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        (self.root / "panel-updater").mkdir()
        self.env = self.root / ".env"
        self.env.write_text("BIFROST_NODE_ROLE=instance\nBIFROST_POSTGRES_RUNTIME=alpine17-v1\nBIFROST_VERSION=v0.1.0-alpha.56.34\n")
        self.intent = dict(id="11111111-2222-3333-4444-555555555555", installed="v0.1.0-alpha.56.34",
                           target="v0.1.0-alpha.56.35", channel="testing", expires=local.now()+60000)
        self.receipt = self.root / "panel-updater/local-status.json"

    def test_linked_and_non_instance_are_excluded(self):
        policy = self.root / "linked-update-policy.json"
        policy.write_text('{"enabled":true}')
        self.assertFalse(local.allowed(self.root))
        policy.unlink()
        self.env.write_text(self.env.read_text().replace("instance","controller"))
        self.assertFalse(local.allowed(self.root))

    def test_intent_expiry_channel_and_target(self):
        for change in (dict(expires=1),dict(installed="v0.1.0-alpha.56.33"),dict(channel="stable"),
                       dict(target=self.intent["installed"]),dict(url="https://example.invalid")):
            with self.assertRaises(ValueError):
                local.validate(self.intent | change, self.intent["installed"])

    def test_waits_quietly_for_activation_and_rejects_other_http_errors(self):
        for code in (402, 403):
            error = local.urllib.error.HTTPError("http://localhost", code, "test", {}, None)
            with patch.object(local, "exchange", side_effect=error), patch.object(local.updater, "check") as check:
                if code == 402:
                    local.poll(self.root)
                else:
                    with self.assertRaises(local.urllib.error.HTTPError):
                        local.poll(self.root)
                check.assert_not_called()
                self.assertFalse(self.receipt.exists())

    def test_signed_path_requires_exact_local_consent(self):
        with self.assertRaises(ValueError):
            local.updater.check(self.root, apply=True, local_request=(self.intent["id"], "testing"))
        with patch.object(local, "exchange", return_value=None), patch.object(local.updater, "check") as check:
            local.poll(self.root)
            check.assert_not_called()

    def apply(self, root, *, apply, exact_target, before_apply, local_request):
        self.assertTrue(apply)
        self.assertEqual(exact_target,self.intent["target"])
        self.assertEqual(local_request,(self.intent["id"],"testing"))
        before_apply(self.intent["installed"],exact_target,"testing")
        for stage in ("verifying","checkpointing","restarting"):
            local.stage(root,self.intent["id"],stage)
            self.assertEqual(json.loads(self.receipt.read_text())["state"],stage)
        self.env.write_text(self.env.read_text().replace(self.intent["installed"],exact_target))

    def test_one_shot_and_stage_binding(self):
        with patch.object(local, "exchange", return_value=self.intent), patch.object(local.updater,"check",side_effect=self.apply):
            local.poll(self.root)
        self.assertEqual(json.loads(self.receipt.read_text())["state"],"applied")
        self.assertFalse((self.root/"automatic-update-policy.json").exists())
        with self.assertRaises(ValueError):
            local.stage(self.root,self.intent["id"],"verifying")

    def test_lost_confirmation_fails_closed(self):
        with patch.object(local, "exchange", side_effect=[self.intent,None]), patch.object(local.updater,"check",side_effect=self.apply):
            with self.assertRaises(ValueError):
                local.poll(self.root)
        self.assertEqual(json.loads(self.receipt.read_text())["state"],"failed")
        self.assertIn(self.intent["installed"],self.env.read_text())

    def test_upgrade_respects_disabled_listener(self):
        units = self.root/".config/systemd/user"
        units.mkdir(parents=True)
        (units/(local.UNIT+".timer")).write_text("disabled")
        with patch.object(Path, "home", return_value=self.root), patch.object(local.subprocess,"run") as call:
            call.return_value.returncode=1
            local.configure(self.root,preserve_disabled=True)
            call.assert_called_once()
            self.assertIn("is-enabled",call.call_args.args[0])
            self.assertFalse((self.root/"panel-updater/local-key.json").exists())

    def test_shell_progress_uses_only_matching_local_request(self):
        script = (Path(__file__).resolve().parents[1]/"update.sh").read_text()
        functions = script[script.index("report_local_progress(){"):script.index('base="https://github.com/',script.index("report_local_progress(){"))]
        program = functions + """
root=$1
unattended=true
BIFROST_LOCAL_UPDATE_ID=$2
python3(){ printf '%s %s\\n' "$4" "$5"; }
report_linked_progress downloading
report_linked_progress verifying
report_local_progress checkpoint-saved
report_local_progress restarting
"""
        result=subprocess.run(["bash","-se","--",str(self.root),self.intent["id"]],input=program,text=True,capture_output=True,check=True)
        self.assertEqual(result.stdout.splitlines(), [self.intent["id"]+" "+stage for stage in
            ("downloading","verifying","checkpoint-saved","restarting")])

    def test_noninteractive_service_configuration(self):
        (self.root / "scripts").mkdir()
        (self.root / "scripts/local-panel-updates.py").touch()
        with patch.object(Path,"home",return_value=self.root), patch.dict(local.os.environ,{},clear=True), \
                patch.object(local.subprocess,"run") as run:
            local.configure(self.root)
            runtime = f"/run/user/{local.os.getuid()}"
            self.assertEqual(local.os.environ["XDG_RUNTIME_DIR"],runtime)
            self.assertEqual(local.os.environ["DBUS_SESSION_BUS_ADDRESS"],"unix:path="+runtime+"/bus")
            self.assertEqual(run.call_count,2)

    def test_storage_failure_exposes_only_a_bounded_code(self):
        failure = ValueError("Insufficient free storage for staged update and recovery.")
        with patch.object(local, "exchange", return_value=self.intent), patch.object(local.updater,"check",side_effect=failure):
            with self.assertRaises(ValueError):
                local.poll(self.root)
        self.assertEqual(json.loads(self.receipt.read_text())["reason"],"storage-low")

    def test_reject_mismatched_request_or_progress_stage(self):
        local.share(self.root,"local-status.json",dict(self.intent,state="preflight"))
        with self.assertRaises(ValueError):
            local.stage(self.root,"21111111-2222-3333-4444-555555555555","restarting")
        with self.assertRaises(ValueError):
            local.stage(self.root,self.intent["id"],"applied")
