ROM_START:
    org $4000                   ; Starting address of the ROM
    db "AB"                     ; ROM Header
    dw BOOT
    dw 0, 0, 0, 0, 0, 0

; --- Include dependencies ---
    INCLUDE "vdp.asm"
    INCLUDE "ppi.asm"
    INCLUDE "notes.asm"         ; Musical note definitions (doesn't take up space in iteself)
    INCLUDE "psg.asm"
    INCLUDE "scc.asm"
    INCLUDE "ssp.asm"
    INCLUDE "sounds.asm"
    INCLUDE "music.asm"
    INCLUDE "music2.asm"

; --- BIOS constants  ---
EXTINT          equ $FD9A       ; the EXTINT interrupt hook

SLOT_SELECT     equ $A8         ; Primary slot select register (I/O port)

; --- User constants ---
STATE_TITLE     equ 0
STATE_GETREADY  equ 1
STATE_GAMEPLAY  equ 2
STATE_GAMEDEAD  equ 3
STATE_GAMEOVER  equ 4

NR_TILE_P       equ 16          ; number of tile patterns
NR_FONT_P       equ 96          ; number of font patterns
NR_SPRITE_P     equ 21          ; number of sprite patterns: 2 mask, 8 bird, 10 digits, 1 splat
NR_SPRITE_C     equ 7           ; number of sprite colors (excluding masks): 4 bird, 2 digits, 1 splat
GRAVITY         equ 16          ; the gravity number used to increase BIRD_SPEED
SPRITE_0        equ 10 * 4      ; the sprite pattern of the '0' digit
SPRITE_SPLAT    equ 20 * 4      ; the sprite pattern of the splat sprite

; --- User RAM addresses ---
CLEAN_SP        equ $C000       ; 2 bytes - used to reset SP to a known-clean state
COUNTER         equ $C002       ; 1 byte  - frame counter (fine scroll + game timing)
SCROLL          equ $C003       ; 1 byte  - coarse scroll counter
RNG_SEED        equ $C004       ; 2 bytes - 16-bit XOR-shift RNG state
RNG8            equ $C005       ; (alias) - high byte of RNG_SEED, used as 8-bit random
BIRD_Y          equ $C006       ; 2 bytes - fixed-point Y coordinate (hi=integer, lo=fraction)
BIRD_SPEED      equ $C008       ; 2 bytes - fixed-point Y speed
LAST_SPACE      equ $C00A       ; 1 byte  - previous spacebar state (edge detection)
SCORE           equ $C00B       ; 1 byte  - current score in BCD (00-99)
CUR_PIPE_TILES  equ $C00C       ; 3 bytes - current pipe tile indices (main, top, bottom)
                                ; $C00F   - (1 byte gap)
MAIN_STATE      equ $C010       ; 1 byte  - current game state (STATE_xxx)
COUNTER_TITLE   equ $C011       ; 1 byte  - frame counter for title/getready/gamedead states
LIGHTNING_RNG   equ $C012       ; 1 byte  - Galois LFSR state for lightning timing
LIGHTNING_COLOR_RB equ $C013    ; 1 byte  - current lightning palette RB value ($55→$00, 0=off)
LIGHTNING_COLOR_G  equ $C014    ; 1 byte  - current lightning palette G value ($05→$00)
HIGH_SCORE      equ $C015       ; 1 byte  - high score in BCD (session only, resets on boot)
TILE_BUFFER     equ $C100       ; 8 bytes - RAM buffer for animated floor tile pattern

; --- Cheat mode address ---
CHEAT_GODMODE   equ $CE00       ; set to 1 to enable godmode (no collisions)

; --- Debug constants ---
DEBUG_TIMING    equ 0           ; Set to 1 to visualize frame timing using border color changes

;------------------------------------------------------------------------------
; The starting point to boot the ROM
;------------------------------------------------------------------------------
BOOT:
    di
    im 1
    ld (CLEAN_SP), sp               ; Save the "clean" Stack Pointer so we can restore it later

    ; Set up the VBLANK interrupt hook (EXTINT: JP VBLANK)
    ld a, $C3                       ; $C3 = JP
    ld (EXTINT), a
    ld hl, VBLANK 
    ld (EXTINT+1), hl

    ; Ensure page 2 maps to the same slot as page 1 (this cartridge).
    in a, (SLOT_SELECT)
    ld b, a
    and %00001100               ; Extract page 1 slot bits (3-2)
    add a, a                    ; Shift to bits (4-3)
    add a, a                    ; Shift to bits (5-4) for page 2
    ld c, a
    ld a, b
    and %11001111               ; Clear page 2 slot bits
    or c
    out (SLOT_SELECT), a

    ; Initialize screen mode, palette, sprites, tiles
    call VDP_InitSCREEN4
    ld hl, PALETTE
    call VDP_SetPalette
    call Init_Sprite_Patterns
    call Init_Sprite_Colors
    call Init_Tiles
    
    ; Initialize sound system
    call SSP_Init
   
    xor a
    ld (HIGH_SCORE), a
    ld (LIGHTNING_COLOR_RB), a
    ld (LIGHTNING_COLOR_G), a
    ld a, $A5
    ld (LIGHTNING_RNG), a

    ; Start at the Title Screen
    call SetState_TITLE
    call VDP_ScreenOn                   


    ; check for godmode cheat at startup
    xor a
    ld (CHEAT_GODMODE), a           ; disable godmode by default
    ld a, 7
    call PPI_Get_SNSMAT             ; BIOS SNSMAT (Sense Matrix Row 7)
    and 32                          ; Isolate Bit 5 (Backspace)
    jr nz, MainLoop                 ; skip godmode if backspace is not held
                                    ; enable godmode:
    ld a, 1
    ld (CHEAT_GODMODE), a           ; enable godmode if backspace is held at startup
    ; continue to the main loop:


;------------------------------------------------------------------------------
; The main CPU loop (executed after VBLANK)
;------------------------------------------------------------------------------
MainLoop:
    di
    ; --- Update sound ---
    call SSP_Update

    ; --- Jump to the current STATE loop ---
    ld a, (MAIN_STATE)
    cp STATE_GAMEPLAY
    jr z, MainLoop_GAMPLAY
    cp STATE_TITLE
    jp z, MainLoop_TITLE
    cp STATE_GETREADY
    jp z, MainLoop_GETREADY
    cp STATE_GAMEDEAD
    jp z, MainLoop_GAMEDEAD
    cp STATE_GAMEOVER
    jp z, MainLoop_GAMEOVER


;------------------------------------------------------------------------------
; The main CPU Gameplay loop
;------------------------------------------------------------------------------
MainLoop_GAMPLAY:
    ; --- Update COUNTER ---
    ld a, (COUNTER)
    inc a
    ld (COUNTER), a

    ; --- Coarse-scroll the playfield every 8 frames ---
    and 7
    call z, ScrollPlayField

    call BirdLogic

    ; --- rotate floor tile pattern for a parallax effect ---
    ld a, (COUNTER)
    and 3
    jr nz, .dont_rotate_floor
    ld hl, TILE_BUFFER
    ld b, 8
.next_FloorTileByte:    
    ld a, (hl)
    rlca
    ld (hl), a
    inc hl
    djnz .next_FloorTileByte
.dont_rotate_floor:

    ; --- Move border-masking sprites in backbuffer (simple-stupid but fast) ---
    ld a, (COUNTER)
    and 7                           ; fine scroll offset from COUNTER
    or 16                           ; X = 16 + offset for the left border
    ld (VDP_BB_SAT_ADDR +  0 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR +  1 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR +  2 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR +  3 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR +  4 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR +  5 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR +  6 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR +  7 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR +  8 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR +  9 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR + 10 * 4 + 1), a

    or 248                          ; X = 248 + offset for the right border
    ld (VDP_BB_SAT_ADDR + 12 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR + 13 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR + 14 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR + 15 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR + 16 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR + 17 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR + 18 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR + 19 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR + 20 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR + 21 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR + 22 * 4 + 1), a

    and 7
    or 64                           ; X = 64 + offset for the bird sprites
    ld (VDP_BB_SAT_ADDR + 24 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR + 25 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR + 26 * 4 + 1), a
    ld (VDP_BB_SAT_ADDR + 27 * 4 + 1), a

    and 7
    add a, $71                      ; x-adjust score sprites
    ld (VDP_BB_SAT_ADDR + 28 * 4 + 1), a
    ld a, (COUNTER)
    and 7
    add a, $7f
    ld (VDP_BB_SAT_ADDR + 29 * 4 + 1), a

    ; Set bird Y coordinate
    ld a, (BIRD_Y + 1)                    
    ld (VDP_BB_SAT_ADDR + 24 * 4 + 0), a
    ld (VDP_BB_SAT_ADDR + 25 * 4 + 0), a
    ld (VDP_BB_SAT_ADDR + 26 * 4 + 0), a
    ld (VDP_BB_SAT_ADDR + 27 * 4 + 0), a

.MainLoop_finish:
    if DEBUG_TIMING = 1             ; DEBUG: set border color (R#7) to 0 when all is done
        ld a, 0
        out (VDP_PORT_ADDR), a
        ld a, VDP_REG_WRITE_BIT | 7
        out (VDP_PORT_ADDR), a
    endif

    ld sp, (CLEAN_SP)               ; Reset the Stack Pointer. This ignores everything the BIOS pushed. Kind of a hack, but it works reliably without having to know about the BIOS.
    ei
    halt
    jp MainLoop                     ; Just to be sure, but the interrupt will jump back anyway


;------------------------------------------------------------------------------
; The main gameplay logic
;------------------------------------------------------------------------------
BirdLogic:
    ; --- 1. Apply Gravity to Speed ---
    ld hl, (BIRD_SPEED)
    ld de, GRAVITY          ; Your constant (16)
    add hl, de
    ld (BIRD_SPEED), hl

    ; --- 2. Edge Detection for Spacebar ---
    ld a, 8
    call PPI_Get_SNSMAT     ; BIOS SNSMAT (Sense Matrix Row 8)
    and 1                   ; Isolate Bit 0 (Space)
    ld b, a                 ; B = Current state (0=pressed, 1=open)
    ld a, (LAST_SPACE)
    cp b                    ; Compare old state with new state
    jr z, .done_input       ; If they are the same, nothing changed

    ; State changed! Update the saved state now
    ld a, b
    ld (LAST_SPACE), a

    ; Check if the change was a "Press" (transition 1 -> 0)
    ld a, b
    cp 0                    ; Is it currently pressed?
    jr nz, .no_flap         ; If current is 1, it was a "Release,"

    ; --- 3. The Flap ---
    ld hl, -384             ; Upward impulse
    ld (BIRD_SPEED), hl

    ld a, 2                 ; Channel 2
    ld hl, SoundString_Flap
    call SSP_Start_SoundString

    ; -- update sprite
    ld hl, VDP_BB_SAT_ADDR + 24 * 4 + 2
    ld (hl), 24
    ld hl, VDP_BB_SAT_ADDR + 25 * 4 + 2
    ld (hl), 28
    ld hl, VDP_BB_SAT_ADDR + 26 * 4 + 2
    ld (hl), 32
    ld hl, VDP_BB_SAT_ADDR + 27 * 4 + 2
    ld (hl), 36
    jr .done_input

.no_flap
    ; -- update sprite
    ld hl, VDP_BB_SAT_ADDR + 24 * 4 + 2
    ld (hl), 8
    ld hl, VDP_BB_SAT_ADDR + 25 * 4 + 2
    ld (hl), 12
    ld hl, VDP_BB_SAT_ADDR + 26 * 4 + 2
    ld (hl), 16
    ld hl, VDP_BB_SAT_ADDR + 27 * 4 + 2
    ld (hl), 20

.done_input:
    ; --- 4. Apply Speed to Position ---
    ld hl, (BIRD_Y)
    ld de, (BIRD_SPEED)
    add hl, de
    ld a, h
    cp 13                   
    jr nc, .store_BIRDY     
    ld h, 13                ; the bird can't go higher than y=13
.store_BIRDY
    ld (BIRD_Y), hl

    ld a, (CHEAT_GODMODE)
    cp 0
    ret nz                 ; godmode enabled, skip collision check

    call CheckCollision
    call nz, SetState_GAMEDEAD

    ret

; Check collision with the bird and the background.
; If the Z flag is unset, the bird collides.
CheckCollision:
    ; --- Calculate Top-Edge Tile ---
    ld a, (BIRD_Y + 1)      ; Get Integer Y
    add a, 5                ; Offset slightly into the sprite for "fairer" hitbox
    srl a                   ; Shift right 3 times to divide by 8
    srl a
    srl a                   ; A = Row Index (0-23)
    
    call GetTileAtBirdXY     ; Returns Tile ID in A
    and ~7                   ; 1st 8 tiles don't collide
    ret nz                   ; If Z is not set, we collide

    ; --- Calculate Bottom-Edge Tile ---
    ld a, (BIRD_Y + 1)
    add a, 13               ; Bird is 16px tall, check near bottom
    srl a
    srl a
    srl a
    
    call GetTileAtBirdXY
    and ~7                  ; 1st 8 tiles don't collide
    ret                     ; Returns Z if clear, NZ hit

; --- Helper: Get Tile ID from TNT Backbuffer ---
; Input: A = Row (0-23)
; Output: A = Tile ID
GetTileAtBirdXY:
    ld l, a
    ld h, 0
    add hl, hl              ; HL = Row * 2
    add hl, hl              ; HL = Row * 4
    add hl, hl              ; HL = Row * 8
    add hl, hl              ; HL = Row * 16
    add hl, hl              ; HL = Row * 32
    
    ld de, VDP_BB_TNT_ADDR + 9 ; Add base + 9th column (X=72)
    add hl, de
    ld a, (hl)              ; Read Tile ID from RAM backbuffer
    ret

ScrollPlayField:
    call VDP_BB_TNT_ScrollLeft_Playfield

    ld a, (SCROLL)
    inc a
    ld (SCROLL), a

    and 12
    jr nz, .emptyColumn
    jr .pipeColumn
.emptyColumn
    call Get_Random

    ld a, (SCORE)
    cp $99
    jr z, ...emptyIsWall
    
    ld a, 0
    jr ..setup_EmptyOrWallColumn

...emptyIsWall
    ld a, 8
    jr ..setup_EmptyOrWallColumn

..setup_EmptyOrWallColumn
    ld hl, VDP_BB_TNT_ADDR + 64 + 31
    ld de, 32                       ; row length
    ld b, 21                        ; 21 rows
..next_EmptyRow
    ld (hl), a
    add hl, de
    djnz ..next_EmptyRow
    ret

.pipeColumn
    ld a, (RNG8)
    and 15
    jr nz, ..setPipeHeight
    inc a                           ; prevent 0-length pipe
..setPipeHeight
    ld c, a

    ; get the offset within a 4-tile pipe graphic
    ld a, (SCROLL)
    and 3

    ; The score is updated here when a new pipe is rendered, but that could be improved...
    call z, Increase_Score
    
    ld d, 0                         
    ld e, a
    ; determine the main pipe tile and put it in A
    ld hl, PIPE_TILES
    add hl, de
    ld a, (hl)                      ; look-up the character
    ld (CUR_PIPE_TILES), a
    push af                         ; store main pipe tile
    ld hl, PIPE_TILES_TOP_END
    add hl, de
    ld a, (hl)
    ld (CUR_PIPE_TILES + 1), a
    ld hl, PIPE_TILES_BOTTOM_END
    add hl, de
    ld a, (hl)
    ld (CUR_PIPE_TILES + 2), a
    pop af                          ; restore main pipe tile

..draw_Pipe
    ld hl, VDP_BB_TNT_ADDR + 64 + 31
    ld de, 32                       ; row skip
    ld b, c                         ; random
..next_PipeRow
    ld (hl), a
    add hl, de
    djnz ..next_PipeRow

    push af                         ; push main pipe tile
    ; draw pipe top-end
    ld a, (CUR_PIPE_TILES + 1)
    ld (hl), a
    add hl, de

    ; draw the gap simple-stupid
    ld (hl), 0
    add hl, de                      
    ld (hl), 0
    add hl, de
    ld (hl), 0
    add hl, de
    ld (hl), 0
    add hl, de

    ; draw pipe bottom-end
    ld a, (CUR_PIPE_TILES + 2)
    ld (hl), a
    add hl, de

    ; calculate remainder
    ld a, 21 - 6                    ; total height - gap - caps
    sub c
    jr z, ..skip_PipeRow_Bottom
    ld b, a                         ; remaining height = 21 - 6 - c

    pop af                          ; restore main tile
..next_PipeRow_Bottom
    ld (hl), a
    add hl, de
    djnz ..next_PipeRow_Bottom

    ret

..skip_PipeRow_Bottom
    pop af
    ret

;------------------------------------------------------------------------------
; Increase the score and update the sprites that render the score accordingly.
;------------------------------------------------------------------------------
Increase_Score:
    push af

    ; Check if score is already at 99
    ld a, (SCORE)
    cp $99
    jr z, .skip_Increase_Score

    ; Increase score in BCD
    pop af                          ; restore AF just to restore F for DAA (after the CP)
    push af                         ; push it back after preserving flags to keep the stack clean
    ld a, (SCORE)
    inc a
    daa
    ld (SCORE), a

    ; Update score sprites (28 and 29 in the SAT)
    ld l, a                         ; save right digit
    and $f0
    srl a
    srl a
    add a, SPRITE_0
    ld (VDP_BB_SAT_ADDR + 28 * 4 + 2), a
    ld a, l
    and $0f
    add a, a
    add a, a
    add a, SPRITE_0
    ld (VDP_BB_SAT_ADDR + 29 * 4 + 2), a

    call Update_Sunset_Palette
.skip_Increase_Score:
    pop af
    ret

;------------------------------------------------------------------------------
; STATE: The player has died
;------------------------------------------------------------------------------
SetState_GAMEDEAD:
    ld a, STATE_GAMEDEAD
    ld (MAIN_STATE), a
    
    xor a
    ld (COUNTER_TITLE), a

    ; --- remove bird sprites ---
    ld hl, VDP_BB_SAT_ADDR + 24 * 4 + 2
    ld (hl), 31 * 4
    ld hl, VDP_BB_SAT_ADDR + 25 * 4 + 2
    ld (hl), 31 * 4
    ld hl, VDP_BB_SAT_ADDR + 26 * 4 + 2
    ld (hl), 31 * 4
    ld hl, VDP_BB_SAT_ADDR + 27 * 4 + 2
    ld (hl), SPRITE_SPLAT

    ; --- Set up splat sprite (30 in SAT) ---
    ld a, (VDP_BB_SAT_ADDR + 24 * 4 + 0)    ; copy bird Y
    ld (VDP_BB_SAT_ADDR + 30 * 4 + 0), a
    ld a, (VDP_BB_SAT_ADDR + 24 * 4 + 1)    ; copy bird X
    ld (VDP_BB_SAT_ADDR + 30 * 4 + 1), a
    ld hl, VDP_BB_SAT_ADDR + 30 * 4 + 2     ; set pattern for sprite 30
    ld (hl), SPRITE_SPLAT

    ld a, $ff                               ; Stop all sound strings
    call SSP_Stop_SoundString

    ld a, 2                                 ; Channel 2
    ld hl, SoundString_Collision
    call SSP_Start_SoundString
    ret

MainLoop_GAMEDEAD:
    ld a, (COUNTER_TITLE)
    inc a
    ld (COUNTER_TITLE), a

    cp 96
    jp nz, .MainLoop_finish
    call SetState_GAMEOVER
    jp .MainLoop_finish

;------------------------------------------------------------------------------
; STATE: Game Over screen
;------------------------------------------------------------------------------
SetState_GAMEOVER:
    ld a, STATE_GAMEOVER
    ld (MAIN_STATE), a

    ; set border color to black
    ld a, 1
    out (VDP_PORT_ADDR), a
    ld a, VDP_REG_WRITE_BIT | 7
    out (VDP_PORT_ADDR), a

    ; check high score and update if needed
    ld a, (SCORE)
    ld h, a
    ld a, (HIGH_SCORE)
    cp h
    jr nc, .no_new_high_score
    ld a, h
    ld (HIGH_SCORE), a
.no_new_high_score:
    
    xor a                       
    ld (COUNTER), a
    ld (COUNTER_TITLE), a
    call VDP_BB_TNT_Clear           ; clear screen
    call VDP_BB_SAT_Clear           ; clear sprites

    ld hl, (11 * 32) + 11
    ld de, STRING_GAME_OVER
    call VDP_BB_PrintString

    ld a, 0                         ; Channel 0
    ld hl, SoundString_GAME_OVER
    call SSP_Start_SoundString

    ret

MainLoop_GAMEOVER:
    ld a, (COUNTER_TITLE)
    inc a
    ld (COUNTER_TITLE), a

    cp 128
    jp nz, .MainLoop_finish
    call SetState_TITLE
    jp .MainLoop_finish

;------------------------------------------------------------------------------
; STATE: Title Screen
;------------------------------------------------------------------------------
SetState_TITLE:
    ld a, STATE_TITLE
    ld (MAIN_STATE), a

    ; reset palette (restores sky color after sunset)
    ld hl, PALETTE
    call VDP_SetPalette

    ; set border color to black
    ld a, 1
    out (VDP_PORT_ADDR), a
    ld a, VDP_REG_WRITE_BIT | 7
    out (VDP_PORT_ADDR), a

    xor a                       
    ld (COUNTER), a
    call VDP_BB_TNT_Clear           ; clear screen
    call VDP_BB_SAT_Clear           ; clear sprites
    ld hl, FLOOR_TILE               ; reset floor tile pattern buffer
    ld de, TILE_BUFFER
    ld bc, 8
    ldir

    ; print title
    ; ld hl, (3 * 32) + 8
    ; ld de, STRING_FLAPPY_BIRD
    ; call VDP_BB_PrintString
    ld hl, (2 * 32) + 11
    ld de, STRING_LOGO_TOP
    call VDP_BB_PrintString
    ld hl, (3 * 32) + 11
    ld de, STRING_LOGO_MIDDLE
    call VDP_BB_PrintString
    ld hl, (4 * 32) + 11
    ld de, STRING_LOGO_BOTTOM
    call VDP_BB_PrintString

    ; Start the music
    ld a, $ff                               ; Stop all sound strings
    call SSP_Stop_SoundString

    ld a, 0
    ld hl, SoundString_PSG_A_Music2
    call SSP_Start_SoundString
    ld a, 1
    ld hl, SoundString_PSG_B_Music2
    call SSP_Start_SoundString
    ; (channel 2 is reserved for PSG sound effects)
    ld a, 3
    ld hl, SoundString_SCC_0_Music2  ; SCC bass
    call SSP_Start_SoundString
    ld a, 4
    ld hl, SoundString_SCC_1_Music2  ; SCC chords
    call SSP_Start_SoundString
    ld a, 5
    ld hl, SoundString_SCC_2_Music2  ; SCC melody
    call SSP_Start_SoundString

    ; print high score
    ld hl, (18 * 32) + 9
    ld de, STRING_HIGH_SCORE
    call VDP_BB_PrintString
    ld a, (HIGH_SCORE)
    ld b, a
    ld hl, VDP_BB_TNT_ADDR + (18 * 32) + 9 + 12
    and $f0
    jr z, .high_score_2nd_digit     ; skip leading zero
    srl a
    srl a
    srl a
    srl a
    add a, '0'
    ld (hl), a
    inc hl
.high_score_2nd_digit:
    ld a, b
    and $0f
    add a, '0'
    ld (hl), a

    ld hl, (11 * 32) + 10
    ld de, STRING_PRESS_SPACE
    call VDP_BB_PrintString

    ld hl, (22 * 32) + 5
    ld de, STRING_COPYRIGHT
    call VDP_BB_PrintString
    ld hl, (23 * 32) + 6
    ld de, STRING_FONT_COPYRIGHT
    call VDP_BB_PrintString
    ret

MainLoop_TITLE:
    ld a, (COUNTER_TITLE)
    inc a
    ld (COUNTER_TITLE), a

    ; Blink 'Press Space'
    ld hl, (11 * 32) + 10
    and 32
    jr z, .MainLoop_TITLE_PRESS_SPACE
    ld de, STRING_EMPTY
    jr .finish_BlinkPressSpace
.MainLoop_TITLE_PRESS_SPACE
    ld de, STRING_PRESS_SPACE
.finish_BlinkPressSpace
    call VDP_BB_PrintString

    ld a, 8
    call PPI_Get_SNSMAT             ; BIOS SNSMAT (Sense Matrix Row 8)
    and 1                           ; Isolate Bit 0 (Space)
    jr nz, .MainLoop_TITLE_no_space ; not pressed
    ; Seed RNG from frame counters before starting game
    ld a, (COUNTER_TITLE)
    ld h, a
    ld a, (COUNTER)
    ld l, a
    ld a, h
    or l
    jr nz, .MainLoop_TITLE_seed_ok
    ld h, $A5                       ; fallback: seed can't be zero
    ld l, $3C
.MainLoop_TITLE_seed_ok
    ld (RNG_SEED), hl
    call SetState_GETREADY
.MainLoop_TITLE_no_space
    jp .MainLoop_finish

;------------------------------------------------------------------------------
; STATE: Get Ready screen
;------------------------------------------------------------------------------
SetState_GETREADY:
    ld a, STATE_GETREADY
    ld (MAIN_STATE), a

    xor a
    ld (COUNTER_TITLE), a

    ld a, $ff                               ; Stop all sound strings
    call SSP_Stop_SoundString

    ld a, 2                         ; Channel 2
    ld hl, SoundString_GameStart
    call SSP_Start_SoundString
    ret

MainLoop_GETREADY:
    ld a, (COUNTER_TITLE)
    inc a
    ld (COUNTER_TITLE), a

    ld hl, (11 * 32) + 10
    and 8
    jr z, .MainLoop_GETREADY
    ld de, STRING_GET_READY
    jr .finish_BlinkGetReady
.MainLoop_GETREADY
    ld de, STRING_EMPTY
.finish_BlinkGetReady
    call VDP_BB_PrintString

    ld a, (COUNTER_TITLE)
    cp 128
    call z, SetState_GAMEPLAY
    jp .MainLoop_finish

;------------------------------------------------------------------------------
; STATE: Gameplay
;------------------------------------------------------------------------------
SetState_GAMEPLAY:
    ld a, STATE_GAMEPLAY
    ld (MAIN_STATE), a
    
    ; set border color to light blue
    ld a, 5
    out (VDP_PORT_ADDR), a
    ld a, VDP_REG_WRITE_BIT | 7
    out (VDP_PORT_ADDR), a

    xor a
    ld (COUNTER), a
    ld (SCORE), a
    ld (LIGHTNING_COLOR_RB), a      ; clear any active lightning flash
    ld (LIGHTNING_COLOR_G), a
    ld a, $A5
    ld (LIGHTNING_RNG), a           ; non-zero seed for lightning LFSR
    ld a, 4
    ld (SCROLL), a

    ld hl, $4000                    ; bird y = 64
    ld (BIRD_Y), hl
    ld h, 0
    ld (BIRD_SPEED), hl

    ld a, 1
    ld (LAST_SPACE), a              ; reset to not pressed

    ld a, 0                         
    call VDP_BB_TNT_Clear           ; clear screen
    call Init_BB_SAT_GAME           ; reset sprites for the game

    ; draw floor
    ld hl, VDP_BB_TNT_ADDR + (23 * 32)
    ld b, 32
    ld a, 9
.loop_DrawFloor
    ld (hl), a
    inc hl
    djnz .loop_DrawFloor

    ; Start the music
    ld a, 0
    ld hl, SoundString_PSG_A_Music
    call SSP_Start_SoundString
    ld a, 1
    ld hl, SoundString_PSG_B_Music
    call SSP_Start_SoundString
    ; (channel 2 is reserved for PSG sound effects)
    ld a, 3
    ld hl, SoundString_SCC_0_Music  ; SCC bass
    call SSP_Start_SoundString
    ld a, 4
    ld hl, SoundString_SCC_1_Music  ; SCC chords
    call SSP_Start_SoundString
    ld a, 5
    ld hl, SoundString_SCC_2_Music  ; SCC melody
    call SSP_Start_SoundString

    call Update_Sunset_Palette      ; prime palette color 5 to light blue (score=0) before first frame

    ret

;------------------------------------------------------------------------------
; The main VBLANK routine (keep VDP interaction in here as much as possible)
;------------------------------------------------------------------------------
VBLANK:
    di                                      ; to be enabled again at the end of the main loop just before HALT
    in a, (VDP_PORT_ADDR)                   ; ack the VDP interrupt

    if DEBUG_TIMING = 1                     ; DEBUG: set border color (R#7) to 6 (red -> VBLANK start)
        ld a, 6
        out (VDP_PORT_ADDR), a
        ld a, VDP_REG_WRITE_BIT | 7
        out (VDP_PORT_ADDR), a
    endif

    ; --- Set fine scroll (R#18 -> 'SET ADJUST' register) ---
    ld a, (COUNTER)
    and 7
    ld b, a                                 ; Save current scroll offset in B
    out (VDP_PORT_ADDR), a
    ld a, VDP_REG_WRITE_BIT | 18
    out (VDP_PORT_ADDR), a

    ; --- Copy backbuffers to VRAM ---
    call VDP_BB_SAT_CopyToVRAM              ; copy sprite attribute table to VRAM (do this first to make sure the sprites are correctly rendered in time)
    call VDP_BB_TNT_CopyToVRAM_Playfield    ; copy nametable (playfield only) to VRAM (do this afterwards because this is heavy)

    ; --- Update the floor tile pattern in VRAM ---
    ld hl, TILE_BUFFER
    ld de, VDP_PATTERNTABLE2 + 9 * 8
    ld bc, 8
    call VDP_CopyToVRAM

    ld a, (MAIN_STATE)              ; lightning only runs during gameplay
    cp STATE_GAMEPLAY
    call z, Lightning_Tick

    if DEBUG_TIMING = 1                     ; DEBUG: set border color (R#7) to 7 (cyan -> VBLANK end)
        ld a, 7
        out (VDP_PORT_ADDR), a
        ld a, VDP_REG_WRITE_BIT | 7
        out (VDP_PORT_ADDR), a
    endif

    jp MainLoop                             ; We can't 'reti' because we didn't use the interrupt's return address.


;------------------------------------------------------------------------------
; Utility routines
;------------------------------------------------------------------------------

; Sunset palette - 10 entries × 2 bytes for palette color 5 (sky/border)
; Indexed by BCD tens digit (0-9). Format: RB, 0G (MSX2 VDP9938)
SUNSET_PALETTE:
    db $27, $03     ; 0x: light blue  (same as PALETTE entry 5)
    db $27, $02     ; 1x
    db $27, $01     ; 2x
    db $27, $00     ; 3x
    db $26, $00     ; 4x
    db $25, $00     ; 5x
    db $23, $00     ; 6x
    db $11, $00     ; 7x
    db $01, $00     ; 8x
    db $00, $00     ; 9x: black

; Update palette color 5 (sky) to match the current score tens digit.
; DEPENDENCY: relies on Increase_Score capping SCORE at $99. Because the score
; never wraps, index 9 ($00,$00 = black) is naturally the permanent final state
; once the score reaches 9x — no separate lock flag needed.
; Preserves all registers.
Update_Sunset_Palette:
    push af
    push hl
    push de
    ld a, (SCORE)
    and $f0                         ; isolate BCD tens digit in high nibble
    srl a
    srl a
    srl a                           ; A = tens digit × 2 (byte offset into table)
    ld hl, SUNSET_PALETTE
    ld d, 0
    ld e, a
    add hl, de                      ; HL → entry for current score
    ; Set VDP palette pointer (R#16) to color index 5
    ld a, 5
    out (VDP_PORT_ADDR), a
    ld a, VDP_REG_WRITE_BIT | 16
    out (VDP_PORT_ADDR), a
    ; Write the two palette bytes for color 5
    ld a, (hl)
    out (VDP_PORT_PALETTE), a       ; RB byte
    inc hl
    ld a, (hl)
    out (VDP_PORT_PALETTE), a       ; 0G byte
    pop de
    pop hl
    pop af
    ret

; Trigger a multi-frame fade-out lightning flash at random intervals when the sky is
; black. On the trigger frame the flash peaks at gray R5G5B5 ($55,$05); each following
; frame it steps down one intensity level ($11/$01 per step) until it reaches black:
;   frame 0: $55,$05  frame 1: $44,$04  frame 2: $33,$03
;   frame 3: $22,$02  frame 4: $11,$01  frame 5: $00,$00
; LIGHTNING_COLOR_RB/G cache the in-progress color, so no VDP write is needed on
; frames where the sky is already black — saving port-out cycles each frame.
; Advancing LIGHTNING_RNG by 71 (coprime to 256) cycles all 256 values;
; 'and $1f' fires ~8 times per cycle = ~2 flashes/sec at 60fps.
; Preserves all registers.
Lightning_Tick:
    push af
    ; DEPENDENCY: relies on Increase_Score capping SCORE at $99. Once the score
    ; reaches 9x the sky is permanently black, so SCORE >= $90 is a sufficient
    ; and correct trigger — no separate flag needed.
    ld a, (SCORE)
    cp $90
    jr c, .lt_done                  ; score < 90: sky not black yet, nothing to do
    ; Advance LIGHTNING_RNG as 8-bit Galois LFSR (poly $B8, maximal length 255)
    ; Scrambles the sequence so flash gaps are genuinely irregular
    ld a, (LIGHTNING_RNG)
    srl a
    jr nc, .lt_no_xor
    xor $B8
.lt_no_xor
    ld (LIGHTNING_RNG), a
    and $1f                         ; ~8 hits per 255-step cycle, spaced irregularly
    jr nz, .lt_fade
    ; === NEW FLASH: set peak brightness (R5 G5 B5) ===
    ld a, $55
    ld (LIGHTNING_COLOR_RB), a      ; R5 B5
    ld a, $05
    ld (LIGHTNING_COLOR_G), a       ; G5
    jr .lt_write
.lt_fade
    ; === FADE: step current color one level toward black ===
    ld a, (LIGHTNING_COLOR_RB)
    or a
    jr z, .lt_done                  ; already black: no VDP write needed
    sub $11                         ; R-1, B-1 (gray stays symmetric: $55→$44→...→$00)
    ld (LIGHTNING_COLOR_RB), a
    ld a, (LIGHTNING_COLOR_G)
    dec a                           ; G-1
    ld (LIGHTNING_COLOR_G), a
.lt_write
    ; Write current color to VDP palette entry 5
    ld a, 5
    out (VDP_PORT_ADDR), a
    ld a, VDP_REG_WRITE_BIT | 16
    out (VDP_PORT_ADDR), a
    ld a, (LIGHTNING_COLOR_RB)
    out (VDP_PORT_PALETTE), a
    ld a, (LIGHTNING_COLOR_G)
    out (VDP_PORT_PALETTE), a
.lt_done
    pop af
    ret

; Simple 16-bit XOR-Shift
; Returns: A = 8-bit random number, HL = 16-bit random number
Get_Random:
    ld hl, (RNG_SEED)
    ld a, h
    rra
    ld a, l
    rra
    xor h
    ld h, a
    ld a, l
    xor h
    ld l, a
    ld (RNG_SEED), hl
    ret

;------------------------------------------------------------------------------
; Initialization routines
;------------------------------------------------------------------------------

Init_Tiles:
    ; init patterns
    ld hl, TILE_PATTERNS            ; bank 0
    ld de, VDP_PATTERNTABLE
    ld bc, NR_TILE_P * 8
    call VDP_CopyToVRAM
    ld hl, TILE_PATTERNS            ; bank 1
    ld de, VDP_PATTERNTABLE1
    ld bc, NR_TILE_P * 8
    call VDP_CopyToVRAM
    ld hl, TILE_PATTERNS            ; bank 2
    ld de, VDP_PATTERNTABLE2
    ld bc, NR_TILE_P * 8
    call VDP_CopyToVRAM

    ; init pattern colors
    ld hl, TILE_COLORS              ; bank 0
    ld de, VDP_COLORTABLE
    ld bc, NR_TILE_P * 8
    call VDP_CopyToVRAM
    ld hl, TILE_COLORS              ; bank 1
    ld de, VDP_COLORTABLE1
    ld bc, NR_TILE_P * 8
    call VDP_CopyToVRAM
    ld hl, TILE_COLORS              ; bank 2
    ld de, VDP_COLORTABLE2
    ld bc, NR_TILE_P * 8
    call VDP_CopyToVRAM

    ; init logo patterns
    ld hl, LOGO_TILES               ; bank 0
    ld de, VDP_PATTERNTABLE + 128 * 8
    ld bc, 25 * 8
    call VDP_CopyToVRAM

    ; init logo colors
    ld hl, LOGO_COLORS              ; bank 0
    ld de, VDP_COLORTABLE + 128 * 8
    ld bc, 25 * 8
    call VDP_CopyToVRAM

    ; init font patterns
    ld hl, FONT_PATTERNS            ; bank 0
    ld de, VDP_PATTERNTABLE + 32 * 8
    ld bc, NR_FONT_P * 8
    call VDP_CopyToVRAM
    ld hl, FONT_PATTERNS            ; bank 1
    ld de, VDP_PATTERNTABLE1 + 32 * 8
    ld bc, NR_FONT_P * 8
    call VDP_CopyToVRAM
    ld hl, FONT_PATTERNS            ; bank 2 (change to FONT_PATTERNS2 if we want different font patterns in bank 2)
    ld de, VDP_PATTERNTABLE2 + 32 * 8
    ld bc, NR_FONT_P * 8
    call VDP_CopyToVRAM

    ; init font colors
    ld hl, VDP_COLORTABLE + 32 * 8
    call VDP_SetWrite
    ld b, NR_FONT_P                 ; 96 font tiles (32 - 127)
    ld a, $50
.loop_Font_Bank0
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    djnz .loop_Font_Bank0

    ld hl, VDP_COLORTABLE1 + 32 * 8
    call VDP_SetWrite
    ld b, NR_FONT_P                 ; 96 font tiles (32 - 127)
    ld a, $f0
.loop_Font_Bank1
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    djnz .loop_Font_Bank1

    ld hl, VDP_COLORTABLE2 + 32 * 8
    call VDP_SetWrite
    ld b, NR_FONT_P                ; 96 font tiles (32 - 127)
    ld a, $e0
.loop_Font_Bank2
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    out (VDP_PORT_DATA), a
    nop
    djnz .loop_Font_Bank2

    ret

; --- Initialize sprite patterns in VRAM ---
Init_Sprite_Patterns:
    ld hl, SPRITE_PATTERNS
    ld de, VDP_SPRITE_PATTERNS
    ld bc, NR_SPRITE_P * 32
    call VDP_CopyToVRAM
    ret

; --- Initialize sprite colors in VRAM ---
Init_Sprite_Colors:
    ld hl, VDP_SPRITE_COL
    call VDP_SetWrite

    ld b, 12 * 16                   ; 12 left masking sprites
    ld a, $85                       ; EC + bg color
.loop_Init_Sprite_Colors_L:
    out (VDP_PORT_DATA), a
    djnz .loop_Init_Sprite_Colors_L

    ld b, 12 * 16                    ; 12 right masking sprites
    ld a, $05                        ; black (no EC)
.loop_Init_Sprite_Colors_R:
    out (VDP_PORT_DATA), a
    djnz .loop_Init_Sprite_Colors_R

    ; 4 sprites for the bird, 2 for the score digits, 1 for splat sprite
    ld hl, SPRITE_BIRD_COLORS
    ld de, VDP_SPRITE_COL + 24 * 16
    ld bc, NR_SPRITE_C * 16
    call VDP_CopyToVRAM                    

    ret

Init_BB_SAT_GAME:
    ld hl, SPRITE_SAT
    ld de, VDP_BB_SAT_ADDR
    ld bc, 32 * 4
    ldir
    ret


PIPE_TILES:
    db 1, 10, 11, 2
PIPE_TILES_TOP_END:
    db 3, 12, 13, 4
PIPE_TILES_BOTTOM_END:
    db 5, 14, 15, 6

STRING_EMPTY:
    db "                       ", 0
STRING_FLAPPY_BIRD:
    db "-- BIRDY FLAP --", 0
STRING_PRESS_SPACE:
    db "Press Space!", 0
STRING_GET_READY:
    db " Get Ready!", 0
STRING_GAME_OVER:
    db "GAME OVER", 0
STRING_COPYRIGHT:
    db 127, "2026 GagaPlay  (v1.1)", 0
STRING_FONT_COPYRIGHT:
    db "Fonts by damieng.com", 0
STRING_HIGH_SCORE:
    db "HIGH SCORE:", 0

STRING_LOGO_TOP:
    db 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 0
STRING_LOGO_MIDDLE:
    db 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 0
STRING_LOGO_BOTTOM:
    db 148, 149, 149, 149, 150, 149, 149, 149, 151, 152, 0

; --- PALETTE DATA ---
PALETTE:                                        ; RB0G
    db $00, $00                                 ; 0  transparent
    db $00, $00                                 ; 1  black
    db $11, $06                                 ; 2  green
    db $33, $07                                 ; 3  light-green
    db $17, $01                                 ; 4  blue
    db $27, $03                                 ; 5  light-blue
    db $50, $00                                 ; 6  dark-red
    db $27, $06                                 ; 7  cyan
    db $71, $01                                 ; 8  red
    db $73, $03                                 ; 9  light-red
    db $60, $06                                 ; 10 yellow
    db $61, $03                                 ; 11 orange
    db $11, $04                                 ; 12 dark-green
    db $20, $01                                 ; 13 dark-brown
    db $33, $03                                 ; 14 gray
    db $77, $07                                 ; 15 white

SPRITE_SAT:
    db $0f, $10, 0, 0                           ; masking left y=15, x=16
    db $1f, $10, 0, 0                           ; masking left y=31, x=16
    db $2f, $10, 0, 0                           ; masking left y=47, x=16
    db $3f, $10, 0, 0                           ; masking left y=63, x=16
    db $4f, $10, 0, 0                           ; masking left y=79, x=16
    db $5f, $10, 0, 0                           ; masking left y=95, x=16
    db $6f, $10, 0, 0                           ; masking left y=111, x=16
    db $7f, $10, 0, 0                           ; masking left y=127, x=16

    db $8f, $10, 0, 0                           ; masking left y=143, x=16
    db $9f, $10, 0, 0                           ; masking left y=159, x=16
    db $af, $10, 0, 0                           ; masking left y=175, x=16
    db $bf, $10, 0, 0                           ; masking left y=191, x=16 (currently not used)
    db $0f, $f8, 4, 0                           ; masking right y=15, x=248
    db $1f, $f8, 4, 0                           ; masking right y=31, x=248
    db $2f, $f8, 4, 0                           ; masking right y=47, x=248
    db $3f, $f8, 4, 0                           ; masking right y=63, x=248

    db $4f, $f8, 4, 0                           ; masking right y=79, x=248
    db $5f, $f8, 4, 0                           ; masking right y=95, x=248
    db $6f, $f8, 4, 0                           ; masking right y=111, x=248
    db $7f, $f8, 4, 0                           ; masking right y=127, x=248
    db $8f, $f8, 4, 0                           ; masking right y=143, x=248
    db $9f, $f8, 4, 0                           ; masking right y=159, x=248
    db $af, $f8, 4, 0                           ; masking right y=175, x=248
    db $bf, $f8, 4, 0                           ; masking right y=191, x=248 (currently not used)

    ; 8 sprites left for gameplay:
    db $40, $40, 8, 0                           ; bird outline
    db $40, $40, 12, 0                          ; bird white
    db $40, $40, 16, 0                          ; bird yellow/orange
    db $40, $40, 20, 0                          ; bird red
    db $ff, $71, SPRITE_0, 0                    ; score left
    db $ff, $7f, SPRITE_0, 0                    ; score right
    db $00, $00, 31 * 4, 0                      ; splat
    db $00, $00, 31 * 4, 0                      ; (unused)
    
FLOOR_TILE:										; The floor tile is animated
    db $ff, $ff, $ff, $1f, $3e, $7c, $f8, $f1   ; 9 floor
 

    ds $8000 - $, 0  ; "Define Space" from current address ($) up to $8000
    INCLUDE "graphics.asm" 
    ds $C000 - $, 0  ; "Define Space" from current address ($) up to $C000 (32K ROM)