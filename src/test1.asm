; Just a simple test to do a very basic smooth scroll on MSX1.
; Not used in the actual game.
    org $4000

    db "AB"             ; ROM Signature 🆔
    dw Start            ; Execution address
    dw 0, 0, 0, 0, 0, 0 

;------------------------------------------------------------------------------
; BIOS variables:
HTIMI       equ $fd9f
EXTINT      equ $fd9a
BAKCLR      equ $f3e9

; User variables:
CLEAN_SP    equ $c000
COUNTER     equ $c002
LINECOLOR   equ $c004
NAMETABLE   equ $c100
NAMETABLE1  equ $c200
PATTABLE    equ $c400

; Debug variables:
DEBUG_TIMING equ 0      ; Set to 1 to visualize frame timing, 0 to disable
;------------------------------------------------------------------------------

Start:
    di
    im 1
    ld (CLEAN_SP), sp   ; Save the "Clean" Stack Pointer so we can restore it later

    ; Set up VBLANK interrupt hook (EXTINT instead of HTIMI)
    ld a, $C3           ; JP
    ld (EXTINT), a      ; Write JP to the hook start
    ld hl, VBLANK       ; Get the address of our VBLANK routine
    ld (EXTINT+1), hl   ; Write the address after the JP

    xor a
    ld (COUNTER), a
    ld (LINECOLOR), a

    call InitScreen1
    call ClearRAMNameTable

    ld hl, Screen
    ld de, NAMETABLE1
    ld bc, 512
    ldir
    
    call RAMToVRAM
    call InitPATTABLE
    call PATTABLEToVRAM
    ei
    ; fall through to BusyLoop:
   
;------------------------------------------------------------------------------
; The main loop (thia executes after that VBLANK routine)
;------------------------------------------------------------------------------
BusyLoop:
    di

    ; Update COUNTER
    ld a, (COUNTER)
    inc a
    ld (COUNTER), a
    and 7
    jr nz, FineScroll

CoarseScroll:
    push af
    ld hl, NAMETABLE1   ; Start of our 16-row buffer
    ld d, 16            ; Counter for 16 rows
.rowLoop:
    push de             ; Save row counter
    push hl             ; Save start of this row
    
    ld a, (hl)          ; 1. Grab the leftmost tile (to wrap it)
    
    ld e, l             ; 2. Set up LDIR
    ld d, h             ; DE = Start of row
    inc hl              ; HL = Start of row + 1
    ld bc, 31           ; 3. Shift 31 tiles left
    ldir                
    
    ld (de), a          ; 4. Put the "wrapped" tile at the end (column 31)
    
    pop hl              ; Restore start of this row
    ld de, 32           ; Move to the next row
    add hl, de
    
    pop de              ; Restore row counter
    dec d
    jr nz, .rowLoop
    pop af

FineScroll:
    push af
    ld hl,Entering
    ld b,0
    ld c,a
    add hl,bc
    ld a,(hl)
    ld (PATTABLE + 16), a
    ld (PATTABLE + 17), a
    ld (PATTABLE + 18), a
    ld (PATTABLE + 19), a
    ld (PATTABLE + 20), a
    ld (PATTABLE + 21), a
    ld (PATTABLE + 22), a
    ld (PATTABLE + 23), a
    pop af
    ld hl,Leaving
    ld c,a
    add hl,bc
    ld a,(hl)
    ld (PATTABLE + 24), a
    ld (PATTABLE + 25), a
    ld (PATTABLE + 26), a
    ld (PATTABLE + 27), a
    ld (PATTABLE + 28), a
    ld (PATTABLE + 29), a
    ld (PATTABLE + 30), a
    ld (PATTABLE + 31), a

BusyLoopFinished:
    if DEBUG_TIMING = 1
        ld a, 0
        out ($99), a        ; Send color value to VDP Port $99
        ld a, $87           ; $80 (Register Write) + 7 (Register #)
        out ($99), a        ; Tell VDP: "Update Register 7"
    endif

    ei
    halt
    jr BusyLoop

;------------------------------------------------------------------------------
; The main VBLANK routine
;------------------------------------------------------------------------------
VBLANK:
    di
    in a, ($99)         ; ack the VDP interrupt

    ; Check for line interrupt
    ;ld a, 1
    ;out ($99), a        ; Select Status Register 1
    ;ld a, $8f
    ;out ($99), a
    ;in a, ($99)         ; Read Status Register 1
    ;bit 0, a            ; Check line interrupt
    ;jr nz, HBLANK

    if DEBUG_TIMING = 1
        ld a, 6
        out ($99), a        ; Send color value to VDP Port $99
        ld a, $87           ; $80 (Register Write) + 7 (Register #)
        out ($99), a        ; Tell VDP: "Update Register 7"
    endif


    ld a, (COUNTER)
    and 7
    jr nz, .updatePATTABLE

    call RAMToVRAM1     ; Copy our RAM NAMETABLE buffer to VRAM
.updatePATTABLE    
    call PATTABLEToVRAM

    ld sp, (CLEAN_SP)   ; Reset the Stack Pointer. This ignores everything the BIOS pushed
    ei
    jp BusyLoop         ; We can't 'reti' because we didn't use the interrupt's return address.

HBLANK:



;------------------------------------------------------------------------------
; Helper routines
;------------------------------------------------------------------------------

; Initialize screen 1
InitScreen1:
    ; Reg 0: Mode bits (Screen 1 = 00)
    ld a, %00000000
    out ($99), a
    ld a, $80
    out ($99), a

    ; Reg 1: 16K, INT, 16x16
    ld a, %01100010 ;$62
    out ($99), a
    ld a, $81
    out ($99), a

    ; Reg 2: Name Table Base (at $1800)
    ld a, $06       ; $06 * $400 = $1800
    out ($99), a
    ld a, $82
    out ($99), a

    ; Reg 4: Pattern Table Base (at $0000)
    ld a, $00
    out ($99), a
    ld a, $84
    out ($99), a
    
    ; Reg 7: Text Color / Border (White text, Black background)
    ld a, $F0
    out ($99), a
    ld a, $87
    out ($99), a

    ; Reg 9: Force to 50Hz (MSX2 and up only)
    ;ld a, %00000010     ; Bit 1 = 1 sets 50Hz (Register 9)
    ;out ($99), a
    ;ld a, $89           ; Write to Register 9
    ;out ($99), a

    ret

; Copies 768 bytes from VRAM $1800 to RAM
VRAMToRAM:
    ; 1. Set VDP to Read Mode at $1800
    ld a, $00           ; Low byte
    out ($99), a
    ld a, $18           ; High byte ($18 = %00011000). Bits 6-7 must be 00 for Read mode
    out ($99), a

    ; 2. Read 768 bytes using INIR
    ld hl, NAMETABLE    ; Destination in RAM
    ld c, $98           ; VDP Data Port
    ld b, 0             ; INIR/OTIR with B=0 means 256 iterations
    inir                ; Read 256 bytes
    inir                ; Read 256 bytes
    inir                ; Read 256 bytes
    ret

; Copies 768 bytes from RAM to VRAM $1800
RAMToVRAM:
    ; 1. Set VDP to Write Mode at $1800
    ld a, $00           ; Low byte
    out ($99), a
    ld a, $18           ; High byte
    or $40              ; Set bit 6 for Write mode ($40 | $18 = $58)
    out ($99), a

    ; 2. Blast 768 bytes using OTIR
    ld hl, NAMETABLE    ; Source in RAM
    ld c, $98           ; VDP Data Port
    ld b, 0             ; 256 iterations
    otir                ; Transfer 256
    otir                ; Transfer 256
    otir                ; Transfer 256
    ret

; Copies 512 bytes from RAM to VRAM $1900
RAMToVRAM1:
    ; 1. Set VDP to Write Mode at $1900
    ld a, $00           ; Low byte
    out ($99), a
    ld a, $19           ; High byte
    or $40              ; Set bit 6 for Write mode ($40 | $18 = $58)
    out ($99), a

    ; 2. Blast 512 bytes using OTIR
    ld hl, NAMETABLE1   ; Source in RAM
    ld c, $98           ; VDP Data Port
    ld b, 0             ; 256 iterations
    otir                ; Transfer 256
    otir                ; Transfer 256
    ret

ClearRAMNameTable:
    ld hl, NAMETABLE      ; $C100
    ld (hl), 0            ; Set the first byte to Tile #0 (usually blank)
    ld de, NAMETABLE + 1  ; Destination is source + 1
    ld bc, 767            ; Fill the remaining 767 bytes
    ldir                  ; This propagates the 0 through the whole buffer
    ret

InitPATTABLE:
    ld hl, Patterns
    ld de, PATTABLE
    ld bc, 32
    ldir
    ret

PATTABLEToVRAM:
    xor a
    out ($99), a
    or $40
    out ($99), a
    
    ld hl, PATTABLE
    ld c, $98
    ld b, 32            ; 32 bytes for 4 characters
    otir
    ret


Patterns:
    db 0, 0, 0, 0, 0, 0, 0, 0                   ; 0 empty
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff   ; 1 filled
    db 0, 0, 0, 0, 0, 0, 0, 0                   ; 2 entering
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff   ; 3 leaving
Entering:
    db 0,1,3,7,15,31,63,127
Leaving:
    db 255,254,252,248,240,224,192,128

Screen:
    db 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,0,2,3,0,0,0
    db 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,0,2,3,0,0,0
    db 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,0,2,3,0,0,0
    db 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,2,1,1,3,0,0
    db 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,2,1,1,3,0,0
    db 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,2,1,1,3,0,0
    db 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,2,1,1,3,0,0
    db 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,2,1,1,3,0,0
    db 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,2,1,1,3,0,0
    db 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0, 0,0,2,1,1,3,0,0
    db 0,0,2,1,3,0,0,0, 0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,2, 1,1,1,1,1,1,1,3
    db 0,0,2,1,3,0,0,0, 0,2,1,1,1,3,0,0, 0,0,0,0,0,0,0,2, 1,1,1,1,1,1,1,3
    db 1,1,1,1,1,1,1,3, 0,0,0,0,0,0,0,2, 1,1,1,1,1,1,1,1, 1,1,1,1,1,1,1,1
    db 1,1,1,1,1,1,1,3, 0,0,0,0,0,0,0,2, 1,1,1,1,1,1,1,1, 1,1,1,1,1,1,1,1
    db 1,1,1,1,1,1,1,3, 0,0,0,0,0,0,0,2, 1,1,1,1,1,1,1,1, 1,1,1,1,1,1,1,1
    db 1,1,1,1,1,1,1,3, 0,0,0,0,0,0,0,2, 1,1,1,1,1,1,1,1, 1,1,1,1,1,1,1,1


; Pad to a 16K ROM
    ds $8000 - $ , 0  ; "Define Space" from current address ($) up to $8000