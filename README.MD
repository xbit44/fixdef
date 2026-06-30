# FIXDEF v1.0

FIXDEF is a small 16-bit DOS utility that repairs malformed `DORINFOx.DEF`
door drop files for callers who use a one-word name or alias.

Some `DOOR.SYS`-to-`DORINFOx.DEF` converters omit the caller last-name line
when no last name exists. A number of older DOS doors expect both caller-name
fields to be present and may immediately return to the BBS when line 8 is
missing. Yankee Trader is one known example.

FIXDEF inserts a fallback last name of `1` only when the caller last-name field
is missing or blank.

## Features

- One `FIXDEF.COM` works with nodes 1 through 9.
- Auto-detects `DORINFO1.DEF` through `DORINFO9.DEF`.
- Repairs a completely missing line 8.
- Repairs a blank or whitespace-only line 8.
- Leaves a valid last name unchanged.
- Reports the selected drop-file name and the action taken.
- Returns DOS errorlevel `0` on success and `1` on failure.
- Includes source code and reproducible build instructions.

## Before and after

A malformed file may contain:

```text
Mellie
Portland, Or
```

where the second line is actually the next DORINFO field because the last-name
line was omitted.

After FIXDEF runs, that portion becomes:

```text
Mellie
1
Portland, Or
```

A normal name remains unchanged:

```text
John
Smith
```

## Installation

Copy `FIXDEF.COM` to either:

- the directory where the active `DORINFOx.DEF` file is created, or
- a directory included in the DOS `PATH`.

FIXDEF always examines the **current working directory**, not the directory
where `FIXDEF.COM` itself is stored.

## Usage

Run the drop-file converter first, then run FIXDEF from the directory
containing the generated DORINFO file:

```bat
CD C:\BBS\NODE2\DROP
FLASHDEF
FIXDEF
```

Then launch the door normally.

A safer batch-file pattern checks the returned errorlevel:

```bat
@ECHO OFF
CD C:\BBS\NODE2\DROP

REM Create DORINFOx.DEF using the BBS or converter.
FLASHDEF

REM Repair a missing or blank caller last-name field.
FIXDEF
IF ERRORLEVEL 1 GOTO FIXERR

REM Replace this example with the actual door command.
C:\BBS\DOORS\YT\YT.EXE C:\BBS\NODE2\DROP\DORINFO2.DEF
GOTO END

:FIXERR
ECHO FIXDEF failed. The door was not started.

:END
```

## Auto-detection

FIXDEF searches the current directory in this order:

```text
DORINFO1.DEF
DORINFO2.DEF
...
DORINFO9.DEF
```

It processes the first matching file it finds. A node directory should
normally contain only that node's current DORINFO file. When multiple matching
files are present, the lowest-numbered file is selected.

## Messages

A repaired one-word name:

```text
FIXDEF: inserted missing last name 1.
FIXDEF: file = DORINFO2.DEF
```

A valid two-part name:

```text
FIXDEF: no change needed.
FIXDEF: file = DORINFO2.DEF
```

No matching drop file:

```text
FIXDEF ERROR: no DORINFO1.DEF through DORINFO9.DEF found.
```

Other errors are reported for unexpected file format, read failure, write
failure, or replacement failure.

## Compatibility and assumptions

FIXDEF is a real-mode 16-bit DOS `.COM` program. It is intended for DOS,
DOS-compatible environments, and 32-bit Windows systems that provide NTVDM.

The utility expects the conventional 12-line `DORINFOx.DEF` structure using
line-feed-delimited text, normally DOS CR/LF line endings. It recognizes the
common malformed 11-line form where caller last-name line 8 was omitted.

The file must be smaller than 4096 bytes. Normal DORINFO files are far smaller.

## Safety

FIXDEF writes a temporary `DORINFOx.$$$` file and then replaces the generated
drop file. DORINFO files are normally recreated for every door launch, but
testing a new installation with a noncritical account is recommended.

FIXDEF does not alter:

- the caller's first name,
- a nonblank last name,
- port or baud information,
- security or time values,
- any other DORINFO field.

## Building from source

GNU binutils commands:

```sh
as --32 -o FIXDEF.O SOURCE/FIXDEF.S
ld -m elf_i386 -Ttext 0 --oformat binary -e _start \
  -o FIXDEF.COM FIXDEF.O
```

The resulting `FIXDEF.COM` should match the SHA-256 value in
`SHA256SUMS.TXT`.

## Package contents

- `FIXDEF.COM` - executable DOS utility
- `README.MD` - complete documentation
- `README.TXT` - DOS-friendly documentation
- `FILE_ID.DIZ` - archive description
- `EXAMPLE.BAT` - generic integration example
- `CHANGELOG.MD` - release history
- `LICENSE` - MIT license
- `MANIFEST.TXT` - package file list
- `SHA256SUMS.TXT` - file checksums
- `SOURCE/FIXDEF.S` - assembly source
- `SOURCE/BUILD.MD` - build instructions
- `TESTS/` - malformed, valid, and expected-output examples

## License

MIT. See `LICENSE`.
