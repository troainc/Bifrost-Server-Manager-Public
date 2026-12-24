import io
import json
from pathlib import Path
import re
import subprocess
import sys
import tarfile
import tempfile
import unittest


SCRIPT = (Path(__file__).resolve().parents[1] / "update.sh").read_text()
PLANNER = SCRIPT.split("<<'STAGE_IMAGES_PY' 2>/dev/null\n", 1)[1].split("\nSTAGE_IMAGES_PY", 1)[0]
VERSION = re.search(r"^VERSION=(.+)$", SCRIPT, re.MULTILINE)[1]
TAGS = [f"bifrost/{part}:{VERSION}" for part in ("control-plane", "web", "postgres")]


class PanelImageStaging(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.addCleanup(self.directory.cleanup)
        self.archive = Path(self.directory.name) / "images.tar"

    def write_archive(self, manifest=TAGS, oci=TAGS, extra=None):
        metadata = {
            "manifest.json": [{"RepoTags": [tag]} for tag in manifest],
            "index.json": {"manifests": [{"annotations": {
                "io.containerd.image.name": "docker.io/" + tag,
                "org.opencontainers.image.ref.name": VERSION,
            }} for tag in oci]},
        }
        if extra:
            metadata.update(extra)
        with tarfile.open(self.archive, "w") as archive:
            for name, data in metadata.items():
                contents = json.dumps(data).encode()
                entry = tarfile.TarInfo(name)
                entry.size = len(contents)
                archive.addfile(entry, io.BytesIO(contents))

    def can_stage(self, active):
        result = subprocess.run(
            [sys.executable, "-B", "-", str(self.archive), VERSION, "\n".join(active)],
            input=PLANNER, capture_output=True, text=True,
        )
        self.assertIn(result.returncode, (0, 1), result.stderr)
        return result.returncode == 0

    def test_verified_new_tags_can_stage_beside_an_older_stack(self):
        self.write_archive()
        self.assertTrue(self.can_stage(["bifrost/control-plane:v0.1.0-alpha.56.17"]))

    def test_current_candidate_tags_and_unknown_running_configuration_cannot_stage(self):
        self.write_archive()
        for prefix in ("", "docker.io/", "index.docker.io/", "registry-1.docker.io/"):
            with self.subTest(prefix=prefix):
                self.assertFalse(self.can_stage([prefix + TAGS[1]]))
        self.assertFalse(self.can_stage([]))

    def test_unexpected_docker_and_oci_tags_cannot_stage(self):
        active = ["bifrost/control-plane:v0.1.0-alpha.56.17"]
        self.write_archive(manifest=[*TAGS, active[0]])
        self.assertFalse(self.can_stage(active))
        self.write_archive(oci=[*TAGS, active[0]])
        self.assertFalse(self.can_stage(active))
        self.write_archive(extra={"repositories": {"bifrost/web": {"old": "layer"}}})
        self.assertFalse(self.can_stage(active))

    def test_archive_guard_orders_staging_before_checkpoint_and_configuration_after(self):
        staging = SCRIPT.index("if can_stage_images; then")
        checkpoint = SCRIPT.index('"$recovery_helper" begin --root', staging)
        saved = SCRIPT.index("report_local_progress checkpoint-saved", checkpoint)
        fallback = SCRIPT.index('if [[ "$checkpoint_stage" == checkpointing ]]; then', saved)
        loaded = SCRIPT.index("report_local_progress loading-images; load_verified_images;", fallback)
        configured = SCRIPT.index('cp "$scratch/package/compose.yaml" compose.yaml', fallback)
        self.assertLess(staging, SCRIPT.index("load_verified_images\n", staging))
        self.assertLess(SCRIPT.index("load_verified_images\n", staging), checkpoint)
        self.assertLess(checkpoint, fallback)
        self.assertLess(fallback, loaded)
        self.assertLess(loaded, configured)


if __name__ == "__main__":
    unittest.main()
