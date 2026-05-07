; VDP ports on MSX
VDP_PORT_ADDR       equ $99
VDP_PORT_DATA       equ $98
VDP_PORT_PALETTE    equ $9A    ; Port 2: Palette Data

; VDP write bits
VDP_REG_WRITE_BIT   equ $80
VDP_VRAM_WRITE_BIT  equ $40

; VDP VRAM addressing
VDP_PATTERNTABLE    equ $0000
VDP_PATTERNTABLE1   equ $0800
VDP_PATTERNTABLE2   equ $1000
VDP_NAMETABLE       equ $1800
VDP_COLORTABLE      equ $2000
VDP_COLORTABLE1     equ $2800
VDP_COLORTABLE2     equ $3000
VDP_SPRITE_PATTERNS equ $3800
VDP_SAT             equ $1E00
VDP_SPRITE_COL      equ $1C00

VDP_NAMETABLE_SIZE  equ $0300

; Backbuffer addresses in RAM
VDP_BB_TNT_ADDR     equ $C400   ; Tile Name Table (TNT) backbuffer
VDP_BB_SAT_ADDR     equ $C700   ; Sprite Attribute Table (SAT) backbuffer


; Set VDP address for Writing
; Input: HL = VRAM Address (0 to $3FFF for standard Screen 4)
VDP_SetWrite:
    ld a, l
    out (VDP_PORT_ADDR), a      ; Send low byte of address
    ld a, h
    and %00111111               ; Ensure top 2 bits are 0 for 'write' mode
    or  VDP_VRAM_WRITE_BIT      ; Indicate 'write to VRAM'
    out (VDP_PORT_ADDR), a
    ret

; Copy data from RAM to VRAM
; Input: HL = Source RAM address
;        DE = Destination VRAM address
;        BC = Number of bytes to copy
VDP_CopyToVRAM:
    push bc
    ex de, hl
    call VDP_SetWrite
    pop bc
    ex de, hl

    ; Prepare for block copy
    ld a, b                     ; Save high byte of count in D
    ld d, a
    ld b, c                     ; Low byte of count in B
    ld c, VDP_PORT_DATA

    ; 1. Copy the partial block (the 'remainder' of BC / 256)
    ld a, b
    and a
    jr z, .check_pages          ; If low byte is 0, skip to full pages
    otir
.check_pages:
    ld a, d
    and a
    ret z                       ; If high byte was 0, we're done
.page_loop:
    ld b, 0                     ; B=0 means 256 bytes for OTIR
    otir
    dec d
    jr nz, .page_loop
    ret


; Input: HL = RAM address of 32 bytes of palette data
VDP_SetPalette:
    xor a                       ; A = 0
    out (VDP_PORT_ADDR), a
    ld a, VDP_REG_WRITE_BIT | 16 ; Register 16 (Palette Pointer)
    out (VDP_PORT_ADDR), a

    ; 2. Send the 32 bytes of data to the Palette Port
    ld bc, $209A            ; B = 32 (bytes), C = $9A (VDP Port 2)
    otir                    ; Fast block output: (C) = (HL), HL++, B--

    ret

; Clear the Backbuffer with a specific tile
; Input: A = Tile index to fill with
VDP_BB_TNT_Clear:
    ld hl, VDP_BB_TNT_ADDR
    ld (hl), a
    ld de, VDP_BB_TNT_ADDR + 1
    ld bc, 767
    ldir                    ; Use Z80's LDIR to fill RAM quickly
    ret

; Copy the Backbuffer to VRAM
; This should be called during VBlank to avoid tearing.
VDP_BB_TNT_CopyToVRAM:
    ; 1. Set VDP to Write Mode at $1800
    ld a, $00                       ; Low byte
    out (VDP_PORT_ADDR), a
    ld a, VDP_VRAM_WRITE_BIT | $18  ; High byte ($18 + bit6 for write mode)
    out (VDP_PORT_ADDR), a

    ; 2. Copy 768 bytes using OTIR
    ld hl, VDP_BB_TNT_ADDR  ; Source in RAM
    ld c, VDP_PORT_DATA     ; VDP Data Port
    ld b, 0                 ; 256 iterations (8 rows)
    otir                        
    otir                        
    otir                    
    ret

; Copy the Backbuffer to VRAM, but only the playfield area.
; This should be called during VBlank to avoid tearing.
VDP_BB_TNT_CopyToVRAM_Playfield:
    ; 1. Set VDP to Write Mode at $1840 (skip first 2 rows)
    ld a, $40                       ; Low byte: 2 rows offset
    out (VDP_PORT_ADDR), a
    ld a, VDP_VRAM_WRITE_BIT | $18  ; High byte ($18 + bit6 for write mode)
    out (VDP_PORT_ADDR), a

    ; 2. Copy 768-64 bytes using OTIR
    ; ld hl, VDP_BB_TNT_ADDR + $40    ; Source in RAM
    ; ld c, VDP_PORT_DATA             ; VDP Data Port
    ; ld b, 0                         ; 256 iterations (8 rows)
    ; otir                
    ; otir                
    ; ld b, 192                       ; 192 iterations (6 rows)
    ; otir                

    ; ; 2. Copy 768-64 bytes using unrolled OUTI to exchange memory consumption for speed
    ld hl, VDP_BB_TNT_ADDR + $40    ; Source in RAM
    ld c, VDP_PORT_DATA             ; VDP Data Port
    ld a, 22 ; 22 rows to copy. Note that we can't use B with DJNZ here (because OUTI modifies B).
.row_loop_VDP_BB_TNT_CopyToVRAM_Playfield:
    rept 32 ; copy 32 columns (full row)
    outi
    endm
    dec a
    jr nz, .row_loop_VDP_BB_TNT_CopyToVRAM_Playfield

    ; call VDP_OUTI_11x32
    ; call VDP_OUTI_11x32
    ret

; VDP_OUTI_11x32:
;     rept 11 ; 11 rows
;     rept 32 ; 32 columns
;     outi
;     endm
;     endm
;     ret

VDP_BB_TNT_ScrollLeft_Playfield:
    ld hl, VDP_BB_TNT_ADDR + 64 + 1 ; Source: 2nd column
    ld de, VDP_BB_TNT_ADDR + 64     ; Destination: 1st column

    ld a, 21 ; 21 rows to scroll. Note that we can't use B with DJNZ here (because LDI modifies BC).
.row_loop_VDP_BB_TNT_ScrollLeft_Playfield:
    rept 31 ; scroll 31 columns (1-31, leaving the last column unchanged)
    ldi
    endm
    inc hl ; hl -> 2nd column of the next row
    inc de ; de -> 1st column of the next row
    dec a
    jr nz, .row_loop_VDP_BB_TNT_ScrollLeft_Playfield

    ; Completely unrolled version. Doesn't seem to be worth it...
    ; rept 21 ; scroll 21 rows
    ; rept 31 ; scroll 31 columns (1-31, leaving the last column unchanged)
    ; ldi
    ; endm
    ; inc hl ; hl -> 2nd column of the next row
    ; inc de ; de -> 1st column of the next row
    ; endm

    ret

VDP_BB_SAT_CopyToVRAM:
    xor a
    out (VDP_PORT_ADDR), a
    ld a, VDP_VRAM_WRITE_BIT | $1E  ; High byte ($1C + bit6 for write mode)
    out (VDP_PORT_ADDR), a
    
    ; ld hl, VDP_BB_SAT_ADDR
    ; ld c, VDP_PORT_DATA
    ; ld b, 32 * 4                    ; 32 sprites * 4
    ; otir

    ; using unrolled OUTI to exchange memory consumption for speed
    ld hl, VDP_BB_SAT_ADDR
    ld c, VDP_PORT_DATA
    rept 128
    outi
    endm

    ret

VDP_BB_SAT_Clear:
    ld a, 255
    ld hl, VDP_BB_SAT_ADDR
    ld (hl), a
    ld de, VDP_BB_SAT_ADDR + 1
    ld bc, 127
    ldir
    ret
    
VDP_InitSCREEN4:
    ld hl, VDP_Table_SCREEN4
    ld b, 12                ; Setting 12 registers (0 to 11)
    ld c, VDP_PORT_ADDR
    ld a, 0                 ; Starting at Register 0
.loop_VDP_InitSCREEN4:
    ld d, (hl)              ; Get value
    out (c), d              ; Send value to $99
    ld e, a                 ; Use E as a temp for the Reg index
    set 7, e                ; Set bit 7 to tell VDP "this is a register write"
    out (c), e              ; Send register number to $99
    inc hl
    inc a                   ; Next register index
    djnz .loop_VDP_InitSCREEN4
    ret

; --- Enable Screen 4 Display ---
VDP_ScreenOn:
    ld a, %11100010        ; Screen ON, 16K mode, Sprite 16x16
    out (VDP_PORT_ADDR), a
    ld a, VDP_REG_WRITE_BIT | 1
    out (VDP_PORT_ADDR), a
    ret

;------------------------------------------------------------------------------
; VDP_BB_PrintString
; Writes an ASCII string to the TNT backbuffer using logical coordinates.
;
; Input:
;   HL = (Row * 32) + Column  (Logical offset 0-767)
;   DE = Address of the string (null-terminated)
;------------------------------------------------------------------------------
VDP_BB_PrintString:
    push de
    push hl
    
    ; 1. Calculate the actual RAM address
    ld de, VDP_BB_TNT_ADDR
    add hl, de              ; HL = VDP_BB_TNT_ADDR + (Row * 32 + Col)
    ex de, hl               ; DE = Destination pointer, HL = Temporary
    
    pop hl                  ; Restore original offset if needed (optional)
    pop hl                  ; HL = String pointer (from original DE)

.print_loop:
    ld a, (hl)              ; Get character from string
    or a                    ; Is it null (0)?
    ret z                   ; If yes, return
    
    ld (de), a              ; Write Tile ID directly to backbuffer
    inc hl                  ; Next character in string
    inc de                  ; Next screen position
    jr .print_loop

VDP_Table_SCREEN4:      ; VDP Register settings for Screen 4 (screen off)
    db %00000100        ; Reg 0:  Screen 4 mode                     [0]	[DG] [IE2] [IE1] [M5] [M4] [M3] [EV]
    db %10100010        ; Reg 1:  16x16 sprites, Disp On, Int On    [46][BL] [IE0] [M1]  [M2] [0]  [SI] [MAG]
    db $06              ; Reg 2:  Name Table ($1800)
    db $FF              ; Reg 3:  Color Table ($2000)
    db $03              ; Reg 4:  Pattern Table ($0000)
    db $3F              ; Reg 5:  Sprite Attributes -> $1E00
    db $07              ; Reg 6:  Sprite Patterns ($3800)
    db $01              ; Reg 7:  Background color (Black)
    db $00              ; Reg 8:  MSX2 Mode Reg 1
    db $00              ; Reg 9:  MSX2 Mode Reg 2 (60Hz)
    db $00              ; Reg 10: Sprite Color Table -> $1C00
    db $00              ; Reg 11: Attribute Table High (0 for 1st 64K)