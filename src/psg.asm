; ==============================================================================
; PSG (Programmable Sound Generator) Hardware Layer
; ==============================================================================
; This module provides low-level access to the AY-3-8910 PSG chip.
; For music/sound effects playback, use the Sound String Player (ssp.asm).
;
; Hardware: AY-3-8910 PSG
; Clock: 1.7897725 MHz (MSX standard)
; Channels: 3 square wave tone generators + 1 noise generator
; ==============================================================================

; --- PSG I/O Ports ---
PSG_REG_PORT    equ $A0         ; PSG register select port
PSG_DATA_PORT   equ $A1         ; PSG data port

; --- PSG Registers ---
PSG_CH_A_FINE   equ 0           ; Channel A fine tune
PSG_CH_A_COARSE equ 1           ; Channel A coarse tune
PSG_CH_B_FINE   equ 2           ; Channel B fine tune
PSG_CH_B_COARSE equ 3           ; Channel B coarse tune
PSG_CH_C_FINE   equ 4           ; Channel C fine tune
PSG_CH_C_COARSE equ 5           ; Channel C coarse tune
PSG_NOISE_FREQ  equ 6           ; Noise frequency
PSG_MIXER       equ 7           ; Mixer control
PSG_CH_A_VOL    equ 8           ; Channel A volume
PSG_CH_B_VOL    equ 9           ; Channel B volume
PSG_CH_C_VOL    equ 10          ; Channel C volume
PSG_ENV_FINE    equ 11          ; Envelope fine tune
PSG_ENV_COARSE  equ 12          ; Envelope coarse tune
PSG_ENV_SHAPE   equ 13          ; Envelope shape

; --- Special ---
NOTE_REST       equ 0           ; Silence (set volume to 0 instead)

;------------------------------------------------------------------------------
; PSG_Write - Write to PSG register
;------------------------------------------------------------------------------
; Input: A = register number (0-13)
;        E = data value
; Preserves: BC, HL
;------------------------------------------------------------------------------
PSG_Write:
    out (PSG_REG_PORT), a       ; Select register
    ld a, e
    out (PSG_DATA_PORT), a      ; Write data
    ret

;------------------------------------------------------------------------------
; PSG_Init - Initialize PSG hardware
;------------------------------------------------------------------------------
; Sets mixer to safe I/O configuration and silences all channels.
; WARNING: MSX I/O safety - Register 7 (MIXER) must always use bit pattern
;          %10xxxxxx (bit 7=1, bit 6=0) to avoid I/O port conflicts.
; Preserves: BC, HL
;------------------------------------------------------------------------------
PSG_Init:
    ; Set I/O ports safely and disable all sound initially
    ld a, 7                     ; Register 7 (MIXER)
    ld e, %10111111             ; Bit 7=1, Bit 6=0 (safe), all sound disabled
    call PSG_Write

    ; Set all volumes to 0
    ld a, PSG_CH_A_VOL
    ld e, 0
    call PSG_Write
    ld a, PSG_CH_B_VOL
    ld e, 0
    call PSG_Write
    ld a, PSG_CH_C_VOL
    ld e, 0
    call PSG_Write
    ret

;------------------------------------------------------------------------------
; PSG_Stop - Silence all PSG channels
;------------------------------------------------------------------------------
; Sets all channel volumes to 0. Does not affect other register settings.
; Preserves: BC, HL
;------------------------------------------------------------------------------
PSG_Stop:
    ld a, PSG_CH_A_VOL
    ld e, 0
    call PSG_Write
    ld a, PSG_CH_B_VOL
    ld e, 0
    call PSG_Write
    ld a, PSG_CH_C_VOL
    ld e, 0
    call PSG_Write
    ret

