; ==============================================================================
; SSP (Sound String Player) - Music/SFX Sequencer
; ==============================================================================
; This module provides a multi-channel music/sound effects sequencer using
; "sound strings" - sequences of PSG register writes with timing control.
;
; Features:
; - 8 virtual channels (can multiplex 3 PSG hardware channels)
; - Control bytes: WAIT, END, GOTO (jump), CALL (sub-strings with configurable stack)
; - Frame-based timing (60fps NTSC)
; - Independent playback per channel
; - Configurable call stack depth (change SSP_STACK_DEPTH constant below)
;
; Sound String Format:
; - PSG register writes: <reg#> <data>  (reg# 0-15)
; - Wait frames: %10nnnnnn (0-63 frames)
; - End string: 0xFF
; - Jump: 0xF0 <addr_low> <addr_high>
; - Call sub-string: 0xF2 <addr_low> <addr_high>
;
; Configuration:
; - To increase call stack depth, change SSP_STACK_DEPTH below (e.g., 4 → 16)
; - RAM usage per channel: 7 + (SSP_STACK_DEPTH * 2) bytes
; - Total RAM for 8 channels: 8 * SSP_CHANNEL_SIZE bytes
; ==============================================================================

; --- RAM Base Address ---
SSP_RAM_BASE     equ $E000       ; Base for 8 channels

; --- Stack Configuration ---
SSP_STACK_DEPTH  equ 8           ; Number of call stack levels (change to 8, 16, etc. as needed)
SSP_CHANNEL_SIZE equ 7 + (SSP_STACK_DEPTH * 2)  ; Calculated channel size

; --- Sound String Control Bytes ---
SSP_CTRL_WAIT    equ %10000000   ; Wait control byte mask (10nnnnnn)
SSP_CTRL_END     equ %11111111   ; End of sound string / return from sub-string
SSP_CTRL_GOTO    equ %11110000   ; Jump to absolute address
SSP_CTRL_CALL    equ %11110010   ; Call sub-sound-string (4-level stack)

; --- Hardware Extension Bytes ---
SSP_PPI_CLICK    equ %01000000   ; Toggle PPI keyclick bit (percussion transient)

; --- SCC Extension Bytes ---
; Waveform opcodes (16-bit pointer follows)
SSP_SCC_WAVE_1          equ %00010000   ; Waveform slot 1 + 2 bytes (pointer to 32-byte waveform)
SSP_SCC_WAVE_2          equ %00010001   ; Waveform slot 2 + 2 bytes
SSP_SCC_WAVE_3          equ %00010010   ; Waveform slot 3 + 2 bytes
SSP_SCC_WAVE_45         equ %00010011   ; Waveform slot 4 + 2 bytes (shared by channels 4-5)

; Frequency opcodes (2 bytes follow: fine, coarse)
SSP_SCC_FREQ_1          equ %00010100   ; Channel 1 frequency + 2 bytes (12-bit period)
SSP_SCC_FREQ_2          equ %00010101   ; Channel 2 frequency + 2 bytes
SSP_SCC_FREQ_3          equ %00010110   ; Channel 3 frequency + 2 bytes
SSP_SCC_FREQ_4          equ %00010111   ; Channel 4 frequency + 2 bytes
SSP_SCC_FREQ_5          equ %00011000   ; Channel 5 frequency + 2 bytes

; Volume opcodes (1 byte follows: 0-15)
SSP_SCC_VOL_1           equ %00011001   ; Channel 1 volume + 1 byte (4-bit)
SSP_SCC_VOL_2           equ %00011010   ; Channel 2 volume + 1 byte
SSP_SCC_VOL_3           equ %00011011   ; Channel 3 volume + 1 byte
SSP_SCC_VOL_4           equ %00011100   ; Channel 4 volume + 1 byte
SSP_SCC_VOL_5           equ %00011101   ; Channel 5 volume + 1 byte

; Reserved for future use
SSP_SCC_RESERVED_1E     equ %00011110
SSP_SCC_RESERVED_1F     equ %00011111

; --- SCC Orchestration Bytes ($D0-$DF) ---
; High-level SCC effects (auto-morph, auto-vol, LFO, etc.)
; $D0-$D3: free

; Waveform morphing - automatic (16-bit pointer + speed byte follows)
; Speed: 0=stop auto-morph, 1=step 1 unit/frame, N=step N units/frame
SSP_SCC_AUTO_MORPH_1    equ %11010000   ; Auto-morph slot 0 + 2 bytes (ptr) + 1 byte (speed)
SSP_SCC_AUTO_MORPH_2    equ %11010001   ; Auto-morph slot 1 + 2 bytes (ptr) + 1 byte (speed)
SSP_SCC_AUTO_MORPH_3    equ %11010010   ; Auto-morph slot 2 + 2 bytes (ptr) + 1 byte (speed)
SSP_SCC_AUTO_MORPH_45   equ %11010011   ; Auto-morph slot 3 + 2 bytes (ptr) + 1 byte (speed)

; Volume automation - automatic (target volume + speed byte follows)
SSP_SCC_AUTO_VOL_1      equ %11010100   ; Auto-volume ch 1 + 1 byte (target) + 1 byte (speed)
SSP_SCC_AUTO_VOL_2      equ %11010101   ; Auto-volume ch 2 + 1 byte (target) + 1 byte (speed)
SSP_SCC_AUTO_VOL_3      equ %11010110   ; Auto-volume ch 3 + 1 byte (target) + 1 byte (speed)
SSP_SCC_AUTO_VOL_4      equ %11010111   ; Auto-volume ch 4 + 1 byte (target) + 1 byte (speed)
SSP_SCC_AUTO_VOL_5      equ %11011000   ; Auto-volume ch 5 + 1 byte (target) + 1 byte (speed)

; LFO frequency vibrato (depth + speed bytes follow)
SSP_SCC_LFO_FREQ_1      equ %11011001   ; LFO freq ch 1 + 1 byte (depth) + 1 byte (speed)
SSP_SCC_LFO_FREQ_2      equ %11011010   ; LFO freq ch 2 + 1 byte (depth) + 1 byte (speed)
SSP_SCC_LFO_FREQ_3      equ %11011011   ; LFO freq ch 3 + 1 byte (depth) + 1 byte (speed)
SSP_SCC_LFO_FREQ_4      equ %11011100   ; LFO freq ch 4 + 1 byte (depth) + 1 byte (speed)
SSP_SCC_LFO_FREQ_5      equ %11011101   ; LFO freq ch 5 + 1 byte (depth) + 1 byte (speed)

; Frequency glide - automatic (2-byte target period + speed byte follows)
; Speed: 0=stop glide, 1-255=step per frame. Works in tandem with LFO_FREQ.
SSP_SCC_AUTO_FREQ_1     equ %11011110   ; Auto-freq ch 1 + 2 bytes (target) + 1 byte (speed)
SSP_SCC_AUTO_FREQ_2     equ %11011111   ; Auto-freq ch 2 + 2 bytes (target) + 1 byte (speed)
SSP_SCC_AUTO_FREQ_3     equ %11100000   ; Auto-freq ch 3 + 2 bytes (target) + 1 byte (speed)
SSP_SCC_AUTO_FREQ_4     equ %11100001   ; Auto-freq ch 4 + 2 bytes (target) + 1 byte (speed)
SSP_SCC_AUTO_FREQ_5     equ %11100010   ; Auto-freq ch 5 + 2 bytes (target) + 1 byte (speed)

; Future orchestration ($E3-$EF available)

; --- Channel Status ---
SSP_STATUS_IDLE     equ 0       ; Not playing
SSP_STATUS_PLAYING  equ 1       ; Currently playing
SSP_STATUS_WAITING  equ 2       ; Waiting for next interrupt

;------------------------------------------------------------------------------
; RAM Layout (8 channels × SSP_CHANNEL_SIZE bytes each)
;------------------------------------------------------------------------------
; Each channel structure:
;   +0: STATUS (1 byte) - IDLE/PLAYING/WAITING
;   +1: PTR (2 bytes) - Current read pointer in sound string
;   +3: START (2 bytes) - Start address of sound string (for restart)
;   +5: WAIT_COUNT (1 byte) - Frame counter for waits
;   +6: STACK_PTR (1 byte) - Sub-string call stack depth (0 to SSP_STACK_DEPTH)
;   +7: STACK (SSP_STACK_DEPTH × 2 bytes) - Return addresses for sub-strings
;------------------------------------------------------------------------------
SSP_SS0_STATUS      equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*0)+0      ; Channel 0
SSP_SS0_PTR         equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*0)+1
SSP_SS0_START       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*0)+3
SSP_SS0_WAIT_COUNT  equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*0)+5
SSP_SS0_STACK_PTR   equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*0)+6
SSP_SS0_STACK       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*0)+7

SSP_SS1_STATUS      equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*1)+0      ; Channel 1
SSP_SS1_PTR         equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*1)+1
SSP_SS1_START       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*1)+3
SSP_SS1_WAIT_COUNT  equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*1)+5
SSP_SS1_STACK_PTR   equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*1)+6
SSP_SS1_STACK       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*1)+7

SSP_SS2_STATUS      equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*2)+0      ; Channel 2
SSP_SS2_PTR         equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*2)+1
SSP_SS2_START       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*2)+3
SSP_SS2_WAIT_COUNT  equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*2)+5
SSP_SS2_STACK_PTR   equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*2)+6
SSP_SS2_STACK       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*2)+7

SSP_SS3_STATUS      equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*3)+0      ; Channel 3
SSP_SS3_PTR         equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*3)+1
SSP_SS3_START       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*3)+3
SSP_SS3_WAIT_COUNT  equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*3)+5
SSP_SS3_STACK_PTR   equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*3)+6
SSP_SS3_STACK       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*3)+7

SSP_SS4_STATUS      equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*4)+0      ; Channel 4
SSP_SS4_PTR         equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*4)+1
SSP_SS4_START       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*4)+3
SSP_SS4_WAIT_COUNT  equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*4)+5
SSP_SS4_STACK_PTR   equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*4)+6
SSP_SS4_STACK       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*4)+7

SSP_SS5_STATUS      equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*5)+0      ; Channel 5
SSP_SS5_PTR         equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*5)+1
SSP_SS5_START       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*5)+3
SSP_SS5_WAIT_COUNT  equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*5)+5
SSP_SS5_STACK_PTR   equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*5)+6
SSP_SS5_STACK       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*5)+7

SSP_SS6_STATUS      equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*6)+0      ; Channel 6
SSP_SS6_PTR         equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*6)+1
SSP_SS6_START       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*6)+3
SSP_SS6_WAIT_COUNT  equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*6)+5
SSP_SS6_STACK_PTR   equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*6)+6
SSP_SS6_STACK       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*6)+7

SSP_SS7_STATUS      equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*7)+0      ; Channel 7
SSP_SS7_PTR         equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*7)+1
SSP_SS7_START       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*7)+3
SSP_SS7_WAIT_COUNT  equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*7)+5
SSP_SS7_STACK_PTR   equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*7)+6
SSP_SS7_STACK       equ SSP_RAM_BASE+(SSP_CHANNEL_SIZE*7)+7


;------------------------------------------------------------------------------
_MIX_nnn_TTT        equ %10111000           ; B8:   Tone ON, Noise OFF
_MIX_NNN_ttt        equ %10000111           ; 87:   Tone OFF, Noise ON
_MIX_nnN_TTt        equ %10110001           ; B1:   Tone BC, Noise A
_MIX_Nnn_Ttt        equ %10011011           ; 9B:   Tone C, Noise C
_MIX_Nnn_ttt        equ %10011111           ; 9F:   Noise C
_MIX_nnN_Ttt        equ %10110011           ; B3:   Noise A, Tone C
_MIX_nnn_tTt        equ %10111010           ; BA:   Tone AC
_MIX_nNn_TTT        equ %10101000           ; A9:   Tone ON, Noise B
_MIX_nNn_TtT        equ %10101000           ; A9:   Tone AC, Noise B

;------------------------------------------------------------------------------
; SSP_Init - Initialize Sound String Player
;------------------------------------------------------------------------------
; Clears all 8 channel states to IDLE.
; NOTE: This does NOT initialize PSG hardware - call PSG_Init separately.
; Preserves: BC, HL
;------------------------------------------------------------------------------
SSP_Init:
    xor a
    ld (SSP_SS0_STATUS), a
    ld (SSP_SS0_WAIT_COUNT), a
    ld (SSP_SS0_STACK_PTR), a
    ld (SSP_SS1_STATUS), a
    ld (SSP_SS1_WAIT_COUNT), a
    ld (SSP_SS1_STACK_PTR), a
    ld (SSP_SS2_STATUS), a
    ld (SSP_SS2_WAIT_COUNT), a
    ld (SSP_SS2_STACK_PTR), a
    ld (SSP_SS3_STATUS), a
    ld (SSP_SS3_WAIT_COUNT), a
    ld (SSP_SS3_STACK_PTR), a
    ld (SSP_SS4_STATUS), a
    ld (SSP_SS4_WAIT_COUNT), a
    ld (SSP_SS4_STACK_PTR), a
    ld (SSP_SS5_STATUS), a
    ld (SSP_SS5_WAIT_COUNT), a
    ld (SSP_SS5_STACK_PTR), a
    ld (SSP_SS6_STATUS), a
    ld (SSP_SS6_WAIT_COUNT), a
    ld (SSP_SS6_STACK_PTR), a
    ld (SSP_SS7_STATUS), a
    ld (SSP_SS7_WAIT_COUNT), a
    ld (SSP_SS7_STACK_PTR), a

    call PSG_Init                   ; Initialize PSG hardware
    call SCC_Init                   ; Initialize SCC hardware

    ret

;------------------------------------------------------------------------------
; Channel offset lookup table (8 channels × 2 bytes each)
;------------------------------------------------------------------------------
SSP_Channel_Offsets:
    dw SSP_RAM_BASE+(SSP_CHANNEL_SIZE*0)    ; Channel 0
    dw SSP_RAM_BASE+(SSP_CHANNEL_SIZE*1)    ; Channel 1
    dw SSP_RAM_BASE+(SSP_CHANNEL_SIZE*2)    ; Channel 2
    dw SSP_RAM_BASE+(SSP_CHANNEL_SIZE*3)    ; Channel 3
    dw SSP_RAM_BASE+(SSP_CHANNEL_SIZE*4)    ; Channel 4
    dw SSP_RAM_BASE+(SSP_CHANNEL_SIZE*5)    ; Channel 5
    dw SSP_RAM_BASE+(SSP_CHANNEL_SIZE*6)    ; Channel 6
    dw SSP_RAM_BASE+(SSP_CHANNEL_SIZE*7)    ; Channel 7

;------------------------------------------------------------------------------
; SSP_Start_SoundString - Start playing a sound string on a channel
;------------------------------------------------------------------------------
; Input: A = channel number (0-7)
;        HL = start address of the sound string
; Preserves: All registers except inputs
;------------------------------------------------------------------------------
SSP_Start_SoundString:
    ; Validate channel number
    cp 8
    ret nc                      ; Return if A >= 8
    
    push bc
    push de
    push hl
    push af
    
    ; Calculate base address using lookup table: BC = SSP_Channel_Offsets[A * 2]
    ld e, a
    ld d, 0
    ld hl, SSP_Channel_Offsets
    add hl, de
    add hl, de                  ; HL = SSP_Channel_Offsets + (A * 2)
    ld c, (hl)
    inc hl
    ld b, (hl)                  ; BC = channel base address
    
    pop af                      ; Restore A (needed for sound string address)
    pop hl                      ; Restore HL (sound string address)
    
    ; Store HL to [BC+1] and [BC+2] (SSP_SSn_PTR)
    inc bc                      ; BC points to PTR
    ld a, l
    ld (bc), a
    inc bc
    ld a, h
    ld (bc), a
    
    ; Store HL to [BC+1] and [BC+2] (SSP_SSn_START)
    inc bc                      ; BC points to START
    ld a, l
    ld (bc), a
    inc bc
    ld a, h
    ld (bc), a
    
    ; Store 0 to [BC+1] (SSP_SSn_WAIT_COUNT)
    inc bc                      ; BC points to WAIT_COUNT
    xor a
    ld (bc), a
    
    ; Store 0 to [BC+1] (SSP_SSn_STACK_PTR)
    inc bc                      ; BC points to STACK_PTR
    ld (bc), a
    
    ; Store 1 to [BC-6] (SSP_SSn_STATUS = PLAYING)
    dec bc
    dec bc
    dec bc
    dec bc    
    dec bc    
    dec bc                      ; BC back to STATUS
    ld a, SSP_STATUS_PLAYING
    ld (bc), a
    
    pop de
    pop bc
    ret

;------------------------------------------------------------------------------
; SSP_Update - Update all sound string channels
;------------------------------------------------------------------------------
; Call this once per frame (60fps) to process all 8 channels.
; Preserves: AF, BC, DE, HL
;------------------------------------------------------------------------------
SSP_Update:
    push af
    push bc
    push de
    push hl
    
    ld bc, SSP_SS0_STATUS       ; Channel 0
    call SSP_Update_Channel
    ld bc, SSP_SS1_STATUS       ; Channel 1
    call SSP_Update_Channel
    ld bc, SSP_SS2_STATUS       ; Channel 2
    call SSP_Update_Channel
    ld bc, SSP_SS3_STATUS       ; Channel 3
    call SSP_Update_Channel
    ld bc, SSP_SS4_STATUS       ; Channel 4
    call SSP_Update_Channel
    ld bc, SSP_SS5_STATUS       ; Channel 5
    call SSP_Update_Channel
    ld bc, SSP_SS6_STATUS       ; Channel 6
    call SSP_Update_Channel
    ld bc, SSP_SS7_STATUS       ; Channel 7
    call SSP_Update_Channel
    
    ; Update SCC effects (auto-morph, etc.)
    call SCC_Update
    
    pop hl
    pop de
    pop bc
    pop af
    ret

;------------------------------------------------------------------------------
; SSP_Update_Channel - Update one channel (internal helper)
;------------------------------------------------------------------------------
; Input: BC = base address of channel state
; Preserves: Nothing (internal use only)
;------------------------------------------------------------------------------
SSP_Update_Channel:
    push bc                     ; Preserve BC for caller
    
    ld a, (bc)                  ; Load STATUS
    cp SSP_STATUS_IDLE
    jp z, .done_idle_SSP_Update_Channel            ; Not playing, return
    
    cp SSP_STATUS_WAITING
    jp z, .handle_waiting_SSP_Update_Channel
    
    ; Status is PLAYING - process sound string
.process_loop_SSP_Update_Channel:
    ; Load PTR into HL
    inc bc                      ; BC points to PTR low byte
    ld a, (bc)
    ld l, a
    inc bc                      ; BC points to PTR high byte
    ld a, (bc)
    ld h, a                     ; HL = current pointer
    dec bc
    dec bc                      ; BC back to STATUS
    
    ld a, (hl)                  ; Read next byte from sound string
    inc hl                      ; Advance pointer
    
    ; Check if it's a PSG register (0-15)
    cp 16
    jp c, .is_register_SSP_Update_Channel          ; < 16 = PSG register
    
    ; Check if it's an SCC register (16-31)
    cp 32
    jp c, .is_scc_register_SSP_Update_Channel      ; 16-31 = SCC register
    
    ; Check for hardware extension bytes
    cp SSP_PPI_CLICK
    jp z, .ppi_click_SSP_Update_Channel            ; 0x40 = PPI keyclick toggle
    
    ; Check for SCC orchestration ($D0-$EF)
    cp $D0
    jr c, .check_control_SSP_Update_Channel        ; < $D0, check control bytes
    cp $F0
    jp c, .is_scc_orchestration_SSP_Update_Channel ; $D0-$EF = SCC orchestration
    
.check_control_SSP_Update_Channel:
    ; Control byte
    cp SSP_CTRL_END
    jp z, .end_string_SSP_Update_Channel
    
    cp SSP_CTRL_GOTO
    jp z, .goto_address_SSP_Update_Channel
    
    cp SSP_CTRL_CALL
    jp z, .call_sub_string_SSP_Update_Channel
    
    ; Must be a wait control byte (10nnnnnn)
    and %00111111               ; Extract wait count (0-63)
    
    ; If wait count is 0, this is a 1-frame wait
    ; Store wait count + 1 to [BC+5] (so 0 becomes 1 frame)
    inc a                       ; Convert 0-63 to 1-64
    push bc
    inc bc
    inc bc
    inc bc
    inc bc
    inc bc                      ; BC points to WAIT_COUNT
    ld (bc), a
    pop bc                      ; BC back to STATUS
    
    ; Store updated HL to PTR
    push bc
    inc bc                      ; BC points to PTR
    ld a, l
    ld (bc), a
    inc bc
    ld a, h
    ld (bc), a
    pop bc                      ; BC back to STATUS
    
    ; Set status to WAITING and return (this consumes the frame)
    ld a, SSP_STATUS_WAITING
    ld (bc), a
    pop bc                      ; Restore caller's BC
    ret
    
.ppi_click_SSP_Update_Channel:
    ; Toggle PPI keyclick bit (percussion transient)
    ; Store updated HL to PTR (HL already advanced past opcode)
    push bc
    inc bc                      ; BC points to PTR
    ld a, l
    ld (bc), a
    inc bc
    ld a, h
    ld (bc), a
    pop bc                      ; BC back to STATUS
    
    call PPI_CLICK_TOGGLE       ; Toggle keyclick bit
    jp .process_loop_SSP_Update_Channel            ; Continue processing more opcodes

.is_scc_register_SSP_Update_Channel:
    ; A contains SCC opcode ($10-$1F), HL points to next byte
    ; Check which SCC opcode
    
    ; Waveform opcodes ($10-$13) - expect 16-bit pointer
    cp SSP_SCC_WAVE_1
    jr z, .scc_wave_1_SSP_Update_Channel
    cp SSP_SCC_WAVE_2
    jr z, .scc_wave_2_SSP_Update_Channel
    cp SSP_SCC_WAVE_3
    jr z, .scc_wave_3_SSP_Update_Channel
    cp SSP_SCC_WAVE_45
    jr z, .scc_wave_45_SSP_Update_Channel
    
    ; Frequency opcodes ($14-$18) - expect 2 bytes (fine, coarse)
    cp SSP_SCC_FREQ_1
    jr z, .scc_freq_1_SSP_Update_Channel
    cp SSP_SCC_FREQ_2
    jr z, .scc_freq_2_SSP_Update_Channel
    cp SSP_SCC_FREQ_3
    jr z, .scc_freq_3_SSP_Update_Channel
    cp SSP_SCC_FREQ_4
    jr z, .scc_freq_4_SSP_Update_Channel
    cp SSP_SCC_FREQ_5
    jr z, .scc_freq_5_SSP_Update_Channel
    
    ; Volume opcodes ($19-$1D) - expect 1 byte
    cp SSP_SCC_VOL_1
    jr z, .scc_vol_1_SSP_Update_Channel
    cp SSP_SCC_VOL_2
    jr z, .scc_vol_2_SSP_Update_Channel
    cp SSP_SCC_VOL_3
    jr z, .scc_vol_3_SSP_Update_Channel
    cp SSP_SCC_VOL_4
    jr z, .scc_vol_4_SSP_Update_Channel
    cp SSP_SCC_VOL_5
    jr z, .scc_vol_5_SSP_Update_Channel
    
    ; Unknown SCC opcode - ignore and continue
    jp .process_loop_SSP_Update_Channel

; --- SCC Waveform Handlers ---
.scc_wave_1_SSP_Update_Channel:
    ld a, 0
    jr .scc_wave_common_SSP_Update_Channel
.scc_wave_2_SSP_Update_Channel:
    ld a, 1
    jr .scc_wave_common_SSP_Update_Channel
.scc_wave_3_SSP_Update_Channel:
    ld a, 2
    jr .scc_wave_common_SSP_Update_Channel
.scc_wave_45_SSP_Update_Channel:
    ld a, 3
.scc_wave_common_SSP_Update_Channel:
    ; A = waveform slot (0-3)
    ; HL = pointer to 16-bit address in sound string
    push af                     ; Save waveform slot
    
    ; Read 16-bit pointer (little-endian: low, high)
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ; DE = waveform data pointer, HL = updated sound string pointer
    
    ; Store updated HL to PTR
    push bc
    inc bc                      ; BC points to PTR
    ld a, l
    ld (bc), a                  ; Store low byte
    inc bc
    ld a, h
    ld (bc), a                  ; Store high byte
    pop bc                      ; BC back to STATUS
    
    ; Call SCC_Set_Waveform(A = slot, HL = waveform pointer)
    ex de, hl                   ; HL = waveform pointer
    pop af                      ; A = waveform slot
    call SCC_Set_Waveform
    
    jp .process_loop_SSP_Update_Channel

; --- SCC Frequency Handlers ---
.scc_freq_1_SSP_Update_Channel:
    ld a, 0
    jr .scc_freq_common_SSP_Update_Channel
.scc_freq_2_SSP_Update_Channel:
    ld a, 1
    jr .scc_freq_common_SSP_Update_Channel
.scc_freq_3_SSP_Update_Channel:
    ld a, 2
    jr .scc_freq_common_SSP_Update_Channel
.scc_freq_4_SSP_Update_Channel:
    ld a, 3
    jr .scc_freq_common_SSP_Update_Channel
.scc_freq_5_SSP_Update_Channel:
    ld a, 4
.scc_freq_common_SSP_Update_Channel:
    ; A = channel (0-4)
    ; HL = pointer to fine/coarse bytes
    push af                     ; Save channel number
    
    ; Read frequency bytes (fine, coarse)
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ; DE = 12-bit frequency period
    
    ; Store updated HL to PTR
    push bc
    inc bc                      ; BC points to PTR
    ld a, l
    ld (bc), a
    inc bc
    ld a, h
    ld (bc), a
    pop bc                      ; BC back to STATUS
    
    ; Call SCC_Set_Frequency(A = channel, HL = frequency)
    ex de, hl                   ; HL = frequency
    pop af                      ; A = channel number
    call SCC_Set_Frequency
    jp .process_loop_SSP_Update_Channel

; --- SCC Volume Handlers ---
.scc_vol_1_SSP_Update_Channel:
    ld a, 0
    jr .scc_vol_common_SSP_Update_Channel
.scc_vol_2_SSP_Update_Channel:
    ld a, 1
    jr .scc_vol_common_SSP_Update_Channel
.scc_vol_3_SSP_Update_Channel:
    ld a, 2
    jr .scc_vol_common_SSP_Update_Channel
.scc_vol_4_SSP_Update_Channel:
    ld a, 3
    jr .scc_vol_common_SSP_Update_Channel
.scc_vol_5_SSP_Update_Channel:
    ld a, 4
.scc_vol_common_SSP_Update_Channel:
    ; A = channel (1-5)
    ; HL = pointer to volume byte
    push af                     ; Save channel number
    
    ; Read volume byte
    ld e, (hl)                  ; E = volume value
    inc hl
    
    ; Store updated HL to PTR
    push bc
    inc bc                      ; BC points to PTR
    ld a, l
    ld (bc), a                  ; Store low byte
    inc bc
    ld a, h
    ld (bc), a                  ; Store high byte
    pop bc                      ; BC back to STATUS
    
    ; Call SCC_Set_Volume(A = channel, B = volume)
    ld d, b                     ; D = previous B value
    ld b, e                     ; B = volume value
    pop af                      ; A = channel number

    call SCC_Set_Volume
    ld b, d                     ; Restore previous B value
    jp .process_loop_SSP_Update_Channel

; --- SCC Orchestration Handlers ---
.is_scc_orchestration_SSP_Update_Channel:
    ; A = opcode ($D0-$DF), HL = pointer to next byte
    cp SSP_SCC_AUTO_MORPH_1
    jr z, .scc_auto_morph_1_SSP_Update_Channel
    cp SSP_SCC_AUTO_MORPH_2
    jr z, .scc_auto_morph_2_SSP_Update_Channel
    cp SSP_SCC_AUTO_MORPH_3
    jr z, .scc_auto_morph_3_SSP_Update_Channel
    cp SSP_SCC_AUTO_MORPH_45
    jr z, .scc_auto_morph_45_SSP_Update_Channel
    
    cp SSP_SCC_AUTO_VOL_1
    jr z, .scc_auto_vol_1_SSP_Update_Channel
    cp SSP_SCC_AUTO_VOL_2
    jr z, .scc_auto_vol_2_SSP_Update_Channel
    cp SSP_SCC_AUTO_VOL_3
    jr z, .scc_auto_vol_3_SSP_Update_Channel
    cp SSP_SCC_AUTO_VOL_4
    jr z, .scc_auto_vol_4_SSP_Update_Channel
    cp SSP_SCC_AUTO_VOL_5
    jr z, .scc_auto_vol_5_SSP_Update_Channel
    
    cp SSP_SCC_LFO_FREQ_1
    jr z, .scc_lfo_freq_1_SSP_Update_Channel
    cp SSP_SCC_LFO_FREQ_2
    jr z, .scc_lfo_freq_2_SSP_Update_Channel
    cp SSP_SCC_LFO_FREQ_3
    jr z, .scc_lfo_freq_3_SSP_Update_Channel
    cp SSP_SCC_LFO_FREQ_4
    jr z, .scc_lfo_freq_4_SSP_Update_Channel
    cp SSP_SCC_LFO_FREQ_5
    jr z, .scc_lfo_freq_5_SSP_Update_Channel

    cp SSP_SCC_AUTO_FREQ_1
    jp z, .scc_auto_freq_1_SSP_Update_Channel
    cp SSP_SCC_AUTO_FREQ_2
    jp z, .scc_auto_freq_2_SSP_Update_Channel
    cp SSP_SCC_AUTO_FREQ_3
    jp z, .scc_auto_freq_3_SSP_Update_Channel
    cp SSP_SCC_AUTO_FREQ_4
    jp z, .scc_auto_freq_4_SSP_Update_Channel
    cp SSP_SCC_AUTO_FREQ_5
    jp z, .scc_auto_freq_5_SSP_Update_Channel

    ; Unknown orchestration opcode - ignore
    jp .process_loop_SSP_Update_Channel

.scc_auto_morph_1_SSP_Update_Channel:
    ld a, 0
    jr .scc_auto_morph_common_SSP_Update_Channel
.scc_auto_morph_2_SSP_Update_Channel:
    ld a, 1
    jr .scc_auto_morph_common_SSP_Update_Channel
.scc_auto_morph_3_SSP_Update_Channel:
    ld a, 2
    jr .scc_auto_morph_common_SSP_Update_Channel
.scc_auto_morph_45_SSP_Update_Channel:
    ld a, 3
.scc_auto_morph_common_SSP_Update_Channel:
    ; A = waveform slot (0-3)
    ; HL = pointer to 16-bit waveform address + speed byte
    push bc                     ; Save BC (we'll modify it for PTR)  
    push af                     ; Save waveform slot
    push de                     ; Save DE (we'll use it for pointer)
    
    ; Read 16-bit pointer (little-endian)
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ; DE = target waveform pointer
    
    ; Read speed byte
    ld a, (hl)
    inc hl
    
    push af                     ; Save speed byte (B parameter for auto-morph)

    ; Store updated HL to PTR
    inc bc                      ; BC points to PTR
    ld a, l
    ld (bc), a
    inc bc
    ld a, h
    ld (bc), a
    
    pop af

    ld b, a                     ; B = speed (parameter for SCC_Start_Auto_Morph)

    ; Call SCC_Start_Auto_Morph(A = slot, HL = target waveform, B = speed)
    ex de, hl                   ; HL = target waveform pointer
    pop de                      ; Restore DE
    pop af                      ; A = waveform slot
    ; B already contains speed
    call SCC_Start_Auto_Morph

    pop bc

    jp .process_loop_SSP_Update_Channel

.scc_auto_vol_1_SSP_Update_Channel:
    ld a, 0
    jr .scc_auto_vol_common_SSP_Update_Channel
.scc_auto_vol_2_SSP_Update_Channel:
    ld a, 1
    jr .scc_auto_vol_common_SSP_Update_Channel
.scc_auto_vol_3_SSP_Update_Channel:
    ld a, 2
    jr .scc_auto_vol_common_SSP_Update_Channel
.scc_auto_vol_4_SSP_Update_Channel:
    ld a, 3
    jr .scc_auto_vol_common_SSP_Update_Channel
.scc_auto_vol_5_SSP_Update_Channel:
    ld a, 4
.scc_auto_vol_common_SSP_Update_Channel:
    ; A = channel (0-4)
    ; HL = pointer to target volume + speed byte
    push af                     ; Save channel on stack
    push bc                     ; Save BC (STATUS pointer)
    
    ; Read target volume byte
    ld d, (hl)
    inc hl
    ; D = target volume
    
    ; Read speed byte
    ld e, (hl)
    inc hl
    ; E = speed
    
    ; Store updated HL to PTR
    inc bc                      ; BC points to PTR
    ld a, l
    ld (bc), a
    inc bc
    ld a, h
    ld (bc), a
    
    ; Restore values for function call
    pop bc                      ; BC = STATUS pointer
    pop af                      ; A = channel
    ; D = target, E = speed
    
    ; Call SCC_Start_Auto_Volume(A = channel, D = target, E = speed)
    call SCC_Start_Auto_Volume
    
    jp .process_loop_SSP_Update_Channel

.scc_lfo_freq_1_SSP_Update_Channel:
    ld a, 0                     ; Channel 1
    jr .scc_lfo_freq_common_SSP_Update_Channel
.scc_lfo_freq_2_SSP_Update_Channel:
    ld a, 1                     ; Channel 2
    jr .scc_lfo_freq_common_SSP_Update_Channel
.scc_lfo_freq_3_SSP_Update_Channel:
    ld a, 2                     ; Channel 3
    jr .scc_lfo_freq_common_SSP_Update_Channel
.scc_lfo_freq_4_SSP_Update_Channel:
    ld a, 3                     ; Channel 4
    jr .scc_lfo_freq_common_SSP_Update_Channel
.scc_lfo_freq_5_SSP_Update_Channel:
    ld a, 4                     ; Channel 5
.scc_lfo_freq_common_SSP_Update_Channel:
    ; A = channel number (0-4)
    push af                     ; Save channel
    
    ; Read depth byte
    ld d, (hl)
    inc hl
    
    ; Read speed byte
    ld e, (hl)
    inc hl
    
    ; Update PTR
    push bc
    inc bc                      ; BC points to PTR
    ld a, l
    ld (bc), a
    inc bc
    ld a, h
    ld (bc), a
    pop bc                      ; BC back to STATUS
    
    ; Call SCC_Set_LFO_Freq
    pop af                      ; A = channel
    call SCC_Set_LFO_Freq
    
    jp .process_loop_SSP_Update_Channel

.scc_auto_freq_1_SSP_Update_Channel:
    ld a, 0
    jr .scc_auto_freq_common_SSP_Update_Channel
.scc_auto_freq_2_SSP_Update_Channel:
    ld a, 1
    jr .scc_auto_freq_common_SSP_Update_Channel
.scc_auto_freq_3_SSP_Update_Channel:
    ld a, 2
    jr .scc_auto_freq_common_SSP_Update_Channel
.scc_auto_freq_4_SSP_Update_Channel:
    ld a, 3
    jr .scc_auto_freq_common_SSP_Update_Channel
.scc_auto_freq_5_SSP_Update_Channel:
    ld a, 4
.scc_auto_freq_common_SSP_Update_Channel:
    ; A = channel (0-4), HL = pointer to: target_lo, target_hi, speed
    push bc                     ; save STATUS pointer
    push af                     ; save channel
    push de                     ; save DE

    ; Read 16-bit target period (little-endian)
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ; DE = target period

    ; Read speed byte
    ld a, (hl)
    inc hl
    push af                     ; save speed

    ; Store updated HL to PTR
    inc bc                      ; BC points to PTR
    ld a, l
    ld (bc), a
    inc bc
    ld a, h
    ld (bc), a

    pop af
    ld b, a                     ; B = speed

    ; Call SCC_Start_Auto_Freq(A=channel, HL=target_period, B=speed)
    ex de, hl                   ; HL = target period
    pop de                      ; restore DE
    pop af                      ; A = channel
    ; B already = speed
    call SCC_Start_Auto_Freq

    pop bc
    jp .process_loop_SSP_Update_Channel

.is_register_SSP_Update_Channel:
    ; A contains register number, read data byte
    push af
    ld e, (hl)                  ; Read data value
    inc hl                      ; Advance pointer
    
    ; Store updated HL to PTR
    push bc
    inc bc                      ; BC points to PTR
    ld a, l
    ld (bc), a
    inc bc
    ld a, h
    ld (bc), a
    pop bc                      ; BC back to STATUS
    
    pop af                      ; Restore register number
    call PSG_Write              ; Write register/data pair
    
    jp .process_loop_SSP_Update_Channel            ; Continue processing more opcodes
    
.end_string_SSP_Update_Channel:
    ; Check if stack is empty
    push bc
    inc bc
    inc bc
    inc bc
    inc bc
    inc bc
    inc bc                      ; BC points to STACK_PTR
    ld a, (bc)
    or a
    jr z, .end_idle_SSP_Update_Channel             ; Stack empty, set IDLE and return
    
    ; Stack not empty - pop return address and continue in same frame
    dec a                       ; Decrement stack depth
    ld (bc), a                  ; Store new stack depth
    inc bc                      ; BC points to STACK base
    
    ; Calculate stack offset: A * 2 + BC
    ld e, a
    ld d, 0
    sla e                       ; E = stack_depth * 2
    add hl, de                  ; HL = BC + offset (but we need to use correct base)
    ld l, c
    ld h, b
    add hl, de                  ; HL = STACK + (depth * 2)
    
    ; Load return address from stack
    ld a, (hl)
    ld e, a
    inc hl
    ld a, (hl)
    ld d, a                     ; DE = return address
    
    pop bc                      ; BC back to STATUS
    
    ; Store return address to PTR
    push bc
    inc bc                      ; BC points to PTR
    ld a, e
    ld (bc), a
    inc bc
    ld a, d
    ld (bc), a
    pop bc                      ; BC back to STATUS
    
    jp .process_loop_SSP_Update_Channel            ; Continue processing in same frame
    
.end_idle_SSP_Update_Channel:
    pop bc                      ; BC back to STATUS
    xor a
    ld (bc), a                  ; Set STATUS to IDLE
    pop bc                      ; Restore caller's BC
    ret
    
.call_sub_string_SSP_Update_Channel:
    ; Read 2-byte address (low, high) from sound string
    ld e, (hl)                  ; Low byte
    inc hl
    ld d, (hl)                  ; High byte
    inc hl                      ; HL = return address (after call)
    
    ; Push current HL (return address) to stack
    push de                     ; Save sub-string address
    push hl                     ; Save return address
    push bc                     ; Save BC
    
    ; Get stack pointer
    inc bc
    inc bc
    inc bc
    inc bc
    inc bc
    inc bc                      ; BC points to STACK_PTR
    ld a, (bc)
    ld e, a                     ; E = stack depth
    inc bc                      ; BC points to STACK base
    
    ; Calculate stack offset: depth * 2
    sla e                       ; E = depth * 2
    ld d, 0
    push bc
    pop ix                      ; IX = STACK base
    add ix, de                  ; IX = STACK + offset
    
    ; Store return address to stack
    pop bc                      ; BC = original BC
    pop hl                      ; HL = return address
    push bc                     ; Save BC again
    ld a, l
    ld (ix+0), a                ; Store low byte
    ld a, h
    ld (ix+1), a                ; Store high byte
    
    ; Increment stack pointer
    pop bc                      ; BC back to STATUS
    push bc
    inc bc
    inc bc
    inc bc
    inc bc
    inc bc
    inc bc                      ; BC points to STACK_PTR
    ld a, (bc)
    inc a
    ld (bc), a                  ; Increment stack depth
    pop bc                      ; BC back to STATUS
    
    ; Set PTR to sub-string address
    pop hl                      ; HL = sub-string address
    push bc
    inc bc                      ; BC points to PTR
    ld a, l
    ld (bc), a
    inc bc
    ld a, h
    ld (bc), a
    pop bc                      ; BC back to STATUS
    
    jp .process_loop_SSP_Update_Channel            ; Continue from sub-string
    
.goto_address_SSP_Update_Channel:
    ; Read 2-byte target address (low, high) from sound string
    ld e, (hl)                  ; Low byte
    inc hl
    ld d, (hl)                  ; High byte
    inc hl                      ; HL now past the address bytes (not used)
    ; DE now contains the target address
    
    ; Store target address to PTR
    push bc
    inc bc                      ; BC points to PTR
    ld a, e
    ld (bc), a
    inc bc
    ld a, d
    ld (bc), a
    pop bc                      ; BC back to STATUS
    
    jp .process_loop_SSP_Update_Channel            ; Continue processing in same frame
    
.handle_waiting_SSP_Update_Channel:
    ; Decrement wait counter at [BC+5]
    push bc
    inc bc
    inc bc
    inc bc
    inc bc
    inc bc                      ; BC points to WAIT_COUNT
    
    ld a, (bc)
    dec a                       ; Decrement FIRST
    ld (bc), a                  ; Store decremented value
    jr z, .wait_done_SSP_Update_Channel            ; If counter is now 0, done waiting
    
    pop bc                      ; BC back to STATUS
    pop bc                      ; Restore caller's BC
    ret
    
.wait_done_SSP_Update_Channel:
    pop bc                      ; BC back to STATUS
    ld a, SSP_STATUS_PLAYING
    ld (bc), a                  ; Resume playing
    jp .process_loop_SSP_Update_Channel            ; Continue processing immediately

.done_idle_SSP_Update_Channel:
    pop bc                      ; Restore caller's BC
    ret

;------------------------------------------------------------------------------
; SSP_Stop_SoundString - Stop a sound string channel
;------------------------------------------------------------------------------
; Input: A = channel number (0-7), or 0xFF to stop all channels
; Preserves: All registers except A
;------------------------------------------------------------------------------
SSP_Stop_SoundString:
    push bc
    push de
    push hl
    push af
    
    cp $FF
    jr z, .stop_all
    
    ; Validate channel number
    cp 8
    jr nc, .done                ; Return if A >= 8
    
    ; Calculate base address using lookup table: HL = SSP_Channel_Offsets[A * 2]
    ld e, a
    push af                     ; Save channel number
    ld d, 0
    ld hl, SSP_Channel_Offsets
    add hl, de
    add hl, de                  ; HL = SSP_Channel_Offsets + (A * 2)
    ld e, (hl)
    inc hl
    ld d, (hl)                  ; DE = channel base address
    ex de, hl                   ; HL = channel base address
    
    pop af                      ; Restore channel number (balanced push)
    xor a
    ld (hl), a                  ; Set STATUS to IDLE
    
    ; Clear stack pointer
    push hl
    ld de, 6
    add hl, de                  ; HL points to STACK_PTR
    xor a
    ld (hl), a
    pop hl
    jr .done
    
.stop_all:
    xor a
    ld (SSP_SS0_STATUS), a
    ld (SSP_SS0_STACK_PTR), a
    ld (SSP_SS1_STATUS), a
    ld (SSP_SS1_STACK_PTR), a
    ld (SSP_SS2_STATUS), a
    ld (SSP_SS2_STACK_PTR), a
    ld (SSP_SS3_STATUS), a
    ld (SSP_SS3_STACK_PTR), a
    ld (SSP_SS4_STATUS), a
    ld (SSP_SS4_STACK_PTR), a
    ld (SSP_SS5_STATUS), a
    ld (SSP_SS5_STACK_PTR), a
    ld (SSP_SS6_STATUS), a
    ld (SSP_SS6_STACK_PTR), a
    ld (SSP_SS7_STATUS), a
    ld (SSP_SS7_STACK_PTR), a
    call PSG_Stop               ; Silence all hardware channels
    call SCC_Stop               ; Silence all hardware channels

.done:
    pop af
    pop hl
    pop de
    pop bc
    ret


;------------------------------------------------------------------------------
; Convenience macros
;------------------------------------------------------------------------------
_GOTO: macro ?addr
    db SSP_CTRL_GOTO, ?addr & $FF, ?addr >> 8
    endm
_CALL: macro ?addr
    db SSP_CTRL_CALL, ?addr & $FF, ?addr >> 8
    endm
_RETURN: macro
    db SSP_CTRL_END
    endm
_FRAME: macro
    db SSP_CTRL_WAIT
    endm
_FRAMES: macro ?count
    db SSP_CTRL_WAIT | ((?count - 1) & %00111111)
    endm

PSG_CH_A_NOTE: macro ?note
    db PSG_CH_A_FINE, ?note & $FF
    db PSG_CH_A_COARSE, ?note >> 8
    endm
PSG_CH_B_NOTE: macro ?note
    db PSG_CH_B_FINE, ?note & $FF
    db PSG_CH_B_COARSE, ?note >> 8
    endm
PSG_CH_C_NOTE: macro ?note
    db PSG_CH_C_FINE, ?note & $FF
    db PSG_CH_C_COARSE, ?note >> 8
    endm
PSG_CH_A_NOTE_VOL: macro ?note, ?vol
    db PSG_CH_A_FINE, ?note & $FF
    db PSG_CH_A_COARSE, ?note >> 8
    db PSG_CH_A_VOL, ?vol
    endm
PSG_CH_B_NOTE_VOL: macro ?note, ?vol
    db PSG_CH_B_FINE, ?note & $FF
    db PSG_CH_B_COARSE, ?note >> 8
    db PSG_CH_B_VOL, ?vol
    endm
PSG_CH_C_NOTE_VOL: macro ?note, ?vol
    db PSG_CH_C_FINE, ?note & $FF
    db PSG_CH_C_COARSE, ?note >> 8
    db PSG_CH_C_VOL, ?vol
    endm

SCC_CH_1_NOTE: macro ?note
    db SSP_SCC_FREQ_1, ?note & $FF, ?note >> 8
    endm
SCC_CH_2_NOTE: macro ?note
    db SSP_SCC_FREQ_2, ?note & $FF, ?note >> 8
    endm
SCC_CH_3_NOTE: macro ?note
    db SSP_SCC_FREQ_3, ?note & $FF, ?note >> 8
    endm
SCC_CH_4_NOTE: macro ?note
    db SSP_SCC_FREQ_4, ?note & $FF, ?note >> 8
    endm    
SCC_CH_5_NOTE: macro ?note
    db SSP_SCC_FREQ_5, ?note & $FF, ?note >> 8
    endm

SCC_CH_1_VOL: macro ?vol
    db SSP_SCC_VOL_1, ?vol
    endm
SCC_CH_2_VOL: macro ?vol
    db SSP_SCC_VOL_2, ?vol
    endm
SCC_CH_3_VOL: macro ?vol
    db SSP_SCC_VOL_3, ?vol
    endm
SCC_CH_4_VOL: macro ?vol
    db SSP_SCC_VOL_4, ?vol
    endm
SCC_CH_5_VOL: macro ?vol
    db SSP_SCC_VOL_5, ?vol
    endm


SCC_CH_1_NOTE_VOL: macro ?note, ?vol
    db SSP_SCC_FREQ_1, ?note & $FF, ?note >> 8
    db SSP_SCC_VOL_1, ?vol
    endm
SCC_CH_2_NOTE_VOL: macro ?note, ?vol
    db SSP_SCC_FREQ_2, ?note & $FF, ?note >> 8
    db SSP_SCC_VOL_2, ?vol
    endm
SCC_CH_3_NOTE_VOL: macro ?note, ?vol
    db SSP_SCC_FREQ_3, ?note & $FF, ?note >> 8
    db SSP_SCC_VOL_3, ?vol
    endm
SCC_CH_4_NOTE_VOL: macro ?note, ?vol
    db SSP_SCC_FREQ_4, ?note & $FF, ?note >> 8
    db SSP_SCC_VOL_4, ?vol
    endm
SCC_CH_5_NOTE_VOL: macro ?note, ?vol
    db SSP_SCC_FREQ_5, ?note & $FF, ?note >> 8
    db SSP_SCC_VOL_5, ?vol
    endm

SCC_CH_1_WAVE: macro ?ptr
    db SSP_SCC_WAVE_1, ?ptr & $FF, ?ptr >> 8
    endm
SCC_CH_2_WAVE: macro ?ptr
    db SSP_SCC_WAVE_2, ?ptr & $FF, ?ptr >> 8
    endm
SCC_CH_3_WAVE: macro ?ptr
    db SSP_SCC_WAVE_3, ?ptr & $FF, ?ptr >> 8
    endm
SCC_CH_4_WAVE: macro ?ptr
    db SSP_SCC_WAVE_45, ?ptr & $FF, ?ptr >> 8
    endm

; SCC Auto-Morph Macros (custom speed)
SCC_CH_1_AUTO_MORPH: macro ?ptr, ?speed
    db SSP_SCC_AUTO_MORPH_1, ?ptr & $FF, ?ptr >> 8, ?speed
    endm
SCC_CH_2_AUTO_MORPH: macro ?ptr, ?speed
    db SSP_SCC_AUTO_MORPH_2, ?ptr & $FF, ?ptr >> 8, ?speed
    endm
SCC_CH_3_AUTO_MORPH: macro ?ptr, ?speed
    db SSP_SCC_AUTO_MORPH_3, ?ptr & $FF, ?ptr >> 8, ?speed
    endm
SCC_CH_4_AUTO_MORPH: macro ?ptr, ?speed
    db SSP_SCC_AUTO_MORPH_45, ?ptr & $FF, ?ptr >> 8, ?speed
    endm

; SCC Auto-Freq Macros (frequency glide)
; Target is a 12-bit period value (same format as NOTE_xx constants).
; Speed 0 stops the glide; 1-255 sets step size per frame.
SCC_CH_1_AUTO_FREQ: macro ?target, ?speed
    db SSP_SCC_AUTO_FREQ_1, ?target & $FF, ?target >> 8, ?speed
    endm
SCC_CH_2_AUTO_FREQ: macro ?target, ?speed
    db SSP_SCC_AUTO_FREQ_2, ?target & $FF, ?target >> 8, ?speed
    endm
SCC_CH_3_AUTO_FREQ: macro ?target, ?speed
    db SSP_SCC_AUTO_FREQ_3, ?target & $FF, ?target >> 8, ?speed
    endm
SCC_CH_4_AUTO_FREQ: macro ?target, ?speed
    db SSP_SCC_AUTO_FREQ_4, ?target & $FF, ?target >> 8, ?speed
    endm
SCC_CH_5_AUTO_FREQ: macro ?target, ?speed
    db SSP_SCC_AUTO_FREQ_5, ?target & $FF, ?target >> 8, ?speed
    endm

; SCC Auto-Volume Macros (custom speed)
SCC_CH_1_AUTO_VOL: macro ?target, ?speed
    db SSP_SCC_AUTO_VOL_1, ?target, ?speed
    endm
SCC_CH_2_AUTO_VOL: macro ?target, ?speed
    db SSP_SCC_AUTO_VOL_2, ?target, ?speed
    endm
SCC_CH_3_AUTO_VOL: macro ?target, ?speed
    db SSP_SCC_AUTO_VOL_3, ?target, ?speed
    endm
SCC_CH_4_AUTO_VOL: macro ?target, ?speed
    db SSP_SCC_AUTO_VOL_4, ?target, ?speed
    endm
SCC_CH_5_AUTO_VOL: macro ?target, ?speed
    db SSP_SCC_AUTO_VOL_5, ?target, ?speed
    endm

; SCC LFO Frequency Macros (depth and speed)
SCC_CH_1_LFO_FREQ: macro ?depth, ?speed
    db SSP_SCC_LFO_FREQ_1, ?depth, ?speed
    endm
SCC_CH_2_LFO_FREQ: macro ?depth, ?speed
    db SSP_SCC_LFO_FREQ_2, ?depth, ?speed
    endm
SCC_CH_3_LFO_FREQ: macro ?depth, ?speed
    db SSP_SCC_LFO_FREQ_3, ?depth, ?speed
    endm
SCC_CH_4_LFO_FREQ: macro ?depth, ?speed
    db SSP_SCC_LFO_FREQ_4, ?depth, ?speed
    endm
SCC_CH_5_LFO_FREQ: macro ?depth, ?speed
    db SSP_SCC_LFO_FREQ_5, ?depth, ?speed
    endm