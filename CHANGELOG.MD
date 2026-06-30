# Changelog

## 1.0 - 2026-06-30

First verified public release.

- Added automatic detection of `DORINFO1.DEF` through `DORINFO9.DEF`.
- Added repair for an omitted caller last-name line.
- Added repair for a blank or whitespace-only caller last-name line.
- Preserves valid last names and all other DORINFO fields.
- Reports the selected file and action.
- Returns DOS errorlevel 0 on success and 1 on failure.
- Verified with `DORINFO1.DEF` through `DORINFO4.DEF`.
- Added source, build instructions, test fixtures, DOS documentation,
  `FILE_ID.DIZ`, example batch file, checksums, and MIT license.
