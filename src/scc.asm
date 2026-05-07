; ==============================================================================
; scc.asm - Konami SCC Sound Hardware Layer
; ==============================================================================
; Provides low-level interface to the Konami SCC (Sound Creative Chip) found
; in certain MSX cartridges. The SCC provides 5 channels of wavetable synthesis
; with 4 independent waveform slots (channels 4-5 share a waveform).
;
; See spec_scc.txt for complete hardware documentation.
;
; IMPORTANT - Simplified Slot Management:
; This assumes the typical memory layout:
;   Page 0 ($0000-$3FFF): BIOS (slot 0)
;   Page 1 ($4000-$7FFF): Your game cartridge (slot 1)
;   Page 2 ($8000-$BFFF): SCC cartridge (slot to be detected)
;   Page 3 ($C000-$FFFF): RAM (slot 3)
;
; SCC_Detect scans slots 0-3 for Page 2, finds which slot has the SCC.
; SCC_Init then PERMANENTLY switches Page 2 to that slot.
; After initialization, all other functions access SCC directly (no switching).
;
; Public Functions:
;   SCC_Detect          - Scan Page 2 slots and detect SCC
;   SCC_Init            - Switch Page 2 to SCC slot permanently and initialize
;   SCC_Set_Waveform    - Load 32-byte waveform into channel 1-4
;   SCC_Set_Frequency   - Set frequency for channel 1-5
;   SCC_Set_Volume      - Set volume for channel 1-5
;   SCC_Enable_Channels - Enable/disable channels via bitmask
; ==============================================================================

; MSX System Ports
; SLOT_SELECT     equ $A8         ; Primary slot select register (I/O port)

; SCC Register addresses (standard K051649)
SCC_WAVE_1      equ $9800       ; Waveform channel 1 (32 bytes)
SCC_WAVE_2      equ $9820       ; Waveform channel 2 (32 bytes)
SCC_WAVE_3      equ $9840       ; Waveform channel 3 (32 bytes)
SCC_WAVE_45     equ $9860       ; Waveform channels 4 AND 5 (32 bytes, SHARED!)
SCC_FREQ_1      equ $9880       ; Frequency channel 1 (2 bytes, 12-bit)
SCC_FREQ_2      equ $9882       ; Frequency channel 2
SCC_FREQ_3      equ $9884       ; Frequency channel 3
SCC_FREQ_4      equ $9886       ; Frequency channel 4
SCC_FREQ_5      equ $9888       ; Frequency channel 5
SCC_VOL_1       equ $988A       ; Volume channel 1 (4-bit)
SCC_VOL_2       equ $988B       ; Volume channel 2
SCC_VOL_3       equ $988C       ; Volume channel 3
SCC_VOL_4       equ $988D       ; Volume channel 4
SCC_VOL_5       equ $988E       ; Volume channel 5
SCC_ENABLE      equ $988F       ; Channel enable (bits 0-4)
SCC_BANK_CTRL   equ $9000       ; Bank control register

; --- RAM Base Address ---
SCC_RAM_BASE                equ $E200       ; Base for SCC module variables

; --- SCC Module Variables ---
SCC_Found_Slot              equ SCC_RAM_BASE + 0     ; 1 byte: 0 = not found, 1-4 = slot+1
SCC_AutoMorph_Active        equ SCC_RAM_BASE + 1     ; 4 bytes: active flags (1 per slot)
SCC_AutoMorph_Target_Low    equ SCC_RAM_BASE + 5     ; 4 bytes: target waveform ptr low
SCC_AutoMorph_Target_High   equ SCC_RAM_BASE + 9     ; 4 bytes: target waveform ptr high
SCC_AutoMorph_Speed         equ SCC_RAM_BASE + 13    ; 4 bytes: speed (0=stop, 1=step 1/frame, N=step N/frame)
; Auto-volume variables (17 + 25 = 42 bytes total)
SCC_AutoVol_Active          equ SCC_RAM_BASE + 17    ; 5 bytes: active flags (1 per channel)
SCC_AutoVol_Target          equ SCC_RAM_BASE + 22    ; 5 bytes: target volume (0-15)
SCC_AutoVol_Speed           equ SCC_RAM_BASE + 27    ; 5 bytes: speed (0=every frame)
SCC_AutoVol_Counter         equ SCC_RAM_BASE + 32    ; 5 bytes: frame counter per channel
SCC_AutoVol_Current         equ SCC_RAM_BASE + 37    ; 5 bytes: current volume (RAM mirror, SCC regs are write-only)
; LFO frequency vibrato variables (42 + 30 = 72 bytes total)
SCC_LfoFreq_Depth           equ SCC_RAM_BASE + 42    ; 5 bytes: depth (0=disabled)
SCC_LfoFreq_Speed           equ SCC_RAM_BASE + 47    ; 5 bytes: step amount per frame
SCC_LfoFreq_State           equ SCC_RAM_BASE + 52    ; 5 bytes: SIGNED offset (-depth to +depth)
SCC_LfoFreq_Update          equ SCC_RAM_BASE + 57    ; 5 bytes: SIGNED direction (±step)
SCC_LastSetFreq_Lo          equ SCC_RAM_BASE + 62    ; 5 bytes: last set frequency low
SCC_LastSetFreq_Hi          equ SCC_RAM_BASE + 67    ; 5 bytes: last set frequency high
; Auto-freq (frequency glide) variables (72 + 20 = 92 bytes total)
; NOTE: MSX period is inverted: lower value = higher pitch.
SCC_AutoFreq_Active         equ SCC_RAM_BASE + 72    ; 5 bytes: 0=inactive, 1=active, 2=first-frame-skip
SCC_AutoFreq_Target_Lo      equ SCC_RAM_BASE + 77    ; 5 bytes: target period low byte
SCC_AutoFreq_Target_Hi      equ SCC_RAM_BASE + 82    ; 5 bytes: target period high byte
SCC_AutoFreq_Speed          equ SCC_RAM_BASE + 87    ; 5 bytes: step size per frame (1-255)
; Total: 92 bytes used ($E200-$E25B)

; ==============================================================================
; SCC_Init
; ==============================================================================
; Initialize SCC hardware: enable SCC mode in the Konami SCC mapper and
; silence all channels.
; The SCC is part of this cartridge — no slot detection required.
;
; Input:  None
; Output: None
; Preserves: BC, DE, HL
; ==============================================================================
SCC_Init:
    push af
    push bc
    push hl

    ; Mark SCC as available (used by SCC_Update guard)
    ld a, 1
    ld (SCC_Found_Slot), a

    ; Enable SCC mode in Konami SCC mapper
    ld a, $3F
    ld (SCC_BANK_CTRL), a

    ; Disable all channels
    xor a
    ld (SCC_ENABLE), a

    ; Set all volumes to 0
    ld hl, SCC_VOL_1
    ld b, 5
.vol_loop_SCC_Init:
    ld (hl), a
    inc hl
    djnz .vol_loop_SCC_Init

    ; Initialize auto-morph state to all zeros
    xor a
    ld hl, SCC_AutoMorph_Active
    ld b, 16                    ; 4 active + 4 target_low + 4 target_high + 4 speed = 16 bytes
.clear_auto_morph_SCC_Init:
    ld (hl), a
    inc hl
    djnz .clear_auto_morph_SCC_Init

    ; Initialize auto-volume state to all zeros
    xor a
    ld hl, SCC_AutoVol_Active
    ld b, 25                    ; 5 active + 5 target + 5 speed + 5 counter + 5 current = 25 bytes
.clear_auto_vol_SCC_Init:
    ld (hl), a
    inc hl
    djnz .clear_auto_vol_SCC_Init

    ; Initialize LFO frequency state to all zeros
    xor a
    ld hl, SCC_LfoFreq_Depth
    ld b, 30                    ; 5 depth + 5 speed + 5 state + 5 update + 5 last_lo + 5 last_hi = 30 bytes
.clear_lfo_freq_SCC_Init:
    ld (hl), a
    inc hl
    djnz .clear_lfo_freq_SCC_Init

    ; Initialize auto-freq state to all zeros
    xor a
    ld hl, SCC_AutoFreq_Active
    ld b, 20                    ; 5 active + 5 target_lo + 5 target_hi + 5 speed = 20 bytes
.clear_auto_freq_SCC_Init:
    ld (hl), a
    inc hl
    djnz .clear_auto_freq_SCC_Init

    ; Set all volumes to 0
    xor a
    ld (SCC_VOL_1), a
    ld (SCC_VOL_2), a
    ld (SCC_VOL_3), a
    ld (SCC_VOL_4), a
    ld (SCC_VOL_5), a

    ; Enable all channels
    ld a, %00011111
    call SCC_Enable_Channels
    
    pop hl
    pop bc
    pop af
    ret

; ==============================================================================
; SCC_Set_Waveform
; ==============================================================================
; Load 32-byte waveform data into one of the 4 waveform slots.
; Note: Waveform 3 is shared by both channels 3 AND 4!
;
; Input:  A  = Waveform slot (0-3)
;         HL = Pointer to 32-byte waveform data
; Output: None
; Preserves: BC, DE, HL
; ==============================================================================
SCC_Set_Waveform:
    push af
    push bc
    push de
    push hl
    
    ; Stop auto-morph for this slot
    call SCC_Stop_Auto_Morph
    
    ; Restore A for slot selection
    pop hl
    pop de
    pop bc
    pop af
    push af
    push bc
    push de
    push hl
    
    ; Calculate destination address based on waveform slot
    cp 0
    jr z, .wave1_SCC_Set_Waveform
    cp 1
    jr z, .wave2_SCC_Set_Waveform
    cp 2
    jr z, .wave3_SCC_Set_Waveform
    cp 3
    jr z, .wave4_SCC_Set_Waveform
    jr .done_SCC_Set_Waveform                ; Invalid slot, ignore
    
.wave1_SCC_Set_Waveform:
    ld de, SCC_WAVE_1
    jr .copy_SCC_Set_Waveform
.wave2_SCC_Set_Waveform:
    ld de, SCC_WAVE_2
    jr .copy_SCC_Set_Waveform
.wave3_SCC_Set_Waveform:
    ld de, SCC_WAVE_3
    jr .copy_SCC_Set_Waveform
.wave4_SCC_Set_Waveform:
    ld de, SCC_WAVE_45
    
.copy_SCC_Set_Waveform:
    ; ld bc, 32               ; Copy 32 bytes
    ; ldir
    ; Using unrolled LDIR for slightly larger code size and faster execution (no need to reload BC or check for zero flag)
    rept 32
    ldi
    endm
    
.done_SCC_Set_Waveform:
    pop hl
    pop de
    pop bc
    pop af
    ret

; ==============================================================================
; SCC_Morph_Waveform
; ==============================================================================
; Morph the current waveform in a slot toward the provided 32-byte waveform.
; Each byte moves one step closer to the target (increment or decrement by 1).
; Call repeatedly to gradually transition from one waveform to another.
; Note: Waveform 3 is shared by both channels 3 AND 4!
; Note: Waveforms are SIGNED bytes (-128 to +127), comparison handles this.
;
; Input:  A  = Waveform slot (0-3)
;         HL = Pointer to 32-byte target waveform data
; Output: None
; Preserves: BC, DE, HL
; ==============================================================================
SCC_Morph_Waveform:
    push af
    push bc
    push de
    push hl
    
    ; Calculate destination address based on waveform slot
    cp 0
    jr z, .wave1_SCC_Morph_Waveform
    cp 1
    jr z, .wave2_SCC_Morph_Waveform
    cp 2
    jr z, .wave3_SCC_Morph_Waveform
    cp 3
    jr z, .wave4_SCC_Morph_Waveform
    jr .done_SCC_Morph_Waveform                ; Invalid slot, ignore
    
.wave1_SCC_Morph_Waveform:
    ld de, SCC_WAVE_1
    jr .morph_SCC_Morph_Waveform
.wave2_SCC_Morph_Waveform:
    ld de, SCC_WAVE_2
    jr .morph_SCC_Morph_Waveform
.wave3_SCC_Morph_Waveform:
    ld de, SCC_WAVE_3
    jr .morph_SCC_Morph_Waveform
.wave4_SCC_Morph_Waveform:
    ld de, SCC_WAVE_45
    
.morph_SCC_Morph_Waveform:
    ld b, 32                ; 32 bytes to morph
.loop_SCC_Morph_Waveform:
    ld a, (de)              ; Get current waveform byte
    xor $80                 ; Convert to unsigned for comparison
    ld c, a                 ; C = current ^ $80
    ld a, (hl)              ; Get target waveform byte
    xor $80                 ; Convert to unsigned for comparison
    
    cp c                    ; Compare converted values (signed comparison)
    jr z, .next_SCC_Morph_Waveform     ; Already equal, skip
    jr c, .decrement_SCC_Morph_Waveform ; Target < current (signed)
    
.increment_SCC_Morph_Waveform:
    ld a, (de)              ; Get original current value
    inc a                   ; Increment toward target
    jr .write_SCC_Morph_Waveform
    
.decrement_SCC_Morph_Waveform:
    ld a, (de)              ; Get original current value
    dec a                   ; Decrement toward target
    
.write_SCC_Morph_Waveform:
    ld (de), a              ; Write morphed value
    
.next_SCC_Morph_Waveform:
    inc hl                  ; Next source byte
    inc de                  ; Next destination byte
    djnz .loop_SCC_Morph_Waveform
    
.done_SCC_Morph_Waveform:
    pop hl
    pop de
    pop bc
    pop af
    ret

; ==============================================================================
; SCC_Morph_Waveform_Fast
; ==============================================================================
; Like SCC_Morph_Waveform but moves each byte up to B steps per call.
; Used by SCC_Update when speed > 1 to avoid calling SCC_Morph_Waveform N times.
; Bytes within B distance of target are clamped directly — no overshoot.
; Note: Waveform 3 is shared by both channels 3 AND 4!
; Note: Waveforms are SIGNED bytes (-128 to +127), comparison handles this.
;
; Input:  A  = Waveform slot (0-3)
;         HL = Pointer to 32-byte target waveform data
;         B  = Step size (2-255)
; Output: None
; Preserves: BC, DE, HL
; ==============================================================================
SCC_Morph_Waveform_Fast:
    push af
    push bc
    push de
    push hl
    push ix

    ld ixh, 0
    ld ixl, b               ; IXL = step size (constant across all 32 iterations)

    ; Dispatch to correct SCC wave bank
    cp 0
    jr z, .wave1_SCC_Morph_Waveform_Fast
    cp 1
    jr z, .wave2_SCC_Morph_Waveform_Fast
    cp 2
    jr z, .wave3_SCC_Morph_Waveform_Fast
    cp 3
    jr z, .wave4_SCC_Morph_Waveform_Fast
    jr .done_SCC_Morph_Waveform_Fast

.wave1_SCC_Morph_Waveform_Fast:
    ld de, SCC_WAVE_1
    jr .morph_SCC_Morph_Waveform_Fast
.wave2_SCC_Morph_Waveform_Fast:
    ld de, SCC_WAVE_2
    jr .morph_SCC_Morph_Waveform_Fast
.wave3_SCC_Morph_Waveform_Fast:
    ld de, SCC_WAVE_3
    jr .morph_SCC_Morph_Waveform_Fast
.wave4_SCC_Morph_Waveform_Fast:
    ld de, SCC_WAVE_45

.morph_SCC_Morph_Waveform_Fast:
    ld b, 32
.loop_SCC_Morph_Waveform_Fast:
    ld a, (de)              ; A = current byte (only A can index via DE)
    ld c, a                 ; C = original current (for write step)
    xor $80                 ; A = current unsigned
    push de                 ; save DE pointer — D will be temporarily clobbered
    ld d, a                 ; D = current_u
    ld a, (hl)              ; A = target byte
    xor $80                 ; A = target_u
    sub d                   ; A = target_u - current_u
                            ;   zero    → equal, skip
                            ;   no carry → target_u > current_u → increment
                            ;   carry   → target_u < current_u → decrement
                            ; NOTE: use carry, NOT sign flag. The gap can exceed
                            ; 127 unsigned units, overflowing signed 8-bit and
                            ; giving the wrong sign — carry is always correct.
    pop de                  ; restore DE pointer (does not affect flags)
    jr z, .next_SCC_Morph_Waveform_Fast
    jr c, .decrement_SCC_Morph_Waveform_Fast

.increment_SCC_Morph_Waveform_Fast:
    ; A = positive gap. Clamp if gap < step size.
    cp ixl
    jr c, .clamp_SCC_Morph_Waveform_Fast    ; gap < step → clamp to target
    ld a, c                 ; A = original current
    add a, ixl              ; step toward target
    jr .write_SCC_Morph_Waveform_Fast

.decrement_SCC_Morph_Waveform_Fast:
    neg                     ; A = positive gap magnitude
    cp ixl
    jr c, .clamp_SCC_Morph_Waveform_Fast    ; gap < step → clamp to target
    ld a, c                 ; A = original current
    sub ixl                 ; step toward target
    jr .write_SCC_Morph_Waveform_Fast

.clamp_SCC_Morph_Waveform_Fast:
    ld a, (hl)              ; A = target (original signed value)

.write_SCC_Morph_Waveform_Fast:
    ld (de), a

.next_SCC_Morph_Waveform_Fast:
    inc hl
    inc de
    djnz .loop_SCC_Morph_Waveform_Fast

.done_SCC_Morph_Waveform_Fast:
    pop ix
    pop hl
    pop de
    pop bc
    pop af
    ret
; ==============================================================================
; Set frequency for one channel (0-4).
; Frequency is a 12-bit period value (lower = higher pitch).
; You can reuse PSG note constants from psg.asm (same formula).
; Page 2 must already be switched to SCC slot (done by SCC_Init).
;
; Input:  A  = Channel (0-4)
;         HL = 12-bit frequency period value
; Output: None
; Preserves: BC, DE, HL
; ==============================================================================
SCC_Set_Frequency:
    push af
    push bc
    push de
    push hl
    
    ; Calculate register address: SCC_FREQ_1 + (channel)*2
    cp 5
    jr nc, .done_SCC_Set_Frequency            ; Invalid channel
    
    ; Save channel number
    ld c, a                 ; C = channel
    
    ; Save last_set_frequency to RAM (for LFO)
    ld b, 0
    push hl                 ; Save frequency value
    ld hl, SCC_LastSetFreq_Lo
    add hl, bc
    pop de                  ; DE = frequency value
    push de
    ld a, e
    ld (hl), a              ; Save low byte
    ld hl, SCC_LastSetFreq_Hi
    add hl, bc
    ld a, d
    ld (hl), a              ; Save high byte
    pop hl                  ; Restore frequency value

    ; An explicit note cancels any active frequency glide on this channel
    push hl
    ld hl, SCC_AutoFreq_Active
    add hl, bc              ; BC = (0, channel) still valid here
    xor a
    ld (hl), a
    pop hl

    ; Calculate hardware register address
    ld a, c                 ; A = channel
    add a, a                ; Multiply by 2 (2 bytes per channel)
    ld e, a
    ld d, 0
    ld bc, SCC_FREQ_1
    ex de, hl
    add hl, bc
    ex de, hl               ; DE = register address, HL = frequency value
    
    ; Write low byte
    ld a, l
    ld (de), a
    inc de
    
    ; Write high byte (mask to 4 bits)
    ld a, h
    and $0F
    ld (de), a
    
.done_SCC_Set_Frequency:
    pop hl
    pop de
    pop bc
    pop af
    ret

; ==============================================================================
; SCC_Set_LFO_Freq
; ==============================================================================
; Configure LFO (vibrato) for a channel.
; If depth=0: disable LFO and restore last_set_frequency to hardware.
; If depth>0: enable LFO with given depth and speed.
;
; Input:  A = Channel (0-4)
;         D = Depth (0-127, 0=disable)
;         E = Step amount (how much to change per frame, 1-127)
; Output: None
; Preserves: All registers
; ==============================================================================
SCC_Set_LFO_Freq:
    push af
    push bc
    push de
    push hl
    push ix
    
    ; Validate channel
    cp 5
    jr nc, .done_SCC_Set_LFO_Freq
    
    ; Use IX to hold channel throughout (prevents corruption)
    ld ixh, 0
    ld ixl, a               ; IX = channel
    
    ; Check if disabling (depth == 0)
    ld a, d
    or a
    jr nz, .enable_lfo_SCC_Set_LFO_Freq
    
    ; Disable LFO: restore last_set_frequency to hardware
    push ix
    pop bc                  ; BC = channel
    ld hl, SCC_LfoFreq_Depth
    add hl, bc
    ld (hl), 0              ; Clear depth (disable)
    
    ; Get last_set_frequency
    ld hl, SCC_LastSetFreq_Lo
    add hl, bc
    ld e, (hl)              ; E = low byte
    ld hl, SCC_LastSetFreq_Hi
    add hl, bc
    ld d, (hl)              ; D = high byte
    ex de, hl               ; HL = frequency
    
    ; Write to hardware (direct, not via SCC_Set_Frequency)
    push ix
    pop bc                  ; BC = channel
    ld a, c
    add a, a                ; A = channel * 2
    ld e, a
    ld d, 0
    push hl
    ld hl, SCC_FREQ_1
    add hl, de
    ex de, hl               ; DE = hardware register
    pop hl                  ; HL = frequency
    ld a, l
    ld (de), a
    inc de
    ld a, h
    and $0F
    ld (de), a
    
    jr .done_SCC_Set_LFO_Freq
    
.enable_lfo_SCC_Set_LFO_Freq:
    ; Enable LFO with depth and step amount
    push ix
    pop bc                  ; BC = channel
    
    ; Store depth
    ld hl, SCC_LfoFreq_Depth
    add hl, bc
    ld a, d                 ; A = depth
    ld (hl), a
    
    ; Store step amount (speed)
    ld hl, SCC_LfoFreq_Speed
    add hl, bc
    ld a, e                 ; A = step amount
    ld (hl), a
    
    ; Reset state to 0 (center)
    ld hl, SCC_LfoFreq_State
    add hl, bc
    ld (hl), 0
    
    ; Set update to +step (rising)
    ld hl, SCC_LfoFreq_Update
    add hl, bc
    ld a, e                 ; A = step amount
    ld (hl), a
    
.done_SCC_Set_LFO_Freq:
    pop ix
    pop hl
    pop de
    pop bc
    pop af
    ret

; ==============================================================================
; SCC_Set_Volume
; ==============================================================================
; Set volume for one channel (0-4).
; Volume is 4-bit (0-15), where 15 is maximum.
; Page 2 must already be switched to SCC slot (done by SCC_Init).
;
; Input:  A = Channel (0-4)
;         B = Volume (0-15)
; Output: None
; Preserves: BC, DE, HL
; ==============================================================================
SCC_Set_Volume:
    push af
    push bc
    push de
    push hl
    
    ; Validate channel
    cp 5
    jr nc, .done_SCC_Set_Volume     ; Invalid channel
    
    ; Stop auto-volume for this channel (save A first)
    push af                         ; Save channel number
    ld e, a
    ld d, 0
    ld hl, SCC_AutoVol_Active
    add hl, de
    xor a
    ld (hl), a                      ; Clear active flag
    pop af                          ; Restore channel number
    
    ; Calculate register address: SCC_VOL_1 + (channel)
    ld e, a
    ld d, 0
    ld hl, SCC_VOL_1
    add hl, de
    
    ; Write volume to hardware (mask to 4 bits)
    ld a, b
    and $0F
    ld (hl), a
    
    ; Mirror to RAM (SCC volume registers are write-only, can't read back)
    ld hl, SCC_AutoVol_Current
    add hl, de                      ; DE still holds (0, channel) from above
    ld (hl), a
    
.done_SCC_Set_Volume:
    pop hl
    pop de
    pop bc
    pop af
    ret

; ==============================================================================
; SCC_Enable_Channels
; ==============================================================================
; Enable or disable channels via bitmask.
; Bit 0 = channel 1, bit 1 = channel 2, etc.
; Set bit to 1 to enable, 0 to disable.
; Page 2 must already be switched to SCC slot (done by SCC_Init).
;
; Input:  A = Channel enable bitmask (bits 0-4)
; Output: None
; Preserves: BC, DE, HL
; ==============================================================================
SCC_Enable_Channels:
    push af
    and %00011111           ; Mask to 5 bits
    ld (SCC_ENABLE), a
    pop af
    ret

; ==============================================================================
; SCC_Stop
; ==============================================================================
; Stop all SCC channels by setting all volumes to 0.
; Preserves all registers.
;
; Input:  None
; Output: None
; Preserves: All registers
; ==============================================================================
SCC_Stop:
    push af
    push bc
    push hl
    
    ; Stop all channels
    ld a, 0
    ld b, 0
    call SCC_Set_Volume
    inc a
    call SCC_Set_Volume
    inc a
    call SCC_Set_Volume
    inc a
    call SCC_Set_Volume
    inc a
    call SCC_Set_Volume
    
    ; Clear all auto-morph state
    xor a
    ld hl, SCC_AutoMorph_Active
    ld (hl), a
    inc hl
    ld (hl), a
    inc hl
    ld (hl), a
    inc hl
    ld (hl), a

    ; Clear all auto-freq state
    xor a
    ld hl, SCC_AutoFreq_Active
    ld (hl), a
    inc hl
    ld (hl), a
    inc hl
    ld (hl), a
    inc hl
    ld (hl), a
    inc hl
    ld (hl), a

    pop hl
    pop bc
    pop af
    ret

; ==============================================================================
; SCC_Update
; ==============================================================================
; Update SCC state: morph active waveform slots and process auto-volume / LFO.
; Speed 1: calls SCC_Morph_Waveform (inc/dec by 1, lowest overhead).
; Speed N>1: calls SCC_Morph_Waveform_Fast once with step size N (single pass).
; Call this once per frame from SSP_Update.
; Input:  None
; Output: None
; Preserves: All registers
; ==============================================================================
SCC_Update:
    push af
    push bc
    push de
    push hl
    
    ; Check if SCC is available
    ld a, (SCC_Found_Slot)
    or a
    jr z, .done_SCC_Update          ; Exit if SCC not found
    
    ld b, 4                         ; 4 waveform slots
    ld c, 0                         ; Start with slot 0
    
.slot_loop_SCC_Update:
    push bc                         ; save outer B=remaining, C=slot
    
    ; Check if this slot is active
    ld a, c
    ld e, a
    ld d, 0
    ld hl, SCC_AutoMorph_Active
    add hl, de
    ld a, (hl)
    or a
    jr z, .next_slot_SCC_Update     ; Skip if not active
    
    ; First-frame skip: Active=2 means just set up this frame, don't morph yet.
    ; Set to 1 so normal morphing starts next frame.
    cp 2
    jr nz, .do_morph_SCC_Update
    ld (hl), 1
    jr .next_slot_SCC_Update
    
.do_morph_SCC_Update:
    ; Get speed for this slot (speed = number of morph calls this frame)
    ld a, c
    ld e, a
    ld d, 0
    ld hl, SCC_AutoMorph_Speed
    add hl, de
    ld b, (hl)                      ; B = speed (repeat count)
    
    ; Get target waveform pointer
    ld a, c
    ld e, a
    ld d, 0
    ld hl, SCC_AutoMorph_Target_Low
    add hl, de
    ld a, (hl)                      ; A = low byte
    push af                         ; save low byte
    
    ld a, c
    ld e, a
    ld d, 0
    ld hl, SCC_AutoMorph_Target_High
    add hl, de
    ld d, (hl)                      ; D = high byte
    pop af
    ld e, a                         ; E = low byte
    
    ; DE = target waveform pointer
    ex de, hl                       ; HL = target waveform pointer
    ld a, c                         ; A = slot number
    
    ; Speed=1: standard inc/dec-by-1 morph (zero overhead vs before).
    ; Speed>1: single-pass fast morph with step size = speed (avoids N-call loop).
    dec b                           ; B = speed-1; Z if speed was 1
    jr z, .slow_morph_SCC_Update
    inc b                           ; restore B = speed
    call SCC_Morph_Waveform_Fast    ; A=slot, HL=target, B=speed
    jr .next_slot_SCC_Update
.slow_morph_SCC_Update:
    call SCC_Morph_Waveform         ; A=slot, HL=target
    
.next_slot_SCC_Update:
    pop bc
    inc c                           ; Next slot
    djnz .slot_loop_SCC_Update
    
    ; Process auto-volume for all 5 channels
    call SCC_Update_Auto_Volume

    ; Process auto-freq (frequency glide) for all 5 channels.
    ; Runs before LFO so LFO vibrato is applied on top of the glided base period.
    call SCC_Update_Auto_Freq

    ; Process LFO frequency for all 5 channels
    call SCC_Update_LFO_Freq
    
.done_SCC_Update:
    pop hl
    pop de
    pop bc
    pop af
    ret

; ==============================================================================
; SCC_Update_Auto_Volume
; ==============================================================================
; Update auto-volume state for all channels (called from SCC_Update).
; Input:  None
; Output: None
; Preserves: All registers
; ==============================================================================
SCC_Update_Auto_Volume:
    push af
    push bc
    push de
    push hl
    
    ld b, 5                         ; 5 channels
    ld c, 0                         ; Start with channel 0
    
.channel_loop_SCC_Update_Auto_Volume:
    push bc
    
    ; Check if this channel is active
    ld a, c
    ld e, a
    ld d, 0
    ld hl, SCC_AutoVol_Active
    add hl, de
    ld a, (hl)
    or a
    jr z, .next_channel_SCC_Update_Auto_Volume  ; Skip if not active
    
    ; Increment counter for this channel
    ld a, c
    ld e, a
    ld d, 0
    ld hl, SCC_AutoVol_Counter
    add hl, de
    ld a, (hl)
    inc a
    ld (hl), a                      ; Store incremented counter
    ld b, a                         ; B = new counter value (save before D gets clobbered)
    
    ; Get speed for this channel
    ld a, c
    ld e, a
    ld d, 0                         ; D must be 0 - reset explicitly
    ld hl, SCC_AutoVol_Speed
    add hl, de
    ld a, (hl)                      ; A = speed
    inc a                           ; A = speed+1
    
    ; Compare counter (B) with speed+1 (A)
    ld e, a                         ; E = speed+1 (free up A)
    ld a, b                         ; A = counter
    cp e
    jr c, .next_channel_SCC_Update_Auto_Volume  ; If counter < speed+1, skip
    
    ; Counter reached speed, reset it
    ld a, c
    ld e, a
    ld d, 0
    ld hl, SCC_AutoVol_Counter
    add hl, de
    ld (hl), 0
    
    ; Get current volume from RAM mirror (SCC vol regs are write-only, reads return 0)
    ld a, c
    ld e, a
    ld d, 0
    ld hl, SCC_AutoVol_Current
    add hl, de
    ld a, (hl)                      ; A = current volume (from RAM)
    and $0F                         ; Mask to 4 bits
    ld b, a                         ; B = current volume
    
    ; Get target volume
    ld a, c
    ld e, a
    ld d, 0
    ld hl, SCC_AutoVol_Target
    add hl, de
    ld a, (hl)                      ; A = target volume
    
    ; Compare target (A) with current (B): cp computes A - B
    cp b
    jr z, .stop_auto_vol_channel    ; target == current: stop
    jr c, .decrease_volume          ; target < current: decrease
    
.increase_volume:
    inc b                           ; Increase volume toward target
    jr .write_volume
    
.decrease_volume:
    dec b                           ; Decrease volume toward target
    
.write_volume:
    ld a, c
    ld e, a
    ld d, 0
    ld a, b
    and $0F                         ; A = new volume
    ld hl, SCC_VOL_1                ; Write to hardware
    add hl, de
    ld (hl), a
    ld hl, SCC_AutoVol_Current      ; Update RAM mirror
    add hl, de
    ld (hl), a
    jr .next_channel_SCC_Update_Auto_Volume
    
.stop_auto_vol_channel:
    ; Reached target, deactivate auto-volume
    ld a, c
    ld e, a
    ld d, 0
    ld hl, SCC_AutoVol_Active
    add hl, de
    xor a
    ld (hl), a
    
.next_channel_SCC_Update_Auto_Volume:
    pop bc
    inc c                           ; Next channel
    djnz .channel_loop_SCC_Update_Auto_Volume
    
    pop hl
    pop de
    pop bc
    pop af
    ret

; ==============================================================================
; SCC_Start_Auto_Morph
; ==============================================================================
; Start automatic morphing for a waveform slot.
; Input:  A  = Waveform slot (0-3)
;         HL = Pointer to target 32-byte waveform
;         B  = Speed (0=every frame, 1=every 2 frames, etc.)
; Output: None
; Preserves: BC, DE, HL
; ==============================================================================
SCC_Start_Auto_Morph:
    push af
    push bc
    push de
    push hl
    
    cp 4
    jr nc, .done_SCC_Start_Auto_Morph
    
    ; Check speed == 0: stop/deactivate this slot
    ld e, a                         ; E = slot (save before A is clobbered)
    ld a, b                         ; A = speed
    or a
    ld a, e                         ; A = slot (restore regardless of branch)
    jr z, .stop_SCC_Start_Auto_Morph
    
    ; A = slot (0-3), HL = target waveform ptr, B = speed > 0
    ; Save slot and target pointer in safe places
    ld e, a                         ; E = slot number
    ld d, 0                         ; DE = slot index
    push hl                         ; Save target pointer on stack (5th push)
    
    ; Store target pointer low byte
    ld hl, SCC_AutoMorph_Target_Low
    add hl, de
    pop bc                          ; BC = target pointer, Stack back to 4 items
    push bc                         ; Push it back (5th push again)
    ld a, c
    ld (hl), a
    
    ; Store target pointer high byte  
    ld hl, SCC_AutoMorph_Target_High
    add hl, de
    ld a, b
    ld (hl), a
    
    ; Get original BC from stack (contains speed in B)
    pop bc                          ; Discard target pointer
    pop hl                          ; HL = original HL
    pop de                          ; DE = original DE
    pop bc                          ; BC = original BC (speed in B!)
    pop af                          ; AF = original AF (slot in A)
    
    ; Now we have: A = slot, B = speed, but we popped everything!
    ; We need to re-setup and save for final pops
    push af                         ; Save slot
    push bc                         ; Save BC with speed
    push de                         ; Save DE
    push hl                         ; Save HL
    
    ; Recalculate slot index
    ld e, a                         ; E = slot
    ld d, 0
    
    ; Store speed
    ld hl, SCC_AutoMorph_Speed
    add hl, de
    ld a, b                         ; A = speed from B
    ld (hl), a
    
    ; Set active flag to 2: first-frame skip (SCC_Update will lower to 1 next frame)
    ld hl, SCC_AutoMorph_Active
    add hl, de
    ld (hl), 2
    jr .done_SCC_Start_Auto_Morph
    
.stop_SCC_Start_Auto_Morph:
    ; Speed == 0: deactivate this slot
    ld e, a                         ; E = slot
    ld d, 0
    ld hl, SCC_AutoMorph_Active
    add hl, de
    xor a
    ld (hl), a
    
.done_SCC_Start_Auto_Morph:
    pop hl
    pop de
    pop bc
    pop af
    ret

; ==============================================================================
; SCC_Start_Auto_Volume
; ==============================================================================
; Start automatic volume transition for a channel.
; Input:  A = Channel (0-4)
;         D = Target volume (0-15)
;         E = Speed (0=every frame, 1=every 2 frames, etc.)
; Output: None
; Preserves: All registers
; ==============================================================================
SCC_Start_Auto_Volume:
    push af
    push bc
    push de
    push hl
    
    ; Validate channel
    cp 5
    jr nc, .done_SCC_Start_Auto_Volume  ; Invalid channel
    
    ; A = channel (0-4), D = target volume, E = speed
    ; Keep D and E untouched throughout - never use DE for address calculation!
    ; Use 'ld hl, BASE; add a, l; ld l, a' to compute HL = BASE + channel.
    ; This works because all base addresses are $E2xx and offsets 0-4 never carry.
    ld b, a                         ; B = channel
    
    ; Set Active flag (Active[channel] = 1)
    ld hl, SCC_AutoVol_Active
    ld a, b
    add a, l
    ld l, a                         ; HL = SCC_AutoVol_Active + channel
    ld (hl), 1
    
    ; Set Target volume (Target[channel] = D & $0F)
    ld hl, SCC_AutoVol_Target
    ld a, b
    add a, l
    ld l, a                         ; HL = SCC_AutoVol_Target + channel
    ld a, d
    and $0F
    ld (hl), a
    
    ; Set Speed (Speed[channel] = E)
    ld hl, SCC_AutoVol_Speed
    ld a, b
    add a, l
    ld l, a                         ; HL = SCC_AutoVol_Speed + channel
    ld a, e
    ld (hl), a
    
    ; Reset Counter to 0
    ld hl, SCC_AutoVol_Counter
    ld a, b
    add a, l
    ld l, a                         ; HL = SCC_AutoVol_Counter + channel
    ld (hl), 0
    
.done_SCC_Start_Auto_Volume:
    pop hl
    pop de
    pop bc
    pop af
    ret

; ==============================================================================
; SCC_Stop_Auto_Volume
; ==============================================================================
; Stop automatic volume transition for a channel.
; Input:  A = Channel (0-4), or $FF to stop all channels
; Output: None
; Preserves: All registers
; ==============================================================================
SCC_Stop_Auto_Volume:
    push af
    push bc
    push hl
    
    ; Check if stopping all channels
    cp $FF
    jr z, .stop_all_SCC_Stop_Auto_Volume
    
    ; Stop single channel
    cp 5
    jr nc, .done_SCC_Stop_Auto_Volume   ; Invalid channel
    
    ld c, a
    ld b, 0
    ld hl, SCC_AutoVol_Active
    add hl, bc
    xor a
    ld (hl), a
    jr .done_SCC_Stop_Auto_Volume
    
.stop_all_SCC_Stop_Auto_Volume:
    xor a
    ld hl, SCC_AutoVol_Active
    ld (hl), a
    inc hl
    ld (hl), a
    inc hl
    ld (hl), a
    inc hl
    ld (hl), a
    inc hl
    ld (hl), a
    
.done_SCC_Stop_Auto_Volume:
    pop hl
    pop bc
    pop af
    ret

; ==============================================================================
; SCC_Stop_Auto_Morph
; ==============================================================================
; Stop automatic morphing for a waveform slot.
; Input:  A = Waveform slot (0-3)
; Output: None
; Preserves: All registers
; ==============================================================================
SCC_Stop_Auto_Morph:
    push af
    push hl
    push de
    
    cp 4
    jr nc, .done_SCC_Stop_Auto_Morph
    
    ld e, a
    ld d, 0
    ld hl, SCC_AutoMorph_Active
    add hl, de
    ld (hl), 0                      ; Clear active flag
    
.done_SCC_Stop_Auto_Morph:
    pop de
    pop hl
    pop af
    ret

; ==============================================================================
; SCC_Start_Auto_Freq
; ==============================================================================
; Start (or stop) automatic frequency glide for a channel.
; The channel's base period (SCC_LastSetFreq) steps toward the target each frame.
; Stops when target is reached, or when SCC_Set_Frequency is called for that channel.
; LFO vibrato is applied on top of the gliding base period.
; NOTE: MSX period values are inverted: lower period = higher pitch.
;
; Input:  A  = Channel (0-4)
;         HL = Target period (12-bit, same format as NOTE_xx constants)
;         B  = Speed (0=stop glide, 1-255=step size per frame)
; Output: None
; Preserves: All registers
; ==============================================================================
SCC_Start_Auto_Freq:
    push af
    push bc
    push de
    push hl
    ; A=channel, B=speed, HL=target all still valid after push

    cp 5
    jr nc, .done_SCC_Start_Auto_Freq

    ; D = channel (safe copy), A = speed for zero-check
    ld d, a             ; D = channel
    ld a, b             ; A = speed
    or a
    jr nz, .activate_SCC_Start_Auto_Freq

    ; Speed == 0: deactivate
    ld e, d             ; DE = channel
    ld d, 0
    ld hl, SCC_AutoFreq_Active
    add hl, de
    xor a
    ld (hl), a
    jr .done_SCC_Start_Auto_Freq

.activate_SCC_Start_Auto_Freq:
    ; D=channel, B=speed, HL=target period, A=speed
    ld e, d             ; E = channel
    ld d, 0             ; DE = channel index

    ; Store target Lo (HL = target period, C = lo byte via stack)
    push hl             ; save target period
    ld hl, SCC_AutoFreq_Target_Lo
    add hl, de
    pop bc              ; BC = target (B=hi, C=lo)
    push bc             ; re-save for Hi byte
    ld (hl), c          ; store lo

    ; Store target Hi
    ld hl, SCC_AutoFreq_Target_Hi
    add hl, de
    pop bc              ; BC = target
    ld (hl), b          ; store hi

    ; Store speed (A = speed, saved before branching)
    ld hl, SCC_AutoFreq_Speed
    add hl, de
    ld (hl), a

    ; Set Active = 2 (first-frame skip, consistent with auto-morph)
    ld hl, SCC_AutoFreq_Active
    add hl, de
    ld (hl), 2

.done_SCC_Start_Auto_Freq:
    pop hl
    pop de
    pop bc
    pop af
    ret

; ==============================================================================
; SCC_Update_Auto_Freq
; ==============================================================================
; Advance frequency glide for all active channels (called from SCC_Update).
; Each active channel's base period (SCC_LastSetFreq) is stepped toward its
; target by 'speed' units. Deactivates when target is reached.
; Writes the new period to both SCC_LastSetFreq AND the hardware register so
; the result is correct whether or not LFO is also active (LFO will overwrite
; hardware with LastSetFreq+offset when it runs immediately after).
; NOTE: MSX period is inverted: lower value = higher pitch.
;   current > target → current pitch is lower → subtract speed (raise pitch)
;   current < target → current pitch is higher → add speed (lower pitch)
; Input:  None
; Output: None
; Preserves: All registers
; ==============================================================================
SCC_Update_Auto_Freq:
    push af
    push bc
    push de
    push hl
    push ix

    ld b, 5
    ld ixh, 0
    ld ixl, 0               ; IX = channel index (0-4)

.channel_loop_SCC_Update_Auto_Freq:
    push bc                 ; save outer loop counter

    ; --- Check active flag ---
    push ix
    pop bc                  ; BC = channel
    ld hl, SCC_AutoFreq_Active
    add hl, bc
    ld a, (hl)
    or a
    jp z, .next_channel_SCC_Update_Auto_Freq

    ; --- First-frame skip: Active=2 → lower to 1 and skip ---
    cp 2
    jr nz, .do_glide_SCC_Update_Auto_Freq
    ld (hl), 1
    jp .next_channel_SCC_Update_Auto_Freq

.do_glide_SCC_Update_Auto_Freq:
    ; --- Load current period from SCC_LastSetFreq into DE ---
    push ix
    pop bc
    ld hl, SCC_LastSetFreq_Lo
    add hl, bc
    ld e, (hl)
    ld hl, SCC_LastSetFreq_Hi
    add hl, bc
    ld d, (hl)              ; DE = current period

    ; --- Load target period into BC ---
    push ix
    pop bc
    ld hl, SCC_AutoFreq_Target_Lo
    add hl, bc
    ld a, (hl)              ; A = lo byte (keep BC intact for Hi lookup!)
    ld hl, SCC_AutoFreq_Target_Hi
    add hl, bc
    ld b, (hl)              ; B = hi byte
    ld c, a                 ; C = lo byte → BC = target period

    ; --- Check equality ---
    ld a, d
    cp b                    ; compare hi bytes
    jr nz, .not_equal_SCC_Update_Auto_Freq
    ld a, e
    cp c                    ; compare lo bytes
    jp z, .deactivate_SCC_Update_Auto_Freq

.not_equal_SCC_Update_Auto_Freq:
    ; --- Load speed ---
    push bc                 ; save target
    push ix
    pop bc                  ; BC = channel
    ld hl, SCC_AutoFreq_Speed
    add hl, bc
    ld a, (hl)              ; A = speed
    pop bc                  ; BC = target restored

    ; --- Determine direction ---
    ; current(DE) > target(BC): period is higher, pitch is lower → subtract speed
    ; current(DE) < target(BC): period is lower, pitch is higher → add speed
    ld h, d
    ld l, e                 ; HL = current
    or a                    ; clear carry
    sbc hl, bc              ; HL = current - target; NC if current >= target
    jp nc, .glide_up_SCC_Update_Auto_Freq   ; current > target: subtract (raise pitch)
    ; current < target: add (lower pitch)

.glide_down_SCC_Update_Auto_Freq:
    ; Add speed to period (lower pitch toward target)
    ld h, d
    ld l, e                 ; HL = current (restore from DE)
    ld d, 0
    ld e, a                 ; DE = speed
    add hl, de              ; HL = current + speed
    ; Clamp: if HL > target, set HL = target
    ; (HL - BC carries when HL < BC, i.e. no overshoot)
    push hl
    or a
    sbc hl, bc              ; C=1: HL < target (not overshot), NC: HL >= target (overshot)
    pop hl
    jr c, .write_new_SCC_Update_Auto_Freq
    ld h, b
    ld l, c                 ; clamp to target
    jr .write_new_SCC_Update_Auto_Freq

.glide_up_SCC_Update_Auto_Freq:
    ; Subtract speed from period (raise pitch toward target)
    ld h, d
    ld l, e                 ; HL = current (restore from DE)
    ld d, 0
    ld e, a                 ; DE = speed
    or a
    sbc hl, de              ; HL = current - speed
    ; Clamp: if HL < target, set HL = target
    ; (HL - BC carries when HL < BC, i.e. undershot)
    push hl
    or a
    sbc hl, bc              ; C=1: HL < target (undershot), NC: HL >= target (ok)
    pop hl
    jr nc, .write_new_SCC_Update_Auto_Freq
    ld h, b
    ld l, c                 ; clamp to target
    jr .write_new_SCC_Update_Auto_Freq

.deactivate_SCC_Update_Auto_Freq:
    ; current == target: deactivate
    push ix
    pop bc
    ld hl, SCC_AutoFreq_Active
    add hl, bc
    xor a
    ld (hl), a
    jp .next_channel_SCC_Update_Auto_Freq

.write_new_SCC_Update_Auto_Freq:
    ; HL = new period. Store to SCC_LastSetFreq and write hardware.
    push ix
    pop bc
    push hl                 ; save new period
    ld hl, SCC_LastSetFreq_Lo
    add hl, bc
    pop de                  ; DE = new period
    push de                 ; re-save for hardware write
    ld (hl), e              ; store lo
    ld hl, SCC_LastSetFreq_Hi
    add hl, bc
    ld (hl), d              ; store hi
    ; Write to hardware register
    push ix
    pop bc
    ld a, c
    add a, a                ; A = channel * 2
    ld e, a
    ld d, 0
    ld hl, SCC_FREQ_1
    add hl, de              ; HL = hardware register address
    pop de                  ; DE = new period
    ld a, e
    ld (hl), a              ; write lo byte
    inc hl
    ld a, d
    and $0F                 ; mask to 12 bits
    ld (hl), a              ; write hi byte

.next_channel_SCC_Update_Auto_Freq:
    inc ixl
    pop bc                  ; restore outer loop counter
    dec b
    jp nz, .channel_loop_SCC_Update_Auto_Freq

    pop ix
    pop hl
    pop de
    pop bc
    pop af
    ret

; ==============================================================================
; SCC_Update_LFO_Freq
; ==============================================================================
; Update LFO frequency state for all channels (called from SCC_Update).
; Now updates EVERY frame with step amount from speed parameter.
; Input:  None
; Output: None
; Preserves: All registers
; ==============================================================================
SCC_Update_LFO_Freq:
    push af
    push bc
    push de
    push hl
    push ix
    
    ld b, 5                     ; 5 channels
    ld ixh, 0
    ld ixl, 0                   ; IX = channel (start with 0)
    
.channel_loop_SCC_Update_LFO_Freq:
    push bc
    
    ; Check if this channel's LFO is active (depth != 0)
    push ix
    pop bc                      ; BC = channel
    ld hl, SCC_LfoFreq_Depth
    add hl, bc
    ld a, (hl)
    or a
    jp z, .next_channel_SCC_Update_LFO_Freq  ; Skip if depth == 0
    ld c, a                     ; C = depth (save for later)
    
    ; Get current state and update direction
    push ix
    pop de                      ; DE = channel
    ld hl, SCC_LfoFreq_State
    add hl, de
    ld a, (hl)                  ; A = current state (SIGNED)
    ld b, a                     ; B = current state
    
    ld hl, SCC_LfoFreq_Update
    add hl, de
    ld a, (hl)                  ; A = update direction (SIGNED ±speed)
    
    ; Calculate new state: state += update
    add a, b                    ; A = new state
    ld b, a                     ; B = new state
    
    ; Check if we need to clamp and reverse
    ; First check if positive and >= depth
    ld a, b                     ; A = new state
    or a
    jp m, .check_negative_SCC_Update_LFO_Freq  ; If negative, check floor
    
    ; Positive: compare with depth
    cp c                        ; Compare new_state with depth
    jr c, .store_state_SCC_Update_LFO_Freq  ; If new_state < depth, no clamp needed
    
    ; At or beyond ceiling: clamp to depth and reverse
    ld b, c                     ; Clamp state to depth
    push ix
    pop de
    ld hl, SCC_LfoFreq_Speed
    add hl, de
    ld a, (hl)                  ; A = step amount
    neg                         ; A = -step
    ld hl, SCC_LfoFreq_Update
    add hl, de
    ld (hl), a                  ; update = -step
    jr .store_state_SCC_Update_LFO_Freq
    
.check_negative_SCC_Update_LFO_Freq:
    ; Negative: compare with -depth
    ld a, c                     ; A = depth
    neg                         ; A = -depth
    cp b                        ; Compare -depth with new_state
    jr c, .store_state_SCC_Update_LFO_Freq  ; If -depth < new_state (unsigned), no clamp needed
    
    ; At or beyond floor: clamp to -depth and reverse
    ld b, a                     ; Clamp state to -depth (A already = -depth)
    push ix
    pop de
    ld hl, SCC_LfoFreq_Speed
    add hl, de
    ld a, (hl)                  ; A = step amount (positive)
    ld hl, SCC_LfoFreq_Update
    add hl, de
    ld (hl), a                  ; update = +step
    
.store_state_SCC_Update_LFO_Freq:
    ; Store new state
    push ix
    pop de
    ld hl, SCC_LfoFreq_State
    add hl, de
    ld (hl), b                  ; Store clamped state
    
    ; Calculate new frequency: last_set_frequency + state
    push ix
    pop bc                      ; BC = channel
    ld hl, SCC_LastSetFreq_Lo
    add hl, bc
    ld e, (hl)                  ; E = last_set_freq low
    ld hl, SCC_LastSetFreq_Hi
    add hl, bc
    ld d, (hl)                  ; D = last_set_freq high
    ex de, hl                   ; HL = last_set_frequency
    
    ; Reload state from memory (safer than relying on register)
    push ix
    pop bc                      ; BC = channel
    push hl                     ; Save frequency
    ld hl, SCC_LfoFreq_State
    add hl, bc
    ld a, (hl)                  ; A = state (SIGNED, from memory)
    pop hl                      ; Restore frequency
    
    ; Add SIGNED state to frequency (16-bit + 8-bit signed)
    or a
    jp p, .positive_offset_SCC_Update_LFO_Freq
    
    ; Negative offset: sign-extend and add
    ld e, a
    ld d, $FF                   ; DE = sign-extended state
    add hl, de                  ; HL = frequency + state
    jr .write_hardware_SCC_Update_LFO_Freq
    
.positive_offset_SCC_Update_LFO_Freq:
    ; Positive offset
    ld e, a
    ld d, 0                     ; DE = zero-extended state
    add hl, de                  ; HL = frequency + state
    
.write_hardware_SCC_Update_LFO_Freq:
    ; Write new frequency to hardware (not via SCC_Set_Frequency)
    push ix
    pop bc                      ; BC = channel
    ld a, c
    add a, a                    ; A = channel * 2
    ld e, a
    ld d, 0
    push hl
    ld hl, SCC_FREQ_1
    add hl, de
    ex de, hl                   ; DE = hardware register
    pop hl                      ; HL = new frequency
    ld a, l
    ld (de), a
    inc de
    ld a, h
    and $0F
    ld (de), a
    
.next_channel_SCC_Update_LFO_Freq:
    inc ixl                     ; Next channel
    pop bc
    dec b
    jp nz, .channel_loop_SCC_Update_LFO_Freq
    
    pop ix
    pop hl
    pop de
    pop bc
    pop af
    ret

;-------------------------------------------------------------------------------
; basic waveforms
;-------------------------------------------------------------------------------
WAVE_SIN:
    db $0D, $25, $3C, $51, $63, $71, $7A, $7F, $7F, $7A, $71, $63, $51, $3C, $25, $0D
    db $F3, $DB, $C4, $AF, $9D, $8F, $86, $81, $81, $86, $8F, $9D, $AF, $C4, $DB, $F3

WAVE_SAW:
    db $78, $7F, $77, $6B, $67, $59, $55, $48, $44, $36, $33, $25, $21, $13, $10, $02
    db $FE, $F0, $ED, $DF, $DB, $CD, $CA, $BC, $B8, $AB, $A7, $99, $95, $89, $81, $88

; WAVE_SQR:
;     db $7F,$7F,$7F,$7F,$7F,$7F,$7F,$7F, $7F,$7F,$7F,$7F,$7F,$7F,$7F,$7F
;     db $81,$81,$81,$81,$81,$81,$81,$81, $81,$81,$81,$81,$81,$81,$81,$81

WAVE_TRI:
    db $00,$10,$20,$30,$40,$50,$60,$70, $7F,$70,$60,$50,$40,$30,$20,$10
    db $00,$F0,$E0,$D0,$C0,$B0,$A0,$90, $81,$90,$A0,$B0,$C0,$D0,$E0,$F0

;-------------------------------------------------------------------------------
; mixed basics
;-------------------------------------------------------------------------------
WAVE_SINSIN2: ; halve a period sine, the other half is the same sine an octave up
    db $00,$19,$31,$48,$5A,$6A,$77,$7F, $7F,$77,$6A,$5A,$48,$31,$19,$00
    db $E7,$B8,$96,$81,$89,$A6,$CF,$00, $E7,$B8,$96,$81,$89,$A6,$CF,$00

WAVE_SINSAW: ; Halve a period sine, the other half is a saw
    db $00,$19,$31,$48,$5A,$6A,$77,$7F, $7F,$77,$6A,$5A,$48,$31,$19,$00
    db $81,$89,$91,$99,$A1,$A9,$B1,$B9, $C1,$C9,$D1,$D9,$E1,$E9,$F1,$F9

WAVE_SINSAW2: ; Halve a period sine, the other half is a saw an octave up
    db $00,$19,$31,$48,$5A,$6A,$77,$7F, $7F,$77,$6A,$5A,$48,$31,$19,$00
    db $81,$91,$A1,$B1,$C1,$D1,$E1,$F1, $81,$91,$A1,$B1,$C1,$D1,$E1,$F1

; WAVE_SAWSAW2: ; Halve a period saw, the other half is a saw an octave up
;     db $01,$09,$11,$19,$21,$29,$31,$39, $41,$49,$51,$59,$61,$69,$71,$79
;     db $81,$91,$A1,$B1,$C1,$D1,$E1,$F1, $81,$91,$A1,$B1,$C1,$D1,$E1,$F1

; WAVE_SAW_SQRSQR_SAW:
;     db $01,$11,$21,$31,$41,$51,$61,$71, $7F,$7F,$7F,$7F,$7F,$7F,$7F,$7F
;     db $7F,$7F,$7F,$7F,$7F,$7F,$7F,$7F, $81,$91,$A1,$B1,$C1,$D1,$E1,$F1


; ;Pulse (25% duty - thin, nasal):
; Waveform_Pulse25:
;     db $7F,$7F,$7F,$7F,$7F,$7F,$7F,$7F, $81,$81,$81,$81,$81,$81,$81,$81
;     db $81,$81,$81,$81,$81,$81,$81,$81, $81,$81,$81,$81,$81,$81,$81,$81

; ;Pulse (12.5% duty - very thin):
; Waveform_Pulse12:
;     db $7F,$7F,$7F,$7F,$81,$81,$81,$81, $81,$81,$81,$81,$81,$81,$81,$81
;     db $81,$81,$81,$81,$81,$81,$81,$81, $81,$81,$81,$81,$81,$81,$81,$81

; Waveform_Pulse6:
;     db $7F,$7F,$81,$81,$81,$81,$81,$81, $81,$81,$81,$81,$81,$81,$81,$81
;     db $81,$81,$81,$81,$81,$81,$81,$81, $81,$81,$81,$81,$81,$81,$81,$81

;Organ (hollow, harmonic):
Waveform_Organ:
    db $00,$30,$50,$60,$70,$78,$7F,$78, $70,$60,$50,$30,$00,$D0,$B0,$A0
    db $90,$88,$81,$88,$90,$A0,$B0,$D0, $00,$30,$50,$60,$70,$78,$7F,$78

; ;Bass (strong fundamental):
; Waveform_Bass:
;     db $00,$40,$70,$7F,$70,$40,$00,$C0, $90,$81,$90,$C0,$00,$40,$70,$7F
;     db $70,$40,$00,$C0,$90,$81,$90,$C0, $00,$40,$70,$7F,$70,$40,$00,$C0

WAVE_THINNED_SIN:
    db $0D,$25,$3C,$51,$63,$71,$7A,$7F, $7F,$7A,$71,$63,$51,$3C,$25,$0D
    db $F3,$DB,$C4,$AF,$9D,$8F,$86,$81, $81,$86,$8F,$9D,$AF,$C4,$DB,$3F

WAVE_THINNED_SAW:
    db $01,$09,$11,$19,$21,$29,$31,$39, $41,$49,$51,$59,$61,$69,$71,$79
    db $81,$89,$91,$99,$A1,$A9,$B1,$B9, $C1,$C9,$D1,$D9,$E1,$E9,$F1,$3F
