import hashlib
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('linked', ROOT / 'scripts/linked-panel-updates.py')
linked = importlib.util.module_from_spec(spec)
spec.loader.exec_module(linked)
updater = linked.updater
engine = updater.recovery


class Checkpoints(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        (self.root / 'secrets').mkdir(mode=0o700)
        self.key = engine.recovery_key(self.root, True)
        self.active = self.root / 'update-backups'
        self.active.mkdir(mode=0o700)
        self.ids = [f'2026121{i}T120000Z-123456789abc' for i in range(3)]
        for name in self.ids:
            folder = self.active / name
            folder.mkdir(mode=0o700)
            sample = self.root / 'input'
            sample.write_bytes(name.encode())
            sample.chmod(0o600)
            engine.seal(sample, folder / 'checkpoint.enc', self.key)
            meta = dict(schemaVersion=1, phase='backup-ready', id=name,
                        archiveSha256=engine.digest(folder / 'checkpoint.enc'))
            engine.atomic_json(folder / 'checkpoint.json', meta)
        self.journal = self.root / 'update-journal.json'
        engine.atomic_json(self.journal, dict(schemaVersion=1, phase='complete', id=self.ids[-1]))

    def test_begin_rotates_and_builds_a_recoverable_new_checkpoint(self):
        def command(root, args, **kwargs):
            if args[-1] == 'SELECT pg_database_size(current_database())':
                return b'1024'
            if args[0] == 'cp':
                Path(args[-1]).mkdir(mode=0o700)
            if 'pg_dump' in args:
                kwargs['destination'].write(b'fixture dump')
            return b''

        with engine.installation_lock(self.root), patch.object(engine, 'current_database', return_value='bifrost'), \
                patch.object(engine, 'command', side_effect=command):
            identity = engine.begin(self.root, 'v0.1.0-alpha.56.16')
        self.assertTrue((self.root / engine.ARCHIVE / self.ids[0]).is_dir())
        self.assertEqual(len(list(self.active.iterdir())), 3)
        self.assertEqual(engine.journal(self.root)['id'], identity)
        stage = self.root / 'inspection'
        stage.mkdir(mode=0o700)
        engine.checkpoint_archive(self.root, engine.journal(self.root), stage)
        self.assertEqual((stage / 'database.dump').read_bytes(), b'fixture dump')
        self.assertFalse((stage / 'secrets/update_recovery.key').exists())

    def test_rotation_verifies_without_mutating_on_preview_then_preserves_every_byte(self):
        before = {p.name: engine.digest(p / 'checkpoint.enc') for p in self.active.iterdir()}
        engine.archive_checkpoints(self.root, preview=True)
        self.assertEqual(len(list(self.active.iterdir())), 3)
        self.assertFalse((self.root / engine.ARCHIVE).exists())
        with engine.installation_lock(self.root):
            engine.archive_checkpoints(self.root)
        report = engine.inventory(self.root)
        self.assertEqual(report['archived'], 1)
        self.assertEqual([p['id'] for p in report['active']], self.ids[2:0:-1])
        for name, sha in before.items():
            parent = self.root / engine.ARCHIVE if name == self.ids[0] else self.active
            self.assertEqual(engine.digest(parent / name / 'checkpoint.enc'), sha)
        self.assertNotIn('archiveSha256', json.dumps(report))

    def test_lower_retention_validates_all_before_first_move_even_with_forged_digest(self):
        engine.atomic_json(self.root / 'checkpoint-retention.json', 2)
        path = self.active / self.ids[1]
        file = path / 'checkpoint.enc'
        data = file.read_bytes()
        file.write_bytes(data[:-1] + bytes([data[-1] ^ 1]))
        meta = json.loads((path / 'checkpoint.json').read_text())
        meta['archiveSha256'] = hashlib.sha256(file.read_bytes()).hexdigest()
        engine.atomic_json(path / 'checkpoint.json', meta)
        with self.assertRaisesRegex(ValueError, 'authentication'):
            engine.archive_checkpoints(self.root)
        self.assertEqual(len(list(self.active.iterdir())), 3)

    def test_journal_newest_and_incomplete_recovery_are_protected(self):
        engine.atomic_json(self.journal, dict(schemaVersion=1, phase='complete', id=self.ids[0]))
        for name in (self.ids[0], self.ids[-1], '../other'):
            with self.assertRaises(ValueError):
                engine.archive_checkpoints(self.root, selected=name)
        engine.atomic_json(self.journal, dict(schemaVersion=1, phase='applying', id=self.ids[2]))
        with self.assertRaisesRegex(ValueError, 'recovery'):
            engine.archive_checkpoints(self.root)
        self.assertEqual(len(list(self.active.iterdir())), 3)

    def test_refuse_collisions_and_links(self):
        folder = self.root / engine.ARCHIVE
        folder.mkdir(mode=0o700)
        (folder / self.ids[0]).mkdir(mode=0o700)
        with self.assertRaises(ValueError):
            engine.archive_checkpoints(self.root)
        (folder / self.ids[1]).symlink_to(self.root)
        with self.assertRaises(ValueError):
            engine.inventory(self.root)
        self.assertEqual(len(list(self.active.iterdir())), 3)

    def test_retention_does_not_prune_and_stale_operations_fail(self):
        policy, pin = {'enabled': True, 'channel': 'testing'}, {'fixture': True}
        installed = 'v0.1.0-alpha.56.14'
        (self.root / '.env').write_text('BIFROST_POSTGRES_RUNTIME=alpine17-v1\nBIFROST_VERSION=' + installed)
        linked.write_json(self.root / 'linked-update-policy.json', policy)
        linked.write_json(self.root / 'linked-update-identity.json', pin)
        op = dict(action='retention', expectedRetention=3, installed=installed, expiresAt=9999999999999, argument='2')
        linked.maintain(self.root, op, policy, pin)
        self.assertEqual(engine.retention(self.root), 2)
        self.assertEqual(len(list(self.active.iterdir())), 3)
        with self.assertRaises(ValueError):
            linked.maintain(self.root, op, policy, pin)
        linked.maintain(self.root, dict(op, action='archive', argument=self.ids[1], expectedRetention=2), policy, pin)
        self.assertEqual(engine.inventory(self.root)['archived'], 1)
        self.assertTrue((self.active / self.ids[0]).exists())

    def test_forced_check_bypasses_cache_preserves_success_and_reports_blockers(self):
        installed, target = 'v0.1.0-alpha.56.14', 'v0.1.0-alpha.56.15'
        def ready(root, linked):
            updater.write_private(root/'linked-update-check.json', json.dumps(dict(
                event='ready', installed=installed, channel='testing', target=target)).encode())
        with patch.object(updater, 'check', side_effect=ready) as query:
            offer, info = linked.readiness(self.root, installed, 'testing')
            self.assertEqual(offer, target)
            linked.readiness(self.root, installed, 'testing')
            query.assert_called_once()
            query.side_effect = ValueError('Insufficient free storage for staged update and recovery.')
            offer, error = linked.readiness(self.root, installed, 'testing', force=True)
            self.assertIsNone(offer)
            self.assertEqual(error['reason'], 'storage-low')
            self.assertEqual(error['successfulAt'], info['successfulAt'])
            self.assertEqual(query.call_count, 2)
            self.assertIsNone(linked.readiness(self.root, installed, 'testing')[0])
            self.assertEqual(query.call_count, 2)
