# Building FIXDEF

FIXDEF is written in GNU assembler syntax for a 16-bit DOS `.COM` program.

## Requirements

- GNU assembler (`as`)
- GNU linker (`ld`) with i386 ELF support

## Build

From the package root:

```sh
as --32 -o FIXDEF.O SOURCE/FIXDEF.S
ld -m elf_i386 -Ttext 0 --oformat binary -e _start \
  -o FIXDEF.COM FIXDEF.O
```

The source uses an explicit DOS `.COM` load base of `0x100`, so the binary is
linked with `-Ttext 0`.

## Verify

```sh
sha256sum FIXDEF.COM
```

Compare the result with `SHA256SUMS.TXT`.

## Notes

- `FIXDEF.COM` must remain below the DOS `.COM` size limit.
- The current implementation uses a 4096-byte input buffer.
- The program uses DOS interrupt `21h` services for file I/O and output.
