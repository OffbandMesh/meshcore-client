#!/usr/bin/env python3
"""Exercise the documentation-impact check against real Git diffs (#1339)."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))  # .github/scripts
import check_docs_impact as policy  # noqa: E402


class ImpactDiffTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.git('init', '-b', 'dev')
        self.git('config', 'user.name', 'Docs Impact Test')
        self.git('config', 'user.email', 'docs-impact@example.com')
        self.git('config', 'core.autocrlf', 'false')
        self.put('lib/services/example.dart', '// original\n')
        self.put('lib/l10n/app_en.arb', '{"hello": "Hello"}\n')
        self.put('docs/user/guides/example.md', '# Original guide\n')
        self.base = self.commit()

    def git(self, *args):
        p = subprocess.run(['git', '-C', str(self.root), *args], capture_output=True, text=True)
        if p.returncode:
            raise AssertionError(p.stderr)
        return p.stdout.strip()

    def put(self, name, text):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding='utf-8')

    def record(self, name='docs/changes/1234-fixture.yml', **overrides):
        decision = {'schema_version': 1, 'issue': 1234, 'impact': 'none',
                    'reason': 'Moves a private helper; no screen, setting or behaviour changes.'}
        decision.update(overrides)
        self.put(name, json.dumps(decision))

    def commit(self):
        self.git('add', '-A')
        self.git('commit', '-m', 'fixture')
        return self.git('rev-parse', 'HEAD')

    def check(self, **kwargs):
        return policy.check_change(self.root, self.base, self.git('rev-parse', 'HEAD'), **kwargs)

    def test_app_change_without_record_fails(self):
        self.put('lib/services/example.dart', '// changed\n')
        self.commit()
        self.assertTrue(self.check())

    def test_every_app_area_needs_a_record(self):
        for path in ('android/app/build.gradle.kts', 'ios/Runner/Info.plist',
                     'macos/Runner/Info.plist', 'windows/runner/main.cpp',
                     'linux/main.cc', 'web/index.html', 'pubspec.yaml'):
            with self.subTest(path=path):
                self.put(path, f'// {path}\n')
                self.commit()
                self.assertTrue(self.check())
                self.base = self.git('rev-parse', 'HEAD')

    def test_plumbing_with_no_impact_reason_passes(self):
        self.put('lib/services/example.dart', '// moved helper\n')
        self.record()
        self.commit()
        self.assertEqual(self.check(), [])

    def test_string_change_cannot_say_none(self):
        self.put('lib/l10n/app_en.arb', '{"hello": "Hello", "setting": "New setting"}\n')
        self.record()
        self.commit()
        errors = self.check()
        self.assertTrue(errors)
        self.assertIn('app_en.arb', ' '.join(errors))

    def test_string_change_with_updated_guide_passes(self):
        self.put('lib/l10n/app_en.arb', '{"hello": "Hello", "setting": "New setting"}\n')
        self.put('docs/user/guides/example.md', '# Guide\nThe new setting does this.\n')
        self.record(impact='updated', guides=['docs/user/guides/example.md'])
        self.commit()
        self.assertEqual(self.check(), [])

    def test_updated_must_name_a_guide_this_change_edits(self):
        self.put('lib/services/example.dart', '// changed\n')
        self.record(impact='updated', guides=['docs/user/guides/example.md'])
        self.commit()
        self.assertIn('that this change edits', ' '.join(self.check()))
        self.put('docs/user/guides/example.md', '# Updated guide\n')
        self.commit()
        self.assertEqual(self.check(), [])

    def test_updated_refuses_pages_outside_the_manual(self):
        for guide in ('README.md', 'docs/initiatives/plan.md', 'docs/user/../../README.md'):
            with self.subTest(guide=guide):
                self.put('lib/services/example.dart', f'// {guide}\n')
                self.put('README.md', f'# {guide}\n')
                self.record(impact='updated', guides=[guide])
                self.commit()
                self.assertTrue(self.check())

    def test_updated_with_no_guides_fails(self):
        for guides in ([], 'docs/user/guides/example.md', None):
            with self.subTest(guides=guides):
                self.put('lib/services/example.dart', f'// {guides}\n')
                self.record(impact='updated', guides=guides)
                self.commit()
                self.assertTrue(self.check())

    def test_deleted_guide_cannot_satisfy_updated(self):
        self.put('lib/services/example.dart', '// changed\n')
        self.record(impact='updated', guides=['docs/user/guides/example.md'])
        (self.root / 'docs/user/guides/example.md').unlink()
        self.commit()
        self.assertTrue(self.check())

    def test_none_must_not_list_guides(self):
        self.put('lib/services/example.dart', '// changed\n')
        self.put('docs/user/guides/example.md', '# Updated\n')
        self.record(guides=['docs/user/guides/example.md'])
        self.commit()
        self.assertTrue(self.check())

    def test_short_or_missing_reason_fails(self):
        for reason in ('N/A', '', None, 42):
            with self.subTest(reason=reason):
                self.put('lib/services/example.dart', f'// {reason}\n')
                self.record(reason=reason)
                self.commit()
                self.assertTrue(self.check())

    def test_existing_record_does_not_cover_a_new_change(self):
        self.record()
        self.base = self.commit()
        self.put('lib/services/example.dart', '// another change\n')
        self.commit()
        self.assertTrue(self.check())

    def test_deleting_a_record_fails(self):
        self.record()
        self.base = self.commit()
        (self.root / 'docs/changes/1234-fixture.yml').unlink()
        # A valid new record, so only the deletion can fail the check.
        self.record(name='docs/changes/5678-fixture.yml', issue=5678)
        self.put('lib/services/example.dart', '// changed\n')
        self.commit()
        errors = self.check()
        self.assertTrue(errors)
        self.assertIn('keep historical', ' '.join(errors))

    def test_editing_an_old_record_does_not_cover_a_new_change(self):
        self.record()
        self.base = self.commit()
        self.record(reason='Rewritten to cover a different change entirely, nothing else.')
        self.put('lib/services/example.dart', '// changed\n')
        self.commit()
        self.assertTrue(self.check())

    def test_edited_old_record_is_still_validated(self):
        self.record()
        self.base = self.commit()
        self.record(impact='maybe')
        self.commit()
        self.assertTrue(self.check())

    def test_capitalised_app_folder_still_counts(self):
        # On Windows and macOS checkouts, Lib/ lands inside lib/. Tested on the
        # path rule directly: a case-insensitive disk can't create Lib/ here.
        for path in ('Lib/services/sneaky.dart', 'IOS/Runner/Info.plist', 'PubSpec.yaml'):
            with self.subTest(path=path):
                self.assertTrue(policy.is_app_code(path))
        self.assertFalse(policy.is_app_code('Test/services/example_test.dart'))

    def test_whitespace_only_guide_edit_is_not_an_update(self):
        self.put('lib/services/example.dart', '// changed\n')
        self.put('docs/user/guides/example.md', '# Original guide\n\n')
        self.record(impact='updated', guides=['docs/user/guides/example.md'])
        self.commit()
        self.assertTrue(self.check())

    def test_bad_filename_fails(self):
        for name in ('docs/changes/fixture.yml', 'docs/changes/0-fixture.yml',
                     'docs/changes/1234_Fixture.yml', 'docs/changes/1234-fixture.yaml'):
            with self.subTest(name=name):
                self.put('lib/services/example.dart', f'// {name}\n')
                self.record(name=name)
                self.commit()
                self.assertTrue(self.check())
                (self.root / name).unlink()
                self.base = self.commit()

    def test_typo_unknown_field_and_issue_mismatch_fail(self):
        for overrides in ({'impact': 'updtaed'}, {'issue': 2222}, {'schema_version': 2},
                          {'schema_version': True}, {'guidse': ['docs/user/guides/example.md']}):
            with self.subTest(overrides=overrides):
                self.put('lib/services/example.dart', f'// {overrides}\n')
                self.record(**overrides)
                self.commit()
                self.assertTrue(self.check())

    def test_duplicate_keys_fail(self):
        self.put('lib/services/example.dart', '// changed\n')
        self.put('docs/changes/1234-fixture.yml',
                 'schema_version: 1\nissue: 1234\nissue: 1234\nimpact: none\n'
                 'reason: Moves a private helper; nothing user-facing changes.\n')
        self.commit()
        self.assertTrue(self.check())

    def test_records_are_checked_even_without_app_changes(self):
        self.record(impact='maybe')
        self.commit()
        self.assertTrue(self.check())

    def test_exempt_paths_need_no_record(self):
        for path in ('test/services/example_test.dart', 'docs/user/guides/example.md',
                     '.github/workflows/ci.yml', 'tools/logs/pull.py', 'scripts/helper.py'):
            with self.subTest(path=path):
                self.put(path, f'# {path}\n')
                self.commit()
                self.assertEqual(self.check(), [])

    def test_bad_refs_and_missing_history_fail_visibly(self):
        for base in ('0' * 40, 'not-a-sha', '--output=bad'):
            with self.subTest(base=base), self.assertRaises(policy.ImpactError):
                policy.check_change(self.root, base, self.git('rev-parse', 'HEAD'))

    def test_checked_out_tree_must_match_head(self):
        self.put('docs/user/guides/example.md', '# Changed\n')
        self.commit()
        with self.assertRaises(policy.ImpactError):
            policy.check_change(self.root, self.base, self.base)

    def test_pr_compares_from_the_merge_base(self):
        self.git('checkout', '-b', 'feature')
        self.put('docs/user/guides/example.md', '# Corrected\n')
        head = self.commit()
        self.git('checkout', 'dev')
        self.put('lib/services/another.dart', '// separate dev change\n')
        newer_base = self.commit()
        self.git('checkout', 'feature')
        self.assertEqual(policy.check_change(self.root, newer_base, head, mode='pr'), [])
        self.assertTrue(policy.check_change(self.root, newer_base, head, mode='push'))


if __name__ == '__main__':
    unittest.main()
