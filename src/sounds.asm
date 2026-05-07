;------------------------------------------------------------------------------
; SoundString data for music and sound effects
;------------------------------------------------------------------------------
SoundString_Flap:
    db PSG_CH_C_FINE, 50
    db PSG_CH_C_COARSE, 0
    db PSG_CH_C_VOL, 10
    _FRAME                   
    db PSG_CH_C_FINE, 40
    _FRAME                   
    db PSG_CH_C_FINE, 30
    _FRAME                   
    db PSG_CH_C_FINE, 20
    _FRAME                   
    db PSG_CH_C_FINE, 10
    _FRAME                   
    db PSG_CH_C_VOL, 0
    _RETURN

SoundString_Collision:
    db PSG_MIXER, _MIX_Nnn_Ttt
    db PSG_NOISE_FREQ, 15
    PSG_CH_C_NOTE_VOL NOTE_C1, 15  ; Low rumble
    _FRAMES 4
    db PSG_MIXER, _MIX_Nnn_ttt
    db PSG_NOISE_FREQ, 13
    _FRAME
    db PSG_NOISE_FREQ, 11
    _FRAME
    db PSG_NOISE_FREQ, 9
    _FRAME
    db PSG_NOISE_FREQ, 7
    _FRAME
    db PSG_NOISE_FREQ, 5
    _FRAME
    db PSG_NOISE_FREQ, 3
    _FRAME
    db PSG_NOISE_FREQ, 1
    _FRAME
    db PSG_NOISE_FREQ, 0
    _FRAME
    db PSG_CH_C_VOL, 0              ; Silence
    _RETURN

SoundString_Score:
    db PSG_CH_C_FINE, 200           ; First note
    db PSG_CH_C_COARSE, 0
    db PSG_CH_C_VOL, 8
    db %10000010                    ; Wait 2 frames
    db PSG_CH_C_FINE, 150           ; Second note (higher)
    db PSG_CH_C_VOL, 10
    _FRAMES 4                     ; Wait 3 frames
    db PSG_CH_C_VOL, 0              ; Silence
    _RETURN

SoundString_GameStart:
    db PSG_MIXER, %10111000         ; Enable tone ABC
    PSG_CH_C_NOTE_VOL   NOTE_G5, 13
    _FRAMES 4      
    PSG_CH_C_NOTE       NOTE_E5
    _FRAMES 4
    PSG_CH_C_NOTE       NOTE_F5
    _FRAMES 4
    PSG_CH_C_NOTE       NOTE_C6
    _FRAMES 4
    
    PSG_CH_C_NOTE_VOL   NOTE_E5, 10
    _FRAMES 4
    PSG_CH_C_NOTE       NOTE_F5
    _FRAMES 4
    PSG_CH_C_NOTE       NOTE_C6
    _FRAMES 4

    PSG_CH_C_NOTE_VOL   NOTE_E5, 8
    _FRAMES 4
    PSG_CH_C_NOTE       NOTE_F5
    _FRAMES 4
    PSG_CH_C_NOTE       NOTE_C6
    _FRAMES 4

    PSG_CH_C_NOTE_VOL   NOTE_E5, 6
    _FRAMES 4
    PSG_CH_C_NOTE       NOTE_F5
    _FRAMES 4
    PSG_CH_C_NOTE       NOTE_C6
    _FRAMES 4

    PSG_CH_C_NOTE_VOL   NOTE_E5, 4
    _FRAMES 4
    PSG_CH_C_NOTE       NOTE_F5
    _FRAMES 4
    PSG_CH_C_NOTE       NOTE_C6
    _FRAMES 4

    db PSG_CH_C_VOL, 0              ; Silence
    _RETURN

SoundString_GAME_OVER:
    db PSG_MIXER, _MIX_nnn_TTT      ; Enable tone ABC
    PSG_CH_A_NOTE_VOL NOTE_E1, 14
    PSG_CH_B_NOTE_VOL NOTE_E2 + 4, 14
    PSG_CH_C_NOTE_VOL NOTE_E3 + 8, 14
    _FRAMES 6
    db PSG_CH_A_VOL, 12
    db PSG_CH_B_VOL, 12
    db PSG_CH_C_VOL, 12
    _FRAMES 6
    db PSG_CH_A_VOL, 10
    db PSG_CH_B_VOL, 10
    db PSG_CH_C_VOL, 10
    _FRAMES 6
    db PSG_CH_A_VOL, 9
    db PSG_CH_B_VOL, 9
    db PSG_CH_C_VOL, 9
    _FRAMES 6
    db PSG_CH_A_VOL, 8
    db PSG_CH_B_VOL, 8
    db PSG_CH_C_VOL, 8
    _FRAMES 6
    db PSG_CH_A_VOL, 7
    db PSG_CH_B_VOL, 7
    db PSG_CH_C_VOL, 7
    _FRAMES 6
    db PSG_CH_A_VOL, 6
    db PSG_CH_B_VOL, 6
    db PSG_CH_C_VOL, 6
    _FRAMES 6
    db PSG_CH_A_VOL, 5
    db PSG_CH_B_VOL, 5
    db PSG_CH_C_VOL, 5
    _FRAMES 6
    db PSG_CH_A_VOL, 4
    db PSG_CH_B_VOL, 4
    db PSG_CH_C_VOL, 4
    _FRAMES 3
    db PSG_CH_A_VOL, 5
    db PSG_CH_B_VOL, 5
    db PSG_CH_C_VOL, 5
    PSG_CH_C_NOTE       NOTE_E3 - 2
    _FRAMES 3
    db PSG_CH_A_VOL, 6
    db PSG_CH_B_VOL, 6
    db PSG_CH_C_VOL, 6
    PSG_CH_C_NOTE       NOTE_E3 + 2
    _FRAMES 3
    db PSG_CH_A_VOL, 7
    db PSG_CH_B_VOL, 7
    db PSG_CH_C_VOL, 7
    PSG_CH_C_NOTE       NOTE_E3 - 2
    _FRAMES 3
    db PSG_CH_A_VOL, 8
    db PSG_CH_B_VOL, 8
    db PSG_CH_C_VOL, 8
    PSG_CH_C_NOTE       NOTE_E3 + 2
    _FRAMES 3
    db PSG_CH_A_VOL, 9
    db PSG_CH_B_VOL, 9
    db PSG_CH_C_VOL, 9
    PSG_CH_C_NOTE       NOTE_E3 - 2
    _FRAMES 3
    db PSG_CH_A_VOL, 10
    db PSG_CH_B_VOL, 10
    db PSG_CH_C_VOL, 10
    PSG_CH_C_NOTE       NOTE_E3 + 2
    _FRAMES 3
    db PSG_CH_A_VOL, 11
    db PSG_CH_B_VOL, 11
    db PSG_CH_C_VOL, 11
    PSG_CH_C_NOTE       NOTE_E3 - 2
    _FRAMES 3
    db PSG_CH_A_VOL, 12
    db PSG_CH_B_VOL, 12
    db PSG_CH_C_VOL, 12
    PSG_CH_C_NOTE       NOTE_E3 + 2
    _FRAMES 3
    db PSG_CH_A_VOL, 13
    db PSG_CH_B_VOL, 13
    db PSG_CH_C_VOL, 13
    PSG_CH_C_NOTE       NOTE_E3 - 2
    _FRAMES 3
    db PSG_CH_A_VOL, 14
    db PSG_CH_B_VOL, 14
    db PSG_CH_C_VOL, 14
    PSG_CH_C_NOTE       NOTE_E3 + 2
    _FRAMES 3
    db PSG_CH_A_VOL, 15
    db PSG_CH_B_VOL, 15
    db PSG_CH_C_VOL, 15
    PSG_CH_C_NOTE       NOTE_E3 - 2
    _FRAME
    db PSG_CH_A_VOL, 0
    db PSG_CH_B_VOL, 0
    db PSG_CH_C_VOL, 0
    _RETURN

