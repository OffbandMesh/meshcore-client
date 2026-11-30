# Documentation-impact decisions

Every pull request that changes app code adds one file here saying whether the
user manual (`docs/user/`, published at docs.offband.org/app/) needed an update.
The `Documentation impact` check fails without it (#1339).

**App code** is `lib/`, `android/`, `ios/`, `macos/`, `windows/`, `linux/`, `web/`
and `pubspec.yaml`. Changes only to tests, docs, CI (`.github/`), `tools/` or
`scripts/` need no record.

## The file

Name it `docs/changes/<issue>-<short-description>.yml`, with the issue number
the change belongs to.

When the change is something users see, update the manual in the same pull
request and list the pages:

```yaml
schema_version: 1
issue: 1336
impact: updated
guides:
  - docs/user/guides/region-scope.md
reason: Adds the radio's default flood scope setting and its warning.
```

When users never see it, say why:

```yaml
schema_version: 1
issue: 1234
impact: none
reason: Moves frame parsing into a helper; no screen, setting or behaviour changes.
```

## Rules

- New features need docs. Changes to existing behaviour users see need doc
  updates. Plumbing users never see (connector, storage, services, refactors)
  can say `none`, unless it is a migration they would notice.
- **Settings always need docs.** A change to the app's English strings
  (`lib/l10n/app_en.arb`) is user-facing, so the check refuses `none`.
- `updated` must list pages under `docs/user/` that this pull request actually
  edits, in more than whitespace.
- Each pull request adds its own record. Editing an old record doesn't count.
- `reason` is required either way, 20 characters or more. Review judges whether
  it is honest; the check only enforces that one exists.
- Keep old records. Deleting one fails the check.
