#!/usr/bin/env python3
"""Require a reviewable documentation-impact decision for app changes (#1339).

A change to app code must add docs/changes/<issue>-<description>.yml:

    schema_version: 1
    issue: <issue number, matching the filename>
    impact: updated | none
    guides: [docs/user/...md]   # with updated: pages this change edits
    reason: <why>               # required; 20+ characters

Owner rules (2026-11-30): plumbing the user never sees may say none, with a
reason that review judges. A change to the app's English strings
(lib/l10n/app_en.arb) is user-facing, so it can never say none; that is how a
new or changed setting is held to documentation. Tests, docs, CI and tools are
exempt. Mirrors meshcore-firmware's scripts/check_docs_impact.py.
"""
import argparse
from pathlib import Path, PurePosixPath
import re
import subprocess
import sys

import yaml

SHA = re.compile(r'[0-9a-f]{40}\Z')
RECORD = re.compile(r'docs/changes/([1-9][0-9]*)-[a-z0-9][a-z0-9-]*\.yml\Z')
APP_PREFIXES = ('lib/', 'android/', 'ios/', 'macos/', 'windows/', 'linux/', 'web/')
APP_FILES = ('pubspec.yaml',)
STRINGS = 'lib/l10n/app_en.arb'
FIELDS = {'schema_version', 'issue', 'impact', 'reason'}


class ImpactError(Exception):
    pass


class UniqueLoader(yaml.SafeLoader):
    """Reject duplicate keys instead of silently keeping the last one."""


def _mapping(loader, node, deep=False):
    result = {}
    for key_node, value_node in node.value:
        key = loader.construct_object(key_node, deep=deep)
        try:
            if key in result:
                raise ValueError('duplicate YAML key')
            result[key] = loader.construct_object(value_node, deep=deep)
        except TypeError as exc:
            raise ValueError('YAML mapping key must be scalar') from exc
    return result


UniqueLoader.add_constructor(yaml.resolver.BaseResolver.DEFAULT_MAPPING_TAG, _mapping)


def read_yaml(path: Path):
    try:
        return yaml.load(path.read_text(encoding='utf-8-sig'), Loader=UniqueLoader)
    except (OSError, UnicodeError, yaml.YAMLError, ValueError, RecursionError) as exc:
        raise ValueError('invalid or unreadable YAML') from exc


def safe_path(root: Path, name):
    """Resolve a repository-relative path, refusing links and escapes."""
    if not isinstance(name, str) or not name or '\\' in name or ':' in name:
        return None
    relative = PurePosixPath(name)
    if relative.is_absolute() or '..' in relative.parts:
        return None
    target = root
    for part in relative.parts:
        target = target / part
        if target.is_symlink():
            return None
    try:
        target.resolve().relative_to(root.resolve())
    except (ValueError, OSError):
        return None
    return target


def is_app_code(path: str) -> bool:
    # Lowercased: on Windows and macOS checkouts, Lib/ lands inside lib/.
    path = path.lower()
    return path.startswith(APP_PREFIXES) or path in APP_FILES


def git(root, *args):
    result = subprocess.run(['git', '-C', str(root), *args], capture_output=True)
    if result.returncode:
        raise ImpactError('Required Git history is missing or the comparison failed')
    try:
        return result.stdout.decode('utf-8')
    except UnicodeDecodeError as exc:
        raise ImpactError('Changed paths must be valid UTF-8') from exc


def edits_content(root: Path, start: str, head: str, path: str) -> bool:
    """True if the change edits more than whitespace in path."""
    result = subprocess.run(['git', '-C', str(root), 'diff', '--quiet', '--ignore-all-space',
                             '--ignore-blank-lines', start, head, '--', path])
    if result.returncode not in (0, 1):
        raise ImpactError('Could not compare a listed guide')
    return result.returncode == 1


def check_record(root: Path, name: str, changed: list[str], start: str, head: str) -> list[str]:
    match = RECORD.fullmatch(name)
    if match is None:
        return [f'{name}: use docs/changes/<issue>-<description>.yml']
    path = safe_path(root, name)
    try:
        if path is None or not path.is_file():
            raise ValueError('unsafe record path')
        record = read_yaml(path)
    except (OSError, ValueError):
        return [f'{name}: invalid or unreadable decision']
    if (not isinstance(record, dict) or not FIELDS.issubset(record) or
            not set(record).issubset(FIELDS | {'guides'}) or
            type(record['schema_version']) is not int or record['schema_version'] != 1 or
            type(record['issue']) is not int or record['issue'] != int(match[1])):
        return [f'{name}: schema version, fields and filename issue must match the decision']
    errors = []
    if not isinstance(record['reason'], str) or len(record['reason'].strip()) < 20:
        errors.append(f'{name}: give a concrete documentation-impact reason (20+ characters)')
    if record['impact'] == 'none':
        if 'guides' in record:
            errors.append(f'{name}: impact none must not list guides')
        if STRINGS in changed:
            errors.append(f'{name}: this change edits {STRINGS}, so it is user-facing; '
                          'impact none is not allowed, update docs/user/ and say updated')
    elif record['impact'] == 'updated':
        guides = record.get('guides')
        if (not isinstance(guides, list) or not guides or
                any(not isinstance(g, str) for g in guides)):
            errors.append(f'{name}: updated must list the docs/user/ guides this change edits')
        else:
            for guide in guides:
                target = safe_path(root, guide)
                if (not guide.startswith('docs/user/') or not guide.endswith('.md') or
                        guide not in changed or target is None or not target.is_file()):
                    errors.append(f'{name}: {guide} must be an existing docs/user/ page '
                                  'that this change edits')
                elif not edits_content(root, start, head, guide):
                    errors.append(f'{name}: {guide} changes only in whitespace')
    else:
        errors.append(f'{name}: impact must be updated or none')
    return errors


def check_change(root: Path, base: str, head: str, mode='pr') -> list[str]:
    root = Path(root).resolve()
    if not SHA.fullmatch(base) or not SHA.fullmatch(head) or mode not in {'pr', 'push'}:
        raise ImpactError('Comparison requires full lowercase commit SHAs and pr/push mode')
    for sha in (base, head):
        git(root, 'cat-file', '-e', sha + '^{commit}')
    if git(root, 'rev-parse', 'HEAD').strip() != head:
        raise ImpactError('Checked-out tree must match the requested comparison head')
    start = git(root, 'merge-base', base, head).strip() if mode == 'pr' else base
    # No rename detection: a rename shows as a deletion plus an addition.
    fields = git(root, 'diff', '--no-renames', '--name-status', '-z', start, head, '--').split('\0')
    if fields[-1] != '' or (len(fields) - 1) % 2:
        raise ImpactError('Unexpected Git path listing')
    changes = list(zip(fields[:-1:2], fields[1:-1:2]))
    changed = [name for _, name in changes]
    errors, records = [], 0
    for status, name in changes:
        if not name.startswith('docs/changes/') or not name.endswith(('.yml', '.yaml')):
            continue
        if status == 'D':
            errors.append(f'{name}: keep historical documentation-impact records')
            continue
        # Only a record this change adds counts; an edited old one is still checked.
        if status == 'A':
            records += 1
        errors.extend(check_record(root, name, changed, start, head))
    if records == 0 and any(is_app_code(p) for p in changed):
        errors.append('app changes need a documentation-impact decision: add '
                      'docs/changes/<issue>-<description>.yml (see docs/changes/README.md)')
    return errors


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--repo-root', type=Path,
                        default=Path(__file__).resolve().parent.parent.parent)
    parser.add_argument('--base', required=True)
    parser.add_argument('--head', required=True)
    parser.add_argument('--mode', choices=['pr', 'push'], default='pr')
    args = parser.parse_args()
    try:
        errors = check_change(args.repo_root, args.base, args.head, args.mode)
    except (ImpactError, OSError, UnicodeError, ValueError) as exc:
        errors = [f'Cannot validate documentation impact: {exc}']
    for error in errors:
        print(f'ERROR: {error}', file=sys.stderr)
    if errors:
        return 1
    print('PASS: documentation-impact decisions match the compared change')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
