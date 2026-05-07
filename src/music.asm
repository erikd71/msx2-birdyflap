;------------------------------------------------------------------------------
; Music data
;
; Note durations:
; whole note         96 frames
; half note          48 frames
; 4th note           24 frames
; 8th note           12 frames
; 16th note           6 frames
; 16th note triplet   4 frames
; 32nd note           3 frames
; 32nd note triplet   2 frames
; 64th note triplet   1 frame
;------------------------------------------------------------------------------

;==============================================================================
; Main Music Arrangement
;==============================================================================
SoundString_PSG_A_Music:  
    ; intro
    _CALL SoundString_SNARE_8
    _FRAMES 4
    _CALL SoundString_SNARE_8
    _FRAMES 4
    _CALL SoundString_SNARE_8
    _CALL SoundString_SNARE_4
    _CALL SoundString_SNARE_8
    _CALL SoundString_HIHAT_4
.loop_PSG_A_Music:
    _CALL SoundString_PSG_A_DrumLoop_8_bars
    _CALL SoundString_PSG_A_DrumLoop_8_bars
    _CALL SoundString_PSG_A_DrumLoop_8_bars
    _CALL SoundString_PSG_A_DrumLoop_8_bars2
    _GOTO .loop_PSG_A_Music

SoundString_PSG_B_Music:
    ; intro
    _FRAMES 48
.loop_PSG_B_Music:
    _CALL SoundString_PSG_B_Theme1_4bars
    _CALL SoundString_PSG_B_Theme1_4bars
    _CALL SoundString_PSG_B_Theme1_4bars
    _CALL SoundString_PSG_B_Theme1_4bars

    _CALL SoundString_PSG_B_Theme2_8bars
    _GOTO .loop_PSG_B_Music


SCC_1_SIMMONS_DRUM: macro ?wave, ?note, ?vol, ?speed
    SCC_CH_1_WAVE           ?wave
    SCC_CH_1_NOTE_VOL       ?note, ?vol
    SCC_CH_1_AUTO_FREQ      NOTE_A0, ?speed     ; bend down to the lowest note (it will never reach it before the next hit, so 'just go down')
    endm


SoundString_SCC_0_Music: ; Bass
    ; intro
    SCC_1_SIMMONS_DRUM      WAVE_TRI, NOTE_C5, 1, 64
    _FRAMES 12
    SCC_1_SIMMONS_DRUM      WAVE_TRI, NOTE_G4, 1, 64
    _FRAMES 12
    SCC_1_SIMMONS_DRUM      WAVE_TRI, NOTE_D4, 1, 64
    _FRAMES 8
    SCC_1_SIMMONS_DRUM      WAVE_TRI, NOTE_D4, 3, 64
    _FRAMES 4
    SCC_1_SIMMONS_DRUM      WAVE_TRI, NOTE_A3, 5, 64
    _FRAMES 12
.loop_SCC_0_Music:
    _CALL SoundString_SCC_0_Theme1_4bars
    _CALL SoundString_SCC_0_Theme1_4bars
    _CALL SoundString_SCC_0_Theme1_4bars
    _CALL SoundString_SCC_0_Theme1_4bars

    _CALL SoundString_SCC_0_Theme2_8bars
    _GOTO .loop_SCC_0_Music

SoundString_SCC_1_Music: ; Chords (SCC channels 2-5 or 3-5 if channel 2 is used for melodies)
    ; intro
    db SSP_SCC_VOL_2, 0
    db SSP_SCC_VOL_3, 0
    db SSP_SCC_VOL_4, 0
    db SSP_SCC_VOL_5, 0
    SCC_CH_2_LFO_FREQ 2, 1   
    SCC_CH_3_LFO_FREQ 2, 1   
    SCC_CH_4_LFO_FREQ 2, 1   
    SCC_CH_5_LFO_FREQ 2, 1   
    _FRAMES 48
.loop_SCC_1_Music: ; Chords
    _CALL SoundString_SCC_1_Theme1_8bars
    _CALL SoundString_SCC_1_Theme1_8bars

    db SSP_SCC_VOL_2, 0
    _CALL SoundString_SCC_1_Theme2_8bars
    _GOTO .loop_SCC_1_Music

SoundString_SCC_2_Music: ; Melody (SCC channel 2)
    ; intro
    _FRAMES 48
.loop_SCC_2_Music:
    _CALL SoundString_4bars ; rest for 4 bars (during Theme1 where there's no melody)
    _CALL SoundString_4bars ; (again)
    _CALL SoundString_4bars ; (again)

    _FRAMES 48
    _FRAMES 48 ;
    _FRAMES 48
    _FRAMES 48 ;
    _FRAMES 48
    _FRAMES 48 ;
    _FRAMES 48

    _FRAMES 4
     ; intro melody notes, overriding SCC channel 1 settings. Last bar here
    SCC_CH_2_LFO_FREQ       4, 1
    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_G4, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 1
    SCC_CH_2_AUTO_VOL       4, 1
    _FRAMES 24
    _FRAMES 10
    SCC_CH_2_LFO_FREQ       4, 1
    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_G5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 1
    SCC_CH_2_AUTO_VOL       4, 1
    _FRAMES 10

    _CALL SoundString_SCC_2_Theme2_8bars
    _GOTO .loop_SCC_2_Music

;======================================================================
; Music sequences
;======================================================================
SoundString_Drums_K_H_S_H:
    _CALL SoundString_KICK_4
    _FRAMES 8
    _CALL SoundString_HIHAT_4
    _FRAMES 8
    _CALL SoundString_SNARE_8
    _FRAMES 4
    _CALL SoundString_HIHAT_4
    _FRAMES 8
    _RETURN

SoundString_Drums_K_H_S_O:
    _CALL SoundString_KICK_4
    _FRAMES 8
    _CALL SoundString_HIHAT_4
    _FRAMES 8
    _CALL SoundString_SNARE_8
    _FRAMES 4
    _CALL SoundString_OPEN_HIHAT
    _FRAMES 8
    _RETURN

SoundString_Drums_K_H_S_K:
    _CALL SoundString_KICK_4
    _FRAMES 8
    _CALL SoundString_HIHAT_4
    _FRAMES 8
    _CALL SoundString_SNARE_8
    _FRAMES 4
    _CALL SoundString_KICK_4
    _FRAMES 8
    _RETURN

SoundString_Drums_K_H_T_KS:
    _CALL SoundString_KICK_4
    _FRAMES 8
    _CALL SoundString_HIHAT_4
    _FRAMES 8
    _CALL SoundString_TOM_8
    _FRAMES 4
    _CALL SoundString_KICK_4
    _FRAMES 4
    _CALL SoundString_SNARE_4
    _RETURN

SoundString_Drums_K_O_S_O:
    _CALL SoundString_KICK_4
    _FRAMES 8
    _CALL SoundString_OPEN_HIHAT
    _FRAMES 8
    _CALL SoundString_SNARE_8
    _FRAMES 4
    _CALL SoundString_OPEN_HIHAT
    _FRAMES 8
    _RETURN

SoundString_Drums_K_HH_S_HH:
    _CALL SoundString_KICK_4
    _FRAMES 8
    _CALL SoundString_HIHAT_4
    _FRAMES 2
    _CALL SoundString_HIHAT_4
    _FRAMES 2
    _CALL SoundString_SNARE_8
    _FRAMES 4
    _CALL SoundString_HIHAT_4
    _FRAMES 2
    _CALL SoundString_HIHAT_4
    _FRAMES 2
    _RETURN

SoundString_Drums_K_H_Tl_KS:
    _CALL SoundString_KICK_4
    _FRAMES 8
    _CALL SoundString_HIHAT_4
    _FRAMES 8
    _CALL SoundString_TOM_L_8
    _FRAMES 4
    _CALL SoundString_KICK_4
    _FRAMES 4
    _CALL SoundString_SNARE_4
    _RETURN

SoundString_Drums_FILL1:
    _CALL SoundString_SNARE_4
    _FRAMES 2
    _CALL SoundString_SNARE_4
    _FRAMES 2
    _CALL SoundString_OPEN_HIHAT
    _FRAMES 8
    _CALL SoundString_SNARE_8
    _FRAMES 4
    _CALL SoundString_SNARE_8
    _CALL SoundString_SNARE_4 
    _RETURN

SoundString_Drums_FILL2:
    _CALL SoundString_SNARE_4
    _CALL SoundString_SNARE_4
    _CALL SoundString_SNARE_4 ; 12

    _CALL SoundString_SNARE_4
    _FRAMES 2
    _CALL SoundString_SNARE_4
    _FRAMES 2                 ; 12

    _CALL SoundString_TOM_8
    _CALL SoundString_TOM_8
    _CALL SoundString_TOM_L_8 ; 24 (fill of 3 8th triplets)

    _RETURN

SoundString_PSG_A_DrumLoop_8_bars:
    ; ------------------------------- BAR 1
    _CALL SoundString_Drums_K_H_S_H
    _CALL SoundString_Drums_K_H_S_K
    ; ------------------------------- BAR 2
    _CALL SoundString_Drums_K_H_S_H
    _CALL SoundString_Drums_K_H_T_KS
    ; ------------------------------- BAR 3
    _CALL SoundString_Drums_K_H_S_H
    _CALL SoundString_Drums_K_H_S_K
    ; ------------------------------- BAR 4
    _CALL SoundString_Drums_K_H_S_H
    _CALL SoundString_Drums_K_O_S_O
    ; ------------------------------- BAR 5
    _CALL SoundString_Drums_K_H_S_H
    _CALL SoundString_Drums_K_H_S_K
    ; ------------------------------- BAR 6
    _CALL SoundString_Drums_K_H_S_H
    _CALL SoundString_Drums_K_H_Tl_KS
    ; ------------------------------- BAR 7
    _CALL SoundString_Drums_K_H_S_H
    _CALL SoundString_Drums_K_H_S_K
    ; ------------------------------- BAR 8
    _CALL SoundString_Drums_K_H_S_O
    _CALL SoundString_Drums_FILL1
    _RETURN

SoundString_PSG_A_DrumLoop_8_bars2:
    ; ------------------------------- BAR 1
    _CALL SoundString_Drums_K_H_S_H
    _CALL SoundString_Drums_K_H_S_K
    ; ------------------------------- BAR 2
    _CALL SoundString_Drums_K_H_S_H
    _CALL SoundString_Drums_K_H_T_KS
    ; ------------------------------- BAR 3
    _CALL SoundString_Drums_K_H_S_H
    _CALL SoundString_Drums_K_H_S_K
    ; ------------------------------- BAR 4
    _CALL SoundString_Drums_K_H_S_H
    _CALL SoundString_Drums_K_O_S_O
    ; ------------------------------- BAR 5
    _CALL SoundString_Drums_K_H_S_H
    _CALL SoundString_Drums_K_H_S_K
    ; ------------------------------- BAR 6
    _CALL SoundString_Drums_K_H_S_H
    _CALL SoundString_Drums_K_H_Tl_KS
    ; ------------------------------- BAR 7
    _CALL SoundString_Drums_K_H_S_H
    _CALL SoundString_Drums_K_HH_S_HH
    ; ------------------------------- BAR 8
    _CALL SoundString_Drums_K_H_S_O
    _CALL SoundString_Drums_FILL2
    _RETURN



SoundString_PSG_B_Theme1_4bars:
    _CALL SoundString_CH_B_Bass_G1
    _CALL SoundString_CH_B_BbM7
    _CALL SoundString_CH_B_Bass_G1
    _CALL SoundString_CH_B_BbM7
    ; ------------------------------
    _CALL SoundString_CH_B_Bass_G1
    _CALL SoundString_CH_B_Bb6
    _CALL SoundString_CH_B_Bass_G1
    _CALL SoundString_CH_B_Bb6
    ; ==============================
    _CALL SoundString_CH_B_Bass_G1
    _CALL SoundString_CH_B_Gm7
    _CALL SoundString_CH_B_Bass_G1
    _CALL SoundString_CH_B_Gm7
    ; ------------------------------
    _CALL SoundString_CH_B_Bass_G1
    _CALL SoundString_CH_B_Gm6
    
    PSG_CH_B_NOTE_VOL   NOTE_As1, 12
    _FRAMES 6
    PSG_CH_B_NOTE_VOL   NOTE_C2,  11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_B1,  11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_As1, 11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_A1,  11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_Gs1, 11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_G1,  11
    _FRAME
    _CALL SoundString_CH_B_Gm6
    ; ==============================
    _CALL SoundString_CH_B_Bass_G1
    _CALL SoundString_CH_B_BbM7
    _CALL SoundString_CH_B_Bass_G1
    _CALL SoundString_CH_B_BbM7
    ; ------------------------------
    _CALL SoundString_CH_B_Bass_G1
    _CALL SoundString_CH_B_Bb6
    _CALL SoundString_CH_B_Bass_G1
    _CALL SoundString_CH_B_Bb6
    ; ==============================
    _CALL SoundString_CH_B_Bass_G1
    _CALL SoundString_CH_B_Gm7
    _CALL SoundString_CH_B_Bass_G1
    _CALL SoundString_CH_B_Gm7
    ; ------------------------------
    _CALL SoundString_CH_B_Bass_G1
    
    PSG_CH_B_NOTE_VOL   NOTE_G1,  12
    _FRAMES 6  ; TODO: slide up to G2 in 6 frames
    PSG_CH_B_NOTE_VOL   NOTE_A1,  10
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_B1,  8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_Cs2,  8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_Ds2,  8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_F2,  8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_Fs2,  8
    _FRAME
    ; ------------------------------
    PSG_CH_B_NOTE_VOL   NOTE_G2,  9
    _FRAMES 4
    PSG_CH_B_NOTE_VOL   NOTE_Gs2, 10
    _FRAMES 4
    PSG_CH_B_NOTE_VOL   NOTE_G2,  11
    _FRAMES 4
    ; ------------------------------
    PSG_CH_B_NOTE_VOL NOTE_Gs2, 9
    _FRAMES 4 ; slide down from here for 8 frames: 
    PSG_CH_B_NOTE NOTE_G3
    _FRAME
    PSG_CH_B_NOTE NOTE_Fs3
    _FRAME
    PSG_CH_B_NOTE NOTE_F3
    _FRAME
    PSG_CH_B_NOTE NOTE_D3
    _FRAME
    PSG_CH_B_NOTE NOTE_A3
    _FRAME
    PSG_CH_B_NOTE NOTE_E2
    _FRAME
    PSG_CH_B_NOTE NOTE_G2
    _FRAME
    PSG_CH_B_NOTE NOTE_D2
    _FRAME
    _RETURN

SoundString_PSG_B_Theme2_8bars:
    db PSG_CH_B_VOL, 9
    ;------------------------------- BAR 1 (Cm)
    _CALL SoundString_PSG_B_Cm_Arp
    _CALL SoundString_PSG_B_Cm_Arp
    ;------------------------------- BAR 2 (G7sus4, G7)
    _CALL SoundString_PSG_B_G7sus4_Arp
    _CALL SoundString_PSG_B_G7_Arp
    ;------------------------------- BAR 3 (Bm - dim)
    _CALL SoundString_PSG_B_Bm_Arp
    _CALL SoundString_PSG_B_Bm_Arp2
    ;------------------------------- BAR 4 (F)
    _CALL SoundString_PSG_B_F_Arp
    _CALL SoundString_PSG_B_F_Arp
    ;------------------------------- BAR 5 (Fm)
    _CALL SoundString_PSG_B_Fm_Arp
    _CALL SoundString_PSG_B_Fm_Arp
    ;------------------------------- BAR 6 (Cm)
    _CALL SoundString_PSG_B_Cm_Arp
    _CALL SoundString_PSG_B_Cm_Arp
    ;------------------------------- BAR 7 (G7sus4, G7)
    _CALL SoundString_PSG_B_G7sus4_Arp
    _CALL SoundString_PSG_B_G7_Arp
    ;------------------------------- BAR 8 (Cm)
    db PSG_CH_B_VOL, 10
    _CALL SoundString_PSG_B_Cm_Arp
    _CALL SoundString_PSG_B_C_Arp
    _RETURN

SoundString_SCC_0_Theme1_4bars:
    _CALL SoundString_SCC_0_Theme1_1beat
    _CALL SoundString_SCC_0_Theme1_1beat
    _CALL SoundString_SCC_0_Theme1_1beat
    _CALL SoundString_SCC_0_Theme1_1beat
    _CALL SoundString_SCC_0_Theme1_1beat
    _CALL SoundString_SCC_0_Theme1_1beat
    _CALL SoundString_SCC_0_Theme1_1beat
    _CALL SoundString_SCC_0_Theme1_1beat
    _CALL SoundString_SCC_0_Theme1_1beat
    _CALL SoundString_SCC_0_Theme1_1beat
    _CALL SoundString_SCC_0_Theme1_1beat
    _CALL SoundString_SCC_0_Theme1_1beat
    _CALL SoundString_SCC_0_Theme1_1beat
    _CALL SoundString_SCC_0_Theme1_1beat
    _CALL SoundString_SCC_0_Theme1_1beat
    _CALL SoundString_SCC_0_Theme1_1beat
    _RETURN

SoundString_SCC_0_Theme1_1beat:
    SCC_CH_1_WAVE           WAVE_SINSAW2
    SCC_CH_1_NOTE_VOL       NOTE_G1, 5  ; Play G1 at volume 5 (this stops any ongoing auto-volume from previous loop)
    SCC_CH_1_AUTO_VOL       9, 1        ; Set up auto-volume to fade up to 9 with 2 frames per step
    _FRAMES 12
    SCC_CH_1_WAVE           WAVE_SINSAW2
    SCC_CH_1_NOTE_VOL       NOTE_G2, 7  ; Play G2 at volume 7 (this stops any ongoing auto-volume)
    SCC_CH_1_AUTO_VOL       15, 0       ; Set up auto-volume to fade up to 15 with 1 frame per step (note: slightly different from old version)
    _FRAMES 12
    _RETURN

SoundString_SCC_0_Theme2_8bars:
    _CALL SoundString_SCC_0_Theme2_C1
    _CALL SoundString_SCC_0_Theme2_C1
    _CALL SoundString_SCC_0_Theme2_C1
    _CALL SoundString_SCC_0_Theme2_C1
    ;----------------------------------
    _CALL SoundString_SCC_0_Theme2_C1
    _CALL SoundString_SCC_0_Theme2_C1
    _CALL SoundString_SCC_0_Theme2_C1
    _CALL SoundString_SCC_0_Theme2_C1
    ;---------------------------------------------- 1
    _CALL SoundString_SCC_0_Theme2_G1
    _CALL SoundString_SCC_0_Theme2_G1
    _CALL SoundString_SCC_0_Theme2_G1
    _CALL SoundString_SCC_0_Theme2_G1
    ;----------------------------------
    _CALL SoundString_SCC_0_Theme2_G1
    _CALL SoundString_SCC_0_Theme2_G1
    _CALL SoundString_SCC_0_Theme2_G1
    _CALL SoundString_SCC_0_Theme2_G1
    ;---------------------------------------------- 2
    _CALL SoundString_SCC_0_Theme2_Fs1
    _CALL SoundString_SCC_0_Theme2_Fs1
    _CALL SoundString_SCC_0_Theme2_Fs1
    _CALL SoundString_SCC_0_Theme2_Fs1
    ;----------------------------------
    _CALL SoundString_SCC_0_Theme2_Fs1
    _CALL SoundString_SCC_0_Theme2_Fs1
    _CALL SoundString_SCC_0_Theme2_Fs1
    _CALL SoundString_SCC_0_Theme2_Fs1
    ;---------------------------------------------- 3
    _CALL SoundString_SCC_0_Theme2_F1
    _CALL SoundString_SCC_0_Theme2_F1
    _CALL SoundString_SCC_0_Theme2_F1
    _CALL SoundString_SCC_0_Theme2_F1
    ;----------------------------------
    _CALL SoundString_SCC_0_Theme2_F1
    _CALL SoundString_SCC_0_Theme2_F1
    _CALL SoundString_SCC_0_Theme2_F1
    _CALL SoundString_SCC_0_Theme2_F1
    ;---------------------------------------------- 4
    _CALL SoundString_SCC_0_Theme2_F1
    _CALL SoundString_SCC_0_Theme2_F1
    _CALL SoundString_SCC_0_Theme2_F1
    _CALL SoundString_SCC_0_Theme2_F1
    ;----------------------------------
    _CALL SoundString_SCC_0_Theme2_F1
    _CALL SoundString_SCC_0_Theme2_F1
    _CALL SoundString_SCC_0_Theme2_F1
    _CALL SoundString_SCC_0_Theme2_F1
    ;---------------------------------------------- 5
    _CALL SoundString_SCC_0_Theme2_C1
    _CALL SoundString_SCC_0_Theme2_C1
    _CALL SoundString_SCC_0_Theme2_C1
    _CALL SoundString_SCC_0_Theme2_C1
    ;----------------------------------
    _CALL SoundString_SCC_0_Theme2_C1
    _CALL SoundString_SCC_0_Theme2_C1
    _CALL SoundString_SCC_0_Theme2_C1
    _CALL SoundString_SCC_0_Theme2_C1
    ;---------------------------------------------- 6
    _CALL SoundString_SCC_0_Theme2_G1
    _CALL SoundString_SCC_0_Theme2_G1
    _CALL SoundString_SCC_0_Theme2_G1
    _CALL SoundString_SCC_0_Theme2_G1
    ;----------------------------------
    _CALL SoundString_SCC_0_Theme2_G1
    _CALL SoundString_SCC_0_Theme2_G1
    _CALL SoundString_SCC_0_Theme2_G1
    _CALL SoundString_SCC_0_Theme2_G1
    ;---------------------------------------------- 7
    _CALL SoundString_SCC_0_Theme2_C1
    _CALL SoundString_SCC_0_Theme2_C1
    _CALL SoundString_SCC_0_Theme2_C1
    _CALL SoundString_SCC_0_Theme2_G1
    ;----------------------------------
    SCC_CH_1_WAVE           WAVE_SINSAW2
    SCC_CH_1_NOTE_VOL       NOTE_C1, 13
    SCC_CH_1_AUTO_VOL       15, 16
    SCC_CH_1_AUTO_MORPH     WAVE_SINSIN2, 1
    _FRAMES 48
    SCC_CH_1_LFO_FREQ       8, 1
    _FRAMES 48
    ;---------------------------------------------- 8
     _RETURN

SoundString_SCC_1_Theme1_8bars:
    SCC_CH_2_WAVE           WAVE_THINNED_SAW
    SCC_CH_3_WAVE           WAVE_THINNED_SAW
    SCC_CH_4_WAVE           WAVE_THINNED_SAW
    SCC_CH_2_NOTE_VOL       NOTE_G3, 5
    SCC_CH_3_NOTE_VOL       NOTE_As3, 5
    SCC_CH_4_NOTE_VOL       NOTE_D4, 5
    SCC_CH_5_NOTE_VOL       NOTE_F4, 5
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------
    SCC_CH_2_WAVE           WAVE_THINNED_SAW
    SCC_CH_3_WAVE           WAVE_THINNED_SAW
    SCC_CH_4_WAVE           WAVE_THINNED_SAW
    SCC_CH_2_NOTE_VOL       NOTE_G3, 5
    SCC_CH_3_NOTE_VOL       NOTE_As3, 5
    SCC_CH_4_NOTE_VOL       NOTE_D4, 5
    SCC_CH_5_NOTE_VOL       NOTE_E4, 5
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------
    SCC_CH_2_WAVE           WAVE_THINNED_SAW
    SCC_CH_3_WAVE           WAVE_THINNED_SAW
    SCC_CH_4_WAVE           WAVE_THINNED_SAW
    SCC_CH_2_NOTE_VOL       NOTE_G3, 5
    SCC_CH_3_NOTE_VOL       NOTE_As3, 5
    SCC_CH_4_NOTE_VOL       NOTE_D4, 5
    SCC_CH_5_NOTE_VOL       NOTE_F4, 5
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------
    SCC_CH_2_WAVE           WAVE_THINNED_SAW
    SCC_CH_3_WAVE           WAVE_THINNED_SAW
    SCC_CH_4_WAVE           WAVE_THINNED_SAW
    SCC_CH_2_NOTE_VOL       NOTE_G3, 5
    SCC_CH_3_NOTE_VOL       NOTE_As3, 5
    SCC_CH_4_NOTE_VOL       NOTE_D4, 5
    SCC_CH_5_NOTE_VOL       NOTE_Fs4, 5
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW2, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW2, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW2, 1
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------
    SCC_CH_2_WAVE           WAVE_THINNED_SIN
    SCC_CH_3_WAVE           WAVE_THINNED_SIN
    SCC_CH_4_WAVE           WAVE_THINNED_SIN
    SCC_CH_2_NOTE_VOL       NOTE_G3, 5
    SCC_CH_3_NOTE_VOL       NOTE_As4, 5
    SCC_CH_4_NOTE_VOL       NOTE_D4, 5
    SCC_CH_5_NOTE_VOL       NOTE_F4, 5
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------
    SCC_CH_2_WAVE           WAVE_THINNED_SIN
    SCC_CH_3_WAVE           WAVE_THINNED_SIN
    SCC_CH_4_WAVE           WAVE_THINNED_SIN
    SCC_CH_2_NOTE_VOL       NOTE_As3, 5
    SCC_CH_3_NOTE_VOL       NOTE_As4, 5
    SCC_CH_4_NOTE_VOL       NOTE_D4, 5
    SCC_CH_5_NOTE_VOL       NOTE_E4, 5
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------
    SCC_CH_2_WAVE           WAVE_THINNED_SIN
    SCC_CH_3_WAVE           WAVE_THINNED_SIN
    SCC_CH_4_WAVE           WAVE_THINNED_SIN
    SCC_CH_2_NOTE_VOL       NOTE_G3, 5
    SCC_CH_3_NOTE_VOL       NOTE_As4, 5
    SCC_CH_4_NOTE_VOL       NOTE_D4, 5
    SCC_CH_5_NOTE_VOL       NOTE_F4, 5
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------
    SCC_CH_2_WAVE           WAVE_THINNED_SIN
    SCC_CH_3_WAVE           WAVE_THINNED_SIN
    SCC_CH_4_WAVE           WAVE_THINNED_SIN
    SCC_CH_2_NOTE_VOL       NOTE_A4, 5
    SCC_CH_3_NOTE_VOL       NOTE_As4, 5
    SCC_CH_4_NOTE_VOL       NOTE_D4, 5
    SCC_CH_5_NOTE_VOL       NOTE_Fs4, 5
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW2, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW2, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW2, 1
    _FRAMES 48
    _FRAMES 48
    _RETURN

SoundString_SCC_1_Theme2_8bars:
    ; ------------------------------ 1
    SCC_CH_3_WAVE           WAVE_TRI
    SCC_CH_4_WAVE           WAVE_TRI
    SCC_CH_3_NOTE_VOL       NOTE_Ds4, 8
    SCC_CH_4_NOTE_VOL       NOTE_G4, 8
    SCC_CH_5_NOTE_VOL       NOTE_C4, 8
    SCC_CH_3_AUTO_MORPH     WAVE_SAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SAW, 1
    SCC_CH_3_AUTO_VOL       4, 4
    SCC_CH_4_AUTO_VOL       4, 4
    SCC_CH_5_AUTO_VOL       4, 4
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------ 2
    SCC_CH_3_WAVE           WAVE_TRI
    SCC_CH_4_WAVE           WAVE_TRI
    SCC_CH_3_NOTE_VOL       NOTE_D4, 5
    SCC_CH_4_NOTE_VOL       NOTE_F4, 5
    SCC_CH_5_NOTE_VOL       NOTE_C4, 5
    SCC_CH_3_AUTO_MORPH     WAVE_SAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SAW, 1
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------
    SCC_CH_3_NOTE_VOL       NOTE_D4, 4
    SCC_CH_4_NOTE_VOL       NOTE_F4, 4
    SCC_CH_5_NOTE_VOL       NOTE_B3, 4
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------ 3
    SCC_CH_3_WAVE           WAVE_TRI
    SCC_CH_4_WAVE           WAVE_TRI
    SCC_CH_3_NOTE_VOL       NOTE_Cs4, 5
    SCC_CH_4_NOTE_VOL       NOTE_F4, 5
    SCC_CH_5_NOTE_VOL       NOTE_B3, 5
    SCC_CH_3_AUTO_MORPH     WAVE_SAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SAW, 1
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------
    SCC_CH_3_NOTE_VOL       NOTE_Cs4, 4
    SCC_CH_4_NOTE_VOL       NOTE_F4, 4
    SCC_CH_5_NOTE_VOL       NOTE_As3, 4
    _FRAMES 48
    SCC_CH_3_NOTE_VOL       NOTE_Cs4, 4
    SCC_CH_4_NOTE_VOL       NOTE_E4, 4
    SCC_CH_5_NOTE_VOL       NOTE_As3, 4
    _FRAMES 48
    ; ------------------------------ 4  (F)
    SCC_CH_3_WAVE           WAVE_TRI
    SCC_CH_4_WAVE           WAVE_TRI
    SCC_CH_3_NOTE_VOL       NOTE_C4, 4
    SCC_CH_4_NOTE_VOL       NOTE_F4, 4
    SCC_CH_5_NOTE_VOL       NOTE_A3, 4
    SCC_CH_3_AUTO_MORPH     WAVE_SAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SAW, 1
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------ 
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------ 5 (Fm)
    SCC_CH_3_WAVE           WAVE_TRI
    SCC_CH_4_WAVE           WAVE_TRI
    SCC_CH_3_NOTE_VOL       NOTE_C4, 4
    SCC_CH_4_NOTE_VOL       NOTE_F4, 4
    SCC_CH_5_NOTE_VOL       NOTE_Ab3, 4
    SCC_CH_3_AUTO_MORPH     WAVE_SAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SAW, 1
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------ 
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------ 5 (Cm)
    SCC_CH_3_WAVE           WAVE_TRI
    SCC_CH_4_WAVE           WAVE_TRI
    SCC_CH_3_NOTE_VOL       NOTE_C4, 4
    SCC_CH_4_NOTE_VOL       NOTE_G4, 4
    SCC_CH_5_NOTE_VOL       NOTE_Eb3, 4
    SCC_CH_3_AUTO_MORPH     WAVE_SAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SAW, 1
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------ 
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------ 6 (G7)
    SCC_CH_3_WAVE           WAVE_TRI
    SCC_CH_4_WAVE           WAVE_TRI
    SCC_CH_3_NOTE_VOL       NOTE_D4, 4
    SCC_CH_4_NOTE_VOL       NOTE_F4, 4
    SCC_CH_5_NOTE_VOL       NOTE_B3, 4
    SCC_CH_3_AUTO_MORPH     WAVE_SAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SAW, 1
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------ 
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------ 7 (Cm)
    SCC_CH_3_WAVE           WAVE_THINNED_SAW
    SCC_CH_4_WAVE           WAVE_THINNED_SAW
    SCC_CH_3_NOTE_VOL       NOTE_C4, 7
    SCC_CH_4_NOTE_VOL       NOTE_Eb3, 7
    SCC_CH_5_NOTE_VOL       NOTE_G3, 7
    SCC_CH_3_AUTO_VOL       2, 4
    SCC_CH_4_AUTO_VOL       2, 4
    SCC_CH_5_AUTO_VOL       2, 4
    _FRAMES 24
    SCC_CH_3_NOTE_VOL       NOTE_B3, 7
    SCC_CH_4_NOTE_VOL       NOTE_F3, 7
    SCC_CH_5_NOTE_VOL       NOTE_D3, 7
    SCC_CH_3_AUTO_VOL       2, 4
    SCC_CH_4_AUTO_VOL       2, 4
    SCC_CH_5_AUTO_VOL       2, 4
    _FRAMES 24
    SCC_CH_3_NOTE_VOL       NOTE_C4, 7
    SCC_CH_4_NOTE_VOL       NOTE_Eb3, 7
    SCC_CH_5_NOTE_VOL       NOTE_G3, 7
    SCC_CH_3_AUTO_VOL       2, 4
    SCC_CH_4_AUTO_VOL       2, 4
    SCC_CH_5_AUTO_VOL       2, 4
    _FRAMES 24
    SCC_CH_3_NOTE_VOL       NOTE_B3, 7
    SCC_CH_4_NOTE_VOL       NOTE_F3, 7
    SCC_CH_5_NOTE_VOL       NOTE_D3, 7
    SCC_CH_3_AUTO_VOL       2, 4
    SCC_CH_4_AUTO_VOL       2, 4
    SCC_CH_5_AUTO_VOL       2, 4
    _FRAMES 24

    SCC_CH_3_NOTE_VOL       NOTE_C4, 7
    SCC_CH_4_NOTE_VOL       NOTE_E3, 7
    SCC_CH_5_NOTE_VOL       NOTE_G3, 7
    SCC_CH_3_AUTO_VOL       3, 4
    SCC_CH_4_AUTO_VOL       3, 4
    SCC_CH_5_AUTO_VOL       3, 4
    _FRAMES 48
    _FRAMES 48

    ; ------------------------------
    _RETURN

SoundString_SCC_2_Theme2_8bars:
    SCC_CH_2_LFO_FREQ       6, 2
    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_G5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------
    _FRAMES 48
    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_Gs5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 48
    ; ------------------------------ 1
    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_G5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------
    _FRAMES 48
    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_Gs5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 48
    ; ------------------------------ 2
    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_G5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------
    _FRAMES 48
    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_Gs5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 48
    ; ------------------------------ 3
    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_G5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------
    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_F5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------ 4
    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_F5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 48
    _FRAMES 48
    _FRAMES 48
    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_G5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 32
    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_F5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 16

    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_C6, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 48
    _FRAMES 48
    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_Eb5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 48
    _FRAMES 48

    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_Eb5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 48
    _FRAMES 48
    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_D5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 48
    _FRAMES 48

    SCC_CH_2_WAVE           WAVE_SIN
    SCC_CH_2_NOTE_VOL       NOTE_C5, 11
    SCC_CH_2_AUTO_MORPH     Waveform_Organ, 2
    SCC_CH_2_AUTO_VOL       4, 0
    _FRAMES 48
    _FRAMES 48
    _FRAMES 48
    _FRAMES 48
    ; ------------------------------ 4
    _RETURN

SoundString_SCC_0_Theme2_C1:
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_C1, 5
    SCC_CH_1_AUTO_VOL       9, 1
    _FRAMES 12
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_C2, 7
    SCC_CH_1_AUTO_VOL       15, 0
    _FRAMES 12
    _RETURN

SoundString_SCC_0_Theme2_C2:
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_C2, 5
    SCC_CH_1_AUTO_VOL       9, 1
    _FRAMES 12
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_C3, 7
    SCC_CH_1_AUTO_VOL       15, 0
    _FRAMES 12
    _RETURN


SoundString_SCC_0_Theme2_B0:
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_B1, 5
    SCC_CH_1_AUTO_VOL       9, 1
    _FRAMES 12
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_B2, 7
    SCC_CH_1_AUTO_VOL       15, 0
    _FRAMES 12
    _RETURN

SoundString_SCC_0_Theme2_As0:
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_As1, 5
    SCC_CH_1_AUTO_VOL       9, 1
    _FRAMES 12
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_As2, 7
    SCC_CH_1_AUTO_VOL       15, 0
    _FRAMES 12
    _RETURN

SoundString_SCC_0_Theme2_A0:
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_A1, 5
    SCC_CH_1_AUTO_VOL       9, 1
    _FRAMES 12
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_A2, 7
    SCC_CH_1_AUTO_VOL       15, 0
    _FRAMES 12
    _RETURN

SoundString_SCC_0_Theme2_G1:
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_G1, 5
    SCC_CH_1_AUTO_VOL       9, 1
    _FRAMES 12
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_G2, 7
    SCC_CH_1_AUTO_VOL       15, 0
    _FRAMES 12
    _RETURN

SoundString_SCC_0_Theme2_Fs1:
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_Fs1, 5
    SCC_CH_1_AUTO_VOL       9, 1
    _FRAMES 12
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_Fs2, 7
    SCC_CH_1_AUTO_VOL       15, 0
    _FRAMES 12
    _RETURN

SoundString_SCC_0_Theme2_F1:
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_F1, 5
    SCC_CH_1_AUTO_VOL       9, 1
    _FRAMES 12
    SCC_CH_1_WAVE           WAVE_SINSAW
    SCC_CH_1_NOTE_VOL       NOTE_F2, 7
    SCC_CH_1_AUTO_VOL       15, 0
    _FRAMES 12
    _RETURN

;------------------------------------------------------------------------------
; PSG Drum sounds
;------------------------------------------------------------------------------
; SoundString_KICK_4:                 
;     db SSP_PPI_CLICK
;     db PSG_MIXER, _MIX_nnn_TTT      ; Enable tone ABC
;     PSG_CH_A_NOTE_VOL NOTE_C1, 15
;     _FRAME
;      PSG_CH_A_NOTE_VOL NOTE_B1, 12
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_Bb1, 11
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_A1, 9
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_Ab1, 0
;     _RETURN


SoundString_KICK_4:
    db SSP_PPI_CLICK
    db PSG_MIXER, _MIX_nnn_TTT      ; Enable tone ABC
    PSG_CH_A_NOTE_VOL NOTE_C1, 15
    db PSG_CH_A_COARSE, NOTE_C2 >> 8
    _FRAME
    db PSG_CH_A_COARSE, NOTE_C1 >> 8
    db PSG_CH_A_VOL, 10
    _FRAME
    db PSG_CH_A_VOL, 4
    _FRAME
    db PSG_CH_A_VOL, 0
    _FRAME
    _RETURN

SoundString_SNARE_4:
    db SSP_PPI_CLICK
    db PSG_MIXER, _MIX_nnn_TTT          ; tone on A
    PSG_CH_A_NOTE_VOL NOTE_A3, 15
    db PSG_NOISE_FREQ, 3
    _FRAME
    db PSG_MIXER, %10110001             ; noise on A
    db PSG_CH_A_VOL, 11
    _FRAME
    db PSG_CH_A_VOL, 9
    _FRAME
    db PSG_CH_A_VOL, 7
    _FRAME
    _RETURN

SoundString_SNARE_8:
    db SSP_PPI_CLICK
    db PSG_MIXER, _MIX_nnn_TTT          ; tone on A
    PSG_CH_A_NOTE_VOL NOTE_A3, 15
    db PSG_NOISE_FREQ, 3
    _FRAME
    db PSG_MIXER, %10110001             ; noise on A
    db PSG_CH_A_VOL, 11
    _FRAME
    db PSG_CH_A_VOL, 9
    _FRAME
    db PSG_CH_A_VOL, 7
    _FRAME
    db PSG_CH_A_VOL, 5
    _FRAME
    db PSG_CH_A_VOL, 4
    _FRAME
    db PSG_CH_A_VOL, 3
    _FRAME
    db PSG_CH_A_VOL, 0
    _FRAME
    _RETURN

SoundString_HIHAT_4:
    db SSP_PPI_CLICK
    db PSG_MIXER, %10110001             ; noise on A
    db PSG_CH_A_FINE, 9           
    db PSG_CH_A_COARSE, 0
    db PSG_NOISE_FREQ, 0
    db PSG_CH_A_VOL, 13
    _FRAME
    db PSG_CH_A_VOL, 5
    _FRAME
    db PSG_CH_A_VOL, 2
    _FRAME
    db PSG_CH_A_VOL, 0
    _FRAME
    _RETURN

SoundString_OPEN_HIHAT:
    db SSP_PPI_CLICK
    db PSG_MIXER, %10110001         ; noise only
    db PSG_NOISE_FREQ, 0
    db PSG_CH_A_VOL, 14
    _FRAME
    db PSG_NOISE_FREQ, 1
    db PSG_CH_A_VOL, 12
    _FRAME
    db PSG_NOISE_FREQ, 10
    db PSG_CH_A_FINE, 9        
    db PSG_CH_A_COARSE, 0
    db PSG_MIXER, %10110000         ; noise and tone
    db PSG_CH_A_VOL, 11
    _FRAME
    db PSG_NOISE_FREQ, 5
    db PSG_CH_A_VOL, 9
    _FRAME
    _RETURN

SoundString_TOM_8:
    db SSP_PPI_CLICK
    db PSG_MIXER, %10111000         ; tone
    PSG_CH_A_NOTE_VOL NOTE_A3, 15
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_Gs3, 13
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_G3, 12
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_Fs3, 11
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_F3, 11
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_E3, 10
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_Ds3, 9
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_D3, 0
    _FRAME
    _RETURN

SoundString_TOM_L_8:
    db SSP_PPI_CLICK
    db PSG_MIXER, %10111000         ; tone
    PSG_CH_A_NOTE_VOL NOTE_E3, 15
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_Ds3, 13
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_D3, 12
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_Cs3, 12
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_C3, 10
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_B2, 9
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_As2, 9
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_A2, 0
    _FRAME
    _RETURN

; Unused drum sound from Konami Metal Gear
; This is just here as a reference, and some tweaking was done to make it work inside of this game (only in the mixer settings).
; Konami did some interesting things with the PSG to squeeze punchy drum sounds from it (note the use of the envelope generator).
SoundString_SNARE_KONAMI_METAL_GEAR:      ; Metal Gear intro snare sound
    db PSG_MIXER, %10110001               ; noise A, tone C         
    db PSG_ENV_COARSE, 0         
    db PSG_ENV_FINE, $B8
    PSG_CH_A_NOTE   NOTE_D4
    db PSG_MIXER, %10111000               ; tone AC, no noise
    db PSG_ENV_SHAPE, $0A                 ; \/\/\
    db PSG_CH_A_VOL, $10                  ; enable envelope
    _FRAME
    db PSG_MIXER, %10111000               ; tone AC, no noise 
    db PSG_NOISE_FREQ, 8
    db PSG_CH_A_COARSE, 0
    db PSG_CH_A_FINE, 0
    db PSG_MIXER, %10110001               ; noise A, tone C
    db PSG_CH_A_VOL, 12
    _FRAME
    db PSG_MIXER, %10110001               ; noise A, tone C
    db PSG_CH_A_COARSE, 0
    db PSG_CH_A_FINE, 0
    db PSG_CH_A_VOL, 8
    db PSG_MIXER, %10110001               ; noise A, tone C
    db PSG_CH_A_VOL, 9
    _FRAME
    db PSG_CH_A_VOL, 0
    _RETURN

; =====================================================================
; PSG chord arpeggios
; =====================================================================
SoundString_CH_B_BbM7:
    PSG_CH_B_NOTE_VOL   NOTE_As3, 12
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D5, 12
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_F5, 11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_A5, 11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_As3, 10
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D5, 10
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_F5, 9
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_A5, 9
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_As3, 8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D4, 8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_F4, 7
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_A5, 7
    _FRAME
    _RETURN

SoundString_CH_B_Bb6:
    PSG_CH_B_NOTE_VOL   NOTE_As3, 12
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D5, 12
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_F5, 11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_G5, 11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_As3, 10
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D5, 10
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_F5, 9
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_G5, 9
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_As3, 8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D4, 8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_F4, 7
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_G5, 7
    _FRAME
    _RETURN

SoundString_CH_B_Em7:
    PSG_CH_B_NOTE_VOL   NOTE_As3, 12
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D5, 12
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_E5, 11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_G5, 11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_As3, 10
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D5, 10
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_E5, 9
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_G5, 9
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_As3, 8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D5, 8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_E5, 7
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_G5, 7
    _FRAME
    _RETURN

SoundString_CH_B_BbDim:
    PSG_CH_B_NOTE_VOL   NOTE_As3, 12
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_Cs5, 12
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_E5, 11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_G5, 11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_As3, 10
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_Cs5, 10
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_E5, 9
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_G5, 9
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_As3, 8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_Cs4, 8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_E4, 7
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_G5, 7
    _FRAME
    _RETURN

SoundString_CH_B_Gm7:
    PSG_CH_B_NOTE_VOL   NOTE_G3, 12
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_As4, 12
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D5, 11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_F5, 11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_G3, 10
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_As4, 10
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D5, 9
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_F5, 9
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_G3, 8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_As4, 8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D4, 7
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_F5, 7
    _FRAME
    _RETURN

SoundString_CH_B_Gm6:
    PSG_CH_B_NOTE_VOL   NOTE_G3, 12
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_As4, 12
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D5, 11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_E5, 11
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_G3, 10
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_As4, 10
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D5, 9
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_E5, 9
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_G3, 8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_As4, 8
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D4, 7
    _FRAME
    PSG_CH_B_NOTE_VOL   NOTE_D5, 7
    _FRAME
    _RETURN

SoundString_PSG_B_Cm_Arp:
    PSG_CH_B_NOTE          NOTE_C4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Eb4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_G4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Eb5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_G5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C6
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_G5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Eb5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_G4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Eb4
    _FRAMES 8
    _RETURN

SoundString_PSG_B_C_Arp:
    PSG_CH_B_NOTE          NOTE_C4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_E4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_G4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_E5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_G5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C6
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_G5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_E5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_G4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_E4
    _FRAMES 8
    _RETURN

SoundString_PSG_B_G7sus4_Arp:
    PSG_CH_B_NOTE          NOTE_D4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_D5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C6
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_D6
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C6
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_D5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F4
    _FRAMES 8
    _RETURN

SoundString_PSG_B_G7_Arp:
    PSG_CH_B_NOTE          NOTE_D4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_B4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_D5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_B5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_D6
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_B5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_D5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_B4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F4
    _FRAMES 8
    _RETURN

SoundString_PSG_B_F_Arp:
    PSG_CH_B_NOTE          NOTE_C4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_A4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_A5 ;
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C6
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_A5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_A4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F4
    _FRAMES 8
    _RETURN

SoundString_PSG_B_Fm_Arp:
    PSG_CH_B_NOTE          NOTE_C4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Ab4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Ab5 ;
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C6
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Ab5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_C5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Ab4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F4
    _FRAMES 8
    _RETURN

SoundString_PSG_B_Bm_Arp:
    PSG_CH_B_NOTE          NOTE_B3
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Db4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_B4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Db5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_B5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Db5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_B4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Db4
    _FRAMES 8
    _RETURN

SoundString_PSG_B_Bm_Arp2:
    PSG_CH_B_NOTE          NOTE_Ab3
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Db4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Ab4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Db5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Ab5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_F5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Db5
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Ab4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_E4
    _FRAMES 8
    PSG_CH_B_NOTE          NOTE_Db4
    _FRAMES 8
    _RETURN

SoundString_CH_B_Bass_G1:
    PSG_CH_B_NOTE_VOL   NOTE_G1, 10
    _FRAMES 3
    db PSG_CH_B_VOL, 12
    _FRAMES 3
    db PSG_CH_B_VOL, 6
    _FRAMES 6
    _RETURN

SoundString_4bars: ; 4 bars of nothing (96 frames, 24 frames per quarter note)
    _FRAMES 48
    _FRAMES 48
    _FRAMES 48
    _FRAMES 48
    _FRAMES 48
    _FRAMES 48
    _FRAMES 48
    _FRAMES 48
    _RETURN