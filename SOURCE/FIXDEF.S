# FIXDEF v1.0
# 16-bit DOS .COM utility for repairing a missing or blank caller
# last-name field in DORINFO1.DEF through DORINFO9.DEF.
#
# Build with GNU binutils:
#   as --32 -o FIXDEF.O FIXDEF.S
#   ld -m elf_i386 -Ttext 0 --oformat binary -e _start -o FIXDEF.COM FIXDEF.O
#
.code16
.section .text
.global _start
.set BASE, 0x100

_start:
    push %cs
    pop %ds
    push %cs
    pop %es

    # Auto-detect DORINFO1.DEF through DORINFO9.DEF in current directory.
    movb $'1', (filename_digit+BASE)
    movb $'1', (tempname_digit+BASE)

detect_loop:
    mov $0x3d00, %ax          # DOS open, read-only
    mov $(filename+BASE), %dx
    int $0x21
    jnc file_found

    incb (filename_digit+BASE)
    incb (tempname_digit+BASE)
    cmpb $':', (filename_digit+BASE)   # one past '9'
    jne detect_loop

    mov $(msg_detectfail+BASE), %dx
    call print
    jmp exit_err

file_found:
    mov %ax, %bx              # BX = open input handle

    # Read the complete small DORINFO file.
    mov $0x3f00, %ax
    mov $4096, %cx
    mov $(buffer+BASE), %dx
    int $0x21
    jc read_fail
    mov %ax, (filelen+BASE)

    mov $0x3e00, %ax          # close input
    int $0x21

    # Count LF characters and remember start of line 8 (after 7th LF).
    xor %dx, %dx              # DL = LF count
    movw $0, (insertp+BASE)
    mov $(buffer+BASE), %si
    mov (filelen+BASE), %cx
scan_file:
    jcxz scan_done
    lodsb
    dec %cx
    cmp $10, %al
    jne scan_file
    inc %dl
    cmp $7, %dl
    jne scan_file
    mov %si, (insertp+BASE)
    jmp scan_file

scan_done:
    cmpw $0, (insertp+BASE)
    je bad_format

    # Some converters omit caller last-name line 8, yielding 11 LF characters.
    cmp $11, %dl
    je missing_line

    # Also repair a present but blank/whitespace-only line 8.
    cmp $12, %dl
    jne bad_format
    mov (insertp+BASE), %si

check_blank_line8:
    movb (%si), %al
    cmp $' ', %al
    je blank_skip
    cmp $9, %al
    je blank_skip
    cmp $13, %al
    je blank_cr
    cmp $10, %al
    je blank_lf
    jmp no_change

blank_skip:
    inc %si
    jmp check_blank_line8

blank_cr:
    cmpb $10, 1(%si)
    jne bad_format
    add $2, %si
    mov %si, (suffixp+BASE)
    jmp rewrite_file

blank_lf:
    inc %si
    mov %si, (suffixp+BASE)
    jmp rewrite_file

missing_line:
    mov (insertp+BASE), %ax
    mov %ax, (suffixp+BASE)

rewrite_file:
    # Create/truncate DORINFO?.$$$ beside the selected source file.
    mov $0x3c00, %ax
    xor %cx, %cx
    mov $(tempname+BASE), %dx
    int $0x21
    jc write_fail
    mov %ax, %bx

    # Write everything through line 7.
    mov (insertp+BASE), %cx
    sub $(buffer+BASE), %cx
    mov $0x4000, %ax
    mov $(buffer+BASE), %dx
    int $0x21
    jc temp_close_fail

    # Write fallback last name line: 1 + CR/LF.
    mov $0x4000, %ax
    mov $3, %cx
    mov $(fallback+BASE), %dx
    int $0x21
    jc temp_close_fail

    # Write remainder, skipping an existing blank line when applicable.
    mov (filelen+BASE), %cx
    mov (suffixp+BASE), %ax
    sub $(buffer+BASE), %ax
    sub %ax, %cx
    mov $0x4000, %ax
    mov (suffixp+BASE), %dx
    int $0x21
    jc temp_close_fail

    mov $0x3e00, %ax
    int $0x21

    # Replace original with corrected temporary file.
    mov $0x4100, %ax
    mov $(filename+BASE), %dx
    int $0x21
    jc replace_fail

    push %ds
    pop %es
    mov $0x5600, %ax
    mov $(tempname+BASE), %dx
    mov $(filename+BASE), %di
    int $0x21
    jc replace_fail

    mov $(msg_fixed+BASE), %dx
    call print
    call print_selected
    jmp exit_ok

no_change:
    mov $(msg_nochange+BASE), %dx
    call print
    call print_selected
    jmp exit_ok

read_fail:
    mov $0x3e00, %ax
    int $0x21
    mov $(msg_readfail+BASE), %dx
    call print
    call print_selected
    jmp exit_err

temp_close_fail:
    push %ax
    mov $0x3e00, %ax
    int $0x21
    pop %ax

write_fail:
    mov $(msg_writefail+BASE), %dx
    call print
    call print_selected
    jmp exit_err

replace_fail:
    mov $(msg_replacefail+BASE), %dx
    call print
    call print_selected
    jmp exit_err

bad_format:
    mov $(msg_badformat+BASE), %dx
    call print
    call print_selected
    jmp exit_err

print:
    mov $0x0900, %ax
    int $0x21
    ret

print_selected:
    mov $(msg_file+BASE), %dx
    call print

    mov $0x4000, %ax          # write filename to stdout
    mov $1, %bx
    mov $12, %cx              # DORINFO?.DEF is always 12 chars
    mov $(filename+BASE), %dx
    int $0x21

    mov $(crlf+BASE), %dx
    call print
    ret

exit_ok:
    mov $0x4c00, %ax
    int $0x21

exit_err:
    mov $0x4c01, %ax
    int $0x21

filename:
    .ascii "DORINFO"
filename_digit:
    .ascii "1"
    .asciz ".DEF"

tempname:
    .ascii "DORINFO"
tempname_digit:
    .ascii "1"
    .asciz ".$$$"

fallback:        .ascii "1\r\n"
msg_fixed:       .ascii "FIXDEF: inserted missing last name 1.\r\n$"
msg_nochange:    .ascii "FIXDEF: no change needed.\r\n$"
msg_file:        .ascii "FIXDEF: file = $"
msg_detectfail:  .ascii "FIXDEF ERROR: no DORINFO1.DEF through DORINFO9.DEF found.\r\n$"
msg_readfail:    .ascii "FIXDEF ERROR: cannot read selected DORINFO file.\r\n$"
msg_writefail:   .ascii "FIXDEF ERROR: cannot write temporary file.\r\n$"
msg_replacefail: .ascii "FIXDEF ERROR: cannot replace selected DORINFO file.\r\n$"
msg_badformat:   .ascii "FIXDEF ERROR: unexpected DORINFO format.\r\n$"
crlf:            .ascii "\r\n$"
filelen:         .word 0
insertp:         .word 0
suffixp:         .word 0
buffer:          .space 4096
