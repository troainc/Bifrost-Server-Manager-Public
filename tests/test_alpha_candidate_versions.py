"""Pure version-policy checks; no signed files, services or credentials are used."""
import importlib.util
from pathlib import Path
import unittest
spec = importlib.util.spec_from_file_location('candidate_updates', Path(__file__).resolve().parents[1] / 'scripts/automatic-panel-updates.py')
updates = importlib.util.module_from_spec(spec)
spec.loader.exec_module(updates)
class CandidateVersions(unittest.TestCase):
    def test_candidate_patch_order(self):
        self.assertLess(updates.version('v0.1.0-alpha.56', 'testing'), updates.version('v0.1.0-alpha.56.1', 'testing'))
        self.assertLess(updates.version('v0.1.0-alpha.56.1', 'testing'), updates.version('v0.1.0-alpha.56.3', 'testing'))
        self.assertLess(updates.version('v0.1.0-alpha.56.3', 'testing'), updates.version('v0.1.0-alpha.57', 'testing'))
    def test_existing_versions_keep_their_channel(self):
        self.assertEqual(updates.version('v0.1.0-installtest.54', 'testing'), (0, 1, 0, 0, 54, 0))
        self.assertEqual(updates.version('v1.2.3', 'stable'), (1, 2, 3, 2, 0, 0))
    def test_beta_order(self):
        self.assertLess(updates.version('v0.1.0-alpha.56.41', 'testing'), updates.version('v0.1.0-beta.1', 'testing'))
        self.assertLess(updates.version('v0.1.0-beta.1', 'testing'), updates.version('v0.1.0-beta.2', 'testing'))
        with self.assertRaises(ValueError):
            updates.version('v0.1.0-beta.1', 'stable')
    def test_extra_segments_and_channel_mismatch_are_rejected(self):
        for value, channel in [('v0.1.0-alpha.56.3.1','testing'), ('v0.1.0-alpha.56.3','stable'), ('v1.2.3','testing'), ('v0.1.0-alpha.56.3;echo','testing')]:
            with self.assertRaises(ValueError):
                updates.version(value, channel)
if __name__ == '__main__':
    unittest.main()
