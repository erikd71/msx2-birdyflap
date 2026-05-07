PPI_PORT_A   equ $a8    ; Primary slot select
PPI_PORT_B   equ $a9    ; Read keyboard matrix
PPI_PORT_C   equ $aa
PPI_PORT_D   equ $ab


; Read keyboard as a replacement of BIOS routine SNSMAT (but doesn't enable interrupts)
; INPUT : A = row number (0-7)
; RETURN: A = bitmask of keys pressed in that row (1 = open, 0 = pressed)
PPI_Get_SNSMAT:
    push bc
    ld c, a
    in a, (PPI_PORT_C)
    and $f0
    or c
    out (PPI_PORT_C), a
    in a, (PPI_PORT_B)
    pop bc
    ret

PPI_CLICK_TOGGLE:
    push af
    in a, (PPI_PORT_C)
    xor %10000000
    out (PPI_PORT_C), a
    pop af
    ret

PPI_CLICK_ON:
    push af
    in a, (PPI_PORT_C)
    or %10000000
    out (PPI_PORT_C), a
    pop af
    ret

PPI_CLICK_OFF:
    push af
    in a, (PPI_PORT_C)
    and %01111111
    out (PPI_PORT_C), a
    pop af
    ret