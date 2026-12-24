"""Run the installer's Docker decisions against an isolated filesystem and fake commands."""
import pathlib
import subprocess
import tempfile
import unittest

SOURCE = (pathlib.Path(__file__).resolve().parents[1] / "install.sh").read_text()
HELPER = SOURCE[SOURCE.index('prepare_docker_packages() ('):SOURCE.index('bootstrap_prerequisites() {')]


class DockerSetup(unittest.TestCase):
    def attempt(self, answer='', suite='bookworm', existing='', data=False):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            (root / 'etc').mkdir()
            (root / 'etc/os-release').write_text(f'ID=debian\nVERSION_CODENAME={suite}\n')
            if data:
                (root / 'var/lib/docker').mkdir(parents=True)
            helper = HELPER.replace('/etc/', tmp + '/etc/').replace('/var/lib/', tmp + '/var/lib/').replace('/run/docker.sock', tmp + '/docker.sock').replace('</dev/tty', '')
            harness = r'''set -Eeuo pipefail
fail(){ echo "$*" >&2; exit 2; }
command(){ [[ "$2" == "$existing" ]]; }
dpkg(){ echo amd64; }
run_task(){ echo "TASK $*"; }
curl(){ echo DOWNLOAD; }
gpg(){ echo 'pub:'; echo 'fpr:::::::::INVALID:'; }
install(){ echo UNEXPECTED; exit 88; }
systemctl(){ echo UNEXPECTED; exit 88; }
''' + helper + 'prepare_docker_packages "$PWD"\n'
            result = subprocess.run(['bash', '-c', harness], env={'existing': existing, 'PATH': '/usr/bin:/bin'}, cwd=tmp, input=answer+'\n', text=True, capture_output=True, timeout=10)
            self.assertNotIn('UNEXPECTED', result.stdout)
            return result

    def test_existing_tools_skip_package_setup(self):
        result = self.attempt(existing='dockerd-rootless-setuptool.sh')
        self.assertEqual((result.returncode, result.stdout), (0, ''))

    def test_decline_and_conflicts_precede_downloads(self):
        for args, message in [({}, 'declined'), (dict(answer='n'), 'declined'),
                              (dict(answer='y', suite='trixie'), 'Automatic Docker setup needs'),
                              (dict(answer='y', existing='podman'), 'Existing podman'),
                              (dict(answer='y', data=True), 'Existing data')]:
            with self.subTest(args=args):
                result = self.attempt(**args)
                self.assertEqual(result.returncode, 2)
                self.assertIn(message, result.stderr)
                self.assertNotIn('TASK', result.stdout)
                self.assertNotIn('DOWNLOAD', result.stdout)

    def test_unexpected_signer_stops_before_source_or_service_changes(self):
        result = self.attempt('y')
        self.assertEqual(result.returncode, 2)
        self.assertIn('Unexpected Docker signing key', result.stderr)
        self.assertIn('DOWNLOAD', result.stdout)
        self.assertNotIn('Verify Docker package index', result.stdout)
