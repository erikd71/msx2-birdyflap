;------------------------------------------------------------------------------
; Music data
;
; Note durations:
; whole note         144 frames
; half note          72 frames
; 4th note           36 frames
; 8th note           18 frames
; 16th note           9 frames
; 16th note triplet   6 frames
; 32nd note triplet   3 frames
;------------------------------------------------------------------------------

;==============================================================================
; Main Music Arrangement
;==============================================================================
SoundString_PSG_A_Music2:    ; KICK, TOMS (drums without noise)
.loop_PSG_A_Music2:      
    _CALL SoundString_PSG_A_DrumLoop_8_bars_music2
    _GOTO .loop_PSG_A_Music2

SoundString_PSG_B_Music2:    ; SNARE, HIHAT (drums with noise)
.loop_PSG_B_Music2:
    ; verse
    _CALL SoundString_PSG_B_DrumLoop_8_bars_music2
    _CALL SoundString_PSG_B_DrumLoop_8_bars_music2
    _CALL SoundString_PSG_B_DrumLoop_8_bars_music2
    _CALL SoundString_PSG_B_DrumLoop_8_bars_music2

    ; chorus
    _CALL SoundString_PSG_B_DrumLoop_8_bars_music2_chorus
    _CALL SoundString_PSG_B_DrumLoop_8_bars_music2_chorus
    _GOTO .loop_PSG_B_Music2


SoundString_SCC_0_Music2:    ; Bass
.loop_SCC_0_Music2:
    ; verse
    _CALL SoundString_SCC_0_BassLoop_music2         ; 4 bars
    _CALL SoundString_SCC_0_BassLoop_music2         ; 4 bars
    _CALL SoundString_SCC_0_BassLoop_music2         ; 4 bars
    _CALL SoundString_SCC_0_BassLoop_music2         ; 4 bars

    _CALL SoundString_SCC_0_BassLoop_music2         ; 4 bars
    _CALL SoundString_SCC_0_BassLoop_music2         ; 4 bars
    _CALL SoundString_SCC_0_BassLoop_music2         ; 4 bars
    _CALL SoundString_SCC_0_BassLoop_music2         ; 4 bars

    ; chorus
    _CALL SoundString_SCC_0_BassLoop_Chorus_music2
    _CALL SoundString_SCC_0_BassLoop_Chorus_music2
    _GOTO .loop_SCC_0_Music2

SoundString_SCC_1_Music2:
.loop_SCC_1_Music2:
    ; verse
    _CALL SoundString_SCC_1_Clavi1
    _CALL SoundString_SCC_1_Clavi1
    _CALL SoundString_SCC_1_Clavi1
    _CALL SoundString_SCC_1_Clavi1

    _CALL SoundString_SCC_1_Clavi1_FX
    _CALL SoundString_SCC_1_Clavi1_FX2
    _CALL SoundString_SCC_1_Clavi1
    _CALL SoundString_SCC_1_Clavi1

    ; chorus
    _CALL SoundString_4bars_music2
    _CALL SoundString_4bars_music2
    _CALL SoundString_4bars_music2
    _CALL SoundString_4bars_music2

    _GOTO .loop_SCC_1_Music2

SoundString_SCC_2_Music2:
.loop_SCC_2_Music2:
    ; verse
    _CALL SoundString_4bars_music2
    _CALL SoundString_4bars_music2
    _CALL SoundString_SCC_2_Chords  ; 4 bars
    _CALL SoundString_SCC_2_Chords2 ; 4 bars

    _CALL SoundString_4bars_music2
    _CALL SoundString_4bars_music2
    _CALL SoundString_SCC_2_Chords  ; 4 bars
    _CALL SoundString_SCC_2_Chords2 ; 4 bars

    ; chorus
    _CALL SoundString_SCC_2_Chords_Chorus ; 8 bars
    _CALL SoundString_SCC_2_Chords_Chorus ; 8 bars
    
    _GOTO .loop_SCC_2_Music2

;======================================================================
; Music patterns
;======================================================================
SoundString_SCC_2_Chords_Chorus:
    SCC_CH_2_LFO_FREQ      5, 2
    SCC_CH_3_LFO_FREQ      5, 3
    SCC_CH_4_LFO_FREQ      5, 1
    SCC_CH_5_LFO_FREQ      5, 2
    SCC_CH_2_WAVE           WAVE_SINSAW2
    SCC_CH_3_WAVE           WAVE_SINSAW2
    SCC_CH_4_WAVE           WAVE_SINSAW2
    SCC_CH_2_NOTE_VOL       NOTE_G3, 6
    SCC_CH_3_NOTE_VOL       NOTE_B3, 6
    SCC_CH_4_NOTE_VOL       NOTE_D4, 6
    SCC_CH_5_NOTE_VOL       NOTE_Fs4, 6
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_2_AUTO_VOL       3, 10
    SCC_CH_3_AUTO_VOL       3, 10
    SCC_CH_4_AUTO_VOL       3, 10
    SCC_CH_5_AUTO_VOL       3, 10
    _CALL SoundString_bar
    SCC_CH_2_WAVE           WAVE_SINSAW2
    SCC_CH_3_WAVE           WAVE_SINSAW2
    SCC_CH_4_WAVE           WAVE_SINSAW2
    SCC_CH_2_NOTE_VOL       NOTE_G3, 6
    SCC_CH_3_NOTE_VOL       NOTE_B3, 6
    SCC_CH_4_NOTE_VOL       NOTE_D4, 6
    SCC_CH_5_NOTE_VOL       NOTE_G4, 6
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_2_AUTO_VOL       3, 10
    SCC_CH_3_AUTO_VOL       3, 10
    SCC_CH_4_AUTO_VOL       3, 10
    SCC_CH_5_AUTO_VOL       3, 10
    _FRAMES 36
    _FRAMES 36
    SCC_CH_2_WAVE           WAVE_SINSAW2
    SCC_CH_3_WAVE           WAVE_SINSAW2
    SCC_CH_4_WAVE           WAVE_SINSAW2
    SCC_CH_2_NOTE_VOL       NOTE_G3, 6
    SCC_CH_3_NOTE_VOL       NOTE_B3, 6
    SCC_CH_4_NOTE_VOL       NOTE_D4, 6
    SCC_CH_5_NOTE_VOL       NOTE_A4, 6
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_2_AUTO_VOL       3, 10
    SCC_CH_3_AUTO_VOL       3, 10
    SCC_CH_4_AUTO_VOL       3, 10
    SCC_CH_5_AUTO_VOL       3, 10
    _FRAMES 36
    _FRAMES 36
    SCC_CH_2_WAVE           WAVE_SINSAW2
    SCC_CH_3_WAVE           WAVE_SINSAW2
    SCC_CH_4_WAVE           WAVE_SINSAW2
    SCC_CH_2_NOTE_VOL       NOTE_G3, 6
    SCC_CH_3_NOTE_VOL       NOTE_B3, 6
    SCC_CH_4_NOTE_VOL       NOTE_Cs4, 6
    SCC_CH_5_NOTE_VOL       NOTE_Fs4, 6
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_2_AUTO_VOL       3, 10
    SCC_CH_3_AUTO_VOL       3, 10
    SCC_CH_4_AUTO_VOL       3, 10
    SCC_CH_5_AUTO_VOL       3, 10
    _CALL SoundString_bar
    SCC_CH_2_WAVE           WAVE_SINSAW2
    SCC_CH_3_WAVE           WAVE_SINSAW2
    SCC_CH_4_WAVE           WAVE_SINSAW2
    SCC_CH_2_NOTE_VOL       NOTE_G3, 6
    SCC_CH_3_NOTE_VOL       NOTE_B3, 6
    SCC_CH_4_NOTE_VOL       NOTE_Cs4, 6
    SCC_CH_5_NOTE_VOL       NOTE_E4, 6
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_2_AUTO_VOL       3, 10
    SCC_CH_3_AUTO_VOL       3, 10
    SCC_CH_4_AUTO_VOL       3, 10
    SCC_CH_5_AUTO_VOL       3, 10
    _FRAMES 36
    _FRAMES 36
    _FRAMES 18
    SCC_CH_4_WAVE           WAVE_SINSAW2
    SCC_CH_5_NOTE_VOL       NOTE_D4, 6
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    _FRAMES 18
    _FRAMES 36

    SCC_CH_2_WAVE           WAVE_SINSAW2
    SCC_CH_3_WAVE           WAVE_SINSAW2
    SCC_CH_4_WAVE           WAVE_SINSAW2
    SCC_CH_2_NOTE_VOL       NOTE_F3, 6
    SCC_CH_3_NOTE_VOL       NOTE_A3, 6
    SCC_CH_4_NOTE_VOL       NOTE_C4, 6
    SCC_CH_5_NOTE_VOL       NOTE_E4, 6
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_2_AUTO_VOL       3, 10
    SCC_CH_3_AUTO_VOL       3, 10
    SCC_CH_4_AUTO_VOL       3, 10
    SCC_CH_5_AUTO_VOL       3, 10
    _CALL SoundString_bar
    SCC_CH_2_WAVE           WAVE_SINSAW2
    SCC_CH_3_WAVE           WAVE_SINSAW2
    SCC_CH_4_WAVE           WAVE_SINSAW2
    SCC_CH_2_NOTE_VOL       NOTE_F3, 6
    SCC_CH_3_NOTE_VOL       NOTE_A3, 6
    SCC_CH_4_NOTE_VOL       NOTE_C4, 6
    SCC_CH_5_NOTE_VOL       NOTE_D4, 6
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_2_AUTO_VOL       3, 10
    SCC_CH_3_AUTO_VOL       3, 10
    SCC_CH_4_AUTO_VOL       3, 10
    SCC_CH_5_AUTO_VOL       3, 10
    _FRAMES 36
    _FRAMES 36
    SCC_CH_2_WAVE           WAVE_SINSAW2
    SCC_CH_3_WAVE           WAVE_SINSAW2
    SCC_CH_4_WAVE           WAVE_SINSAW2
    SCC_CH_2_NOTE_VOL       NOTE_E3, 6
    SCC_CH_3_NOTE_VOL       NOTE_F3, 6
    SCC_CH_4_NOTE_VOL       NOTE_A3, 6
    SCC_CH_5_NOTE_VOL       NOTE_C4, 6
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_2_AUTO_VOL       3, 10
    SCC_CH_3_AUTO_VOL       3, 10
    SCC_CH_4_AUTO_VOL       3, 10
    SCC_CH_5_AUTO_VOL       3, 10
    _FRAMES 36
    _FRAMES 36
    SCC_CH_2_WAVE           WAVE_SINSAW2
    SCC_CH_3_WAVE           WAVE_SINSAW2
    SCC_CH_4_WAVE           WAVE_SINSAW2
    SCC_CH_2_NOTE_VOL       NOTE_D3, 6
    SCC_CH_3_NOTE_VOL       NOTE_E3, 6
    SCC_CH_4_NOTE_VOL       NOTE_G3, 6
    SCC_CH_5_NOTE_VOL       NOTE_B3, 6
    SCC_CH_2_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SINSAW, 1
    SCC_CH_2_AUTO_VOL       3, 10
    SCC_CH_3_AUTO_VOL       3, 10
    SCC_CH_4_AUTO_VOL       3, 10
    SCC_CH_5_AUTO_VOL       3, 10
    _CALL SoundString_bar
    _CALL SoundString_bar

    SCC_CH_2_LFO_FREQ      0, 0
    SCC_CH_3_LFO_FREQ      0, 0
    SCC_CH_4_LFO_FREQ      0, 0
    SCC_CH_5_LFO_FREQ      0, 0

    SCC_CH_2_AUTO_VOL      0, 6
    SCC_CH_3_AUTO_VOL      0, 6
    SCC_CH_4_AUTO_VOL      0, 6
    SCC_CH_5_AUTO_VOL      0, 6
    _RETURN

SoundString_SCC_2_Chords:
    SCC_CH_2_WAVE           WAVE_RHODES
    SCC_CH_3_WAVE           WAVE_RHODES
    SCC_CH_4_WAVE           WAVE_RHODES
    SCC_CH_2_NOTE_VOL       NOTE_G3, 6
    SCC_CH_3_NOTE_VOL       NOTE_B3, 6
    SCC_CH_4_NOTE_VOL       NOTE_D4, 6
    SCC_CH_5_NOTE_VOL       NOTE_Fs4, 6
    SCC_CH_2_AUTO_MORPH     WAVE_SIN, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SIN, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SIN, 1
    SCC_CH_2_AUTO_VOL       2, 32
    SCC_CH_3_AUTO_VOL       2, 32
    SCC_CH_4_AUTO_VOL       2, 32
    SCC_CH_5_AUTO_VOL       2, 32
    SCC_CH_2_LFO_FREQ      5, 2
    SCC_CH_3_LFO_FREQ      5, 3
    SCC_CH_4_LFO_FREQ      5, 1
    SCC_CH_5_LFO_FREQ      5, 2
    _CALL SoundString_bar
    _CALL SoundString_bar

    SCC_CH_2_WAVE           WAVE_RHODES
    SCC_CH_3_WAVE           WAVE_RHODES
    SCC_CH_4_WAVE           WAVE_RHODES
    SCC_CH_2_NOTE_VOL       NOTE_G3, 10
    SCC_CH_3_NOTE_VOL       NOTE_B3, 10
    SCC_CH_4_NOTE_VOL       NOTE_D4, 10
    SCC_CH_5_NOTE_VOL       NOTE_Fs4, 10
    SCC_CH_2_AUTO_VOL       0, 1
    SCC_CH_3_AUTO_VOL       0, 1
    SCC_CH_4_AUTO_VOL       0, 1
    SCC_CH_5_AUTO_VOL       0, 1
    SCC_CH_2_LFO_FREQ      0, 0
    SCC_CH_3_LFO_FREQ      0, 0
    SCC_CH_4_LFO_FREQ      0, 0
    SCC_CH_5_LFO_FREQ      0, 0
    _CALL SoundString_bar
    _CALL SoundString_bar
    _RETURN

SoundString_SCC_2_Chords2:

    SCC_CH_2_WAVE           WAVE_RHODES
    SCC_CH_3_WAVE           WAVE_RHODES
    SCC_CH_4_WAVE           WAVE_RHODES
    SCC_CH_2_NOTE_VOL       NOTE_G3, 5
    SCC_CH_3_NOTE_VOL       NOTE_B3, 5
    SCC_CH_4_NOTE_VOL       NOTE_D4, 5
    SCC_CH_5_NOTE_VOL       NOTE_Fs4, 5
    SCC_CH_2_AUTO_MORPH     WAVE_SIN, 1
    SCC_CH_3_AUTO_MORPH     WAVE_SIN, 1
    SCC_CH_4_AUTO_MORPH     WAVE_SIN, 1
    SCC_CH_2_AUTO_VOL       2, 32
    SCC_CH_3_AUTO_VOL       2, 32
    SCC_CH_4_AUTO_VOL       2, 32
    SCC_CH_5_AUTO_VOL       2, 32
    SCC_CH_2_LFO_FREQ      5, 2
    SCC_CH_3_LFO_FREQ      5, 3
    SCC_CH_4_LFO_FREQ      5, 1
    SCC_CH_5_LFO_FREQ      5, 2
    _CALL SoundString_bar
    _FRAMES 36
    _FRAMES 36
    _FRAMES 18
    SCC_CH_2_WAVE           WAVE_RHODES
    SCC_CH_3_WAVE           WAVE_RHODES
    SCC_CH_4_WAVE           WAVE_RHODES
    SCC_CH_5_NOTE_VOL       NOTE_Fs4, 6
    SCC_CH_4_AUTO_MORPH     WAVE_SIN, 1
    SCC_CH_2_AUTO_VOL       2, 32
    _FRAMES 9
    SCC_CH_4_NOTE_VOL       NOTE_D4, 5
    SCC_CH_4_AUTO_VOL       2, 32
    _FRAMES 9
    SCC_CH_3_NOTE_VOL       NOTE_B3, 5
    SCC_CH_3_AUTO_MORPH     WAVE_SIN, 1
    SCC_CH_3_AUTO_VOL       2, 32
    _FRAMES 9
    SCC_CH_2_NOTE_VOL       NOTE_G3, 5
    SCC_CH_2_AUTO_MORPH     WAVE_SIN, 1
    SCC_CH_2_AUTO_VOL       2, 32
    _FRAMES 9
    SCC_CH_2_WAVE           WAVE_RHODES
    SCC_CH_2_NOTE_VOL       NOTE_Fs3, 5
    SCC_CH_2_AUTO_MORPH     WAVE_SIN, 1
    SCC_CH_2_AUTO_VOL       2, 32
    _FRAMES 18

    SCC_CH_2_WAVE           WAVE_RHODES
    SCC_CH_3_WAVE           WAVE_RHODES
    SCC_CH_4_WAVE           WAVE_RHODES
    SCC_CH_2_NOTE_VOL       NOTE_G3, 10
    SCC_CH_3_NOTE_VOL       NOTE_B3, 10
    SCC_CH_4_NOTE_VOL       NOTE_D4, 10
    SCC_CH_5_NOTE_VOL       NOTE_Fs4, 10
    SCC_CH_2_AUTO_VOL       0, 1
    SCC_CH_3_AUTO_VOL       0, 1
    SCC_CH_4_AUTO_VOL       0, 1
    SCC_CH_5_AUTO_VOL       0, 1
    SCC_CH_2_LFO_FREQ      0, 0
    SCC_CH_3_LFO_FREQ      0, 0
    SCC_CH_4_LFO_FREQ      0, 0
    SCC_CH_5_LFO_FREQ      0, 0
    _CALL SoundString_bar
    _CALL SoundString_bar
    _RETURN

SoundString_SCC_1_Clavi1:
    _CALL SoundString_bar
    _CALL SoundString_bar

    _FRAMES 36
    _FRAMES 36

    _CALL SoundString_SCC_1_Clavi
    _RETURN

SoundString_SCC_1_Clavi1_FX2:
    _FRAMES 36
    _FRAMES 36
    SCC_CH_4_WAVE           WAVE_SIN
    SCC_CH_4_NOTE_VOL       NOTE_A7, 1
    SCC_CH_4_AUTO_FREQ      NOTE_C1, 1
    _FRAMES 9
    SCC_CH_5_NOTE_VOL       NOTE_A7, 1
    SCC_CH_5_AUTO_FREQ      NOTE_C1, 1
    _FRAMES 27
    _FRAMES 36

    _CALL SoundString_bar

    _FRAMES 36
    _FRAMES 36

    _CALL SoundString_SCC_1_Clavi
    _RETURN

SoundString_SCC_1_Clavi1_FX:
    _FRAMES 18
    SCC_CH_4_WAVE           WAVE_SAW
    SCC_CH_4_AUTO_MORPH     WAVE_SIN, 1
    SCC_CH_4_NOTE_VOL       NOTE_G4, 4
    SCC_CH_4_AUTO_VOL       0, 1
    _FRAMES 6
    SCC_CH_5_NOTE_VOL       NOTE_G4 + 3, 3
    SCC_CH_5_AUTO_VOL       0, 1
    _FRAMES 12

    SCC_CH_4_NOTE_VOL       NOTE_G4, 4
    SCC_CH_4_AUTO_VOL       0, 1
    _FRAMES 6
    SCC_CH_5_NOTE_VOL       NOTE_G4 + 3, 3
    SCC_CH_5_AUTO_VOL       0, 1
    _FRAMES 12
    SCC_CH_4_NOTE_VOL       NOTE_G4, 4
    SCC_CH_4_AUTO_VOL       0, 1
    _FRAMES 6
    SCC_CH_5_NOTE_VOL       NOTE_G4 + 3, 3
    SCC_CH_5_AUTO_VOL       0, 1
    _FRAMES 12

    ;
    SCC_CH_4_NOTE_VOL       NOTE_G4, 4
    SCC_CH_4_AUTO_VOL       0, 1
    _FRAMES 6
    SCC_CH_5_NOTE_VOL       NOTE_G4 + 3, 3
    SCC_CH_5_AUTO_VOL       0, 1
    _FRAMES 12

    SCC_CH_4_NOTE_VOL       NOTE_G4, 4
    SCC_CH_4_AUTO_VOL       0, 1
    _FRAMES 6
    SCC_CH_5_NOTE_VOL       NOTE_G4 + 3, 3
    SCC_CH_5_AUTO_VOL       0, 1
    _FRAMES 12
    SCC_CH_4_NOTE_VOL       NOTE_G4, 4
    SCC_CH_4_AUTO_VOL       0, 1
    _FRAMES 6
    SCC_CH_5_NOTE_VOL       NOTE_G4 + 3, 3
    SCC_CH_5_AUTO_VOL       0, 1
    _FRAMES 12

    SCC_CH_4_WAVE           WAVE_SAW
    SCC_CH_4_AUTO_MORPH     WAVE_SIN, 1
    SCC_CH_4_NOTE_VOL       NOTE_F4, 4
    SCC_CH_4_AUTO_VOL       0, 1
    _FRAMES 6
    SCC_CH_5_NOTE_VOL       NOTE_F4 + 3, 3
    SCC_CH_5_AUTO_VOL       0, 1
    _FRAMES 12

    ;
    SCC_CH_4_NOTE_VOL       NOTE_F4, 4
    SCC_CH_4_AUTO_VOL       0, 1
    _FRAMES 6
    SCC_CH_5_NOTE_VOL       NOTE_F4 + 3, 3
    SCC_CH_5_AUTO_VOL       0, 1
    _FRAMES 12
    SCC_CH_4_NOTE_VOL       NOTE_F4, 4
    SCC_CH_4_AUTO_VOL       0, 1
    _FRAMES 6
    SCC_CH_5_NOTE_VOL       NOTE_F4 + 3, 3
    SCC_CH_5_AUTO_VOL       0, 1
    _FRAMES 12
    SCC_CH_4_NOTE_VOL       NOTE_F4, 4
    SCC_CH_4_AUTO_VOL       0, 1
    _FRAMES 6
    SCC_CH_5_NOTE_VOL       NOTE_F4 + 3, 3
    SCC_CH_5_AUTO_VOL       0, 1
    _FRAMES 12
    SCC_CH_4_NOTE_VOL       NOTE_F4, 4
    SCC_CH_4_AUTO_VOL       0, 1
    _FRAMES 6
    SCC_CH_5_NOTE_VOL       NOTE_F4 + 3, 3
    SCC_CH_5_AUTO_VOL       0, 1
    _FRAMES 12

    ;
    SCC_CH_4_NOTE_VOL       NOTE_F4, 4
    SCC_CH_4_AUTO_VOL       0, 1
    _FRAMES 6
    SCC_CH_5_NOTE_VOL       NOTE_F4 + 3, 3
    SCC_CH_5_AUTO_VOL       0, 1
    _FRAMES 12
    SCC_CH_4_NOTE_VOL       NOTE_F4, 4
    SCC_CH_4_AUTO_VOL       0, 1
    _FRAMES 6
    SCC_CH_5_NOTE_VOL       NOTE_F4 + 3, 3
    SCC_CH_5_AUTO_VOL       0, 1
    _FRAMES 12
    SCC_CH_4_NOTE_VOL       NOTE_F4, 4
    SCC_CH_4_AUTO_VOL       0, 1
    _FRAMES 6
    SCC_CH_5_NOTE_VOL       NOTE_F4 + 3, 3
    SCC_CH_5_AUTO_VOL       0, 1
    _FRAMES 12
    _FRAMES 18

    ; _CALL SoundString_bar
    ; _CALL SoundString_bar

    _FRAMES 36
    _FRAMES 36

    _CALL SoundString_SCC_1_Clavi
    _RETURN


SoundString_SCC_1_Clavi:
    SCC_CH_4_WAVE           WAVE_CLAVI
    SCC_CH_4_NOTE_VOL       NOTE_G4, 14
    SCC_CH_4_AUTO_VOL       0, 0
    SCC_CH_5_NOTE_VOL       NOTE_D4, 14
    SCC_CH_5_AUTO_VOL       0, 0
    SCC_CH_4_AUTO_MORPH     WAVE_CLAVI_2, 2
    _FRAMES 30
    SCC_CH_4_WAVE           WAVE_CLAVI_2
    SCC_CH_4_NOTE_VOL       NOTE_G4, 13
    SCC_CH_4_AUTO_VOL       0, 0
    SCC_CH_5_NOTE_VOL       NOTE_D4, 12
    SCC_CH_5_AUTO_VOL       0, 0
    SCC_CH_4_AUTO_MORPH     WAVE_CLAVI, 1
    _FRAMES 6
    _FRAMES 36
    SCC_CH_4_WAVE           WAVE_CLAVI
    SCC_CH_4_NOTE_VOL       NOTE_G4, 14
    SCC_CH_4_AUTO_VOL       0, 0
    SCC_CH_5_NOTE_VOL       NOTE_D4, 14
    SCC_CH_5_AUTO_VOL       0, 0
    SCC_CH_4_AUTO_MORPH     WAVE_CLAVI_2, 2
    _FRAMES 30
    SCC_CH_4_WAVE           WAVE_CLAVI_2
    SCC_CH_4_NOTE_VOL       NOTE_G4, 11
    SCC_CH_4_AUTO_VOL       0, 0
    SCC_CH_5_NOTE_VOL       NOTE_D4, 11
    SCC_CH_5_AUTO_VOL       0, 0
    SCC_CH_4_AUTO_MORPH     WAVE_CLAVI, 1
    _FRAMES 6
    _FRAMES 36

    SCC_CH_4_WAVE           WAVE_CLAVI
    SCC_CH_4_NOTE_VOL       NOTE_G4, 14
    SCC_CH_4_AUTO_VOL       0, 0
    SCC_CH_5_NOTE_VOL       NOTE_D4, 14
    SCC_CH_5_AUTO_VOL       0, 0
    SCC_CH_4_AUTO_MORPH     WAVE_CLAVI_2, 2
    _FRAMES 30
    SCC_CH_4_WAVE           WAVE_CLAVI_2
    SCC_CH_4_NOTE_VOL       NOTE_G4, 12
    SCC_CH_4_AUTO_VOL       3, 1
    SCC_CH_5_NOTE_VOL       NOTE_Cs4, 12
    SCC_CH_5_AUTO_VOL       3, 1
    SCC_CH_4_AUTO_MORPH     WAVE_CLAVI, 1
    _FRAMES 6
    _FRAMES 36
    SCC_CH_4_AUTO_VOL       0, 0
    SCC_CH_5_AUTO_VOL       0, 0
    _RETURN

SoundString_SCC_0_BassLoop_Chorus_music2:
    _CALL SoundString_SCC_0_BassLoop_Chorus_2bars
    _CALL SoundString_SCC_0_BassLoop_Chorus_2bars
    _CALL SoundString_SCC_0_BassLoop_Chorus_2bars
    _CALL SoundString_SCC_0_BassLoop_Chorus_2bars
    _RETURN

SoundString_SCC_0_BassLoop_Chorus_2bars:
    SCC_CH_1_WAVE           WAVE_BASS

    ;
    SCC_CH_1_NOTE_VOL       NOTE_D2, 15
    SCC_CH_1_AUTO_MORPH     WAVE_SINSIN2, 5
    _FRAMES 12
    SCC_CH_1_NOTE_VOL       NOTE_D1, 13
    _FRAMES 6
    SCC_CH_1_NOTE_VOL       NOTE_E1, 14
    _FRAMES 12
    SCC_CH_1_NOTE_VOL       NOTE_E2, 15
    _FRAMES 6    
    SCC_CH_1_NOTE_VOL       0, 0

    ;
    _FRAMES 12
    SCC_CH_1_WAVE           WAVE_SINSIN2
    SCC_CH_1_NOTE_VOL       NOTE_E2, 8
    SCC_CH_1_AUTO_FREQ      NOTE_LOWEST, 50
    _FRAMES 24

    ;
    SCC_CH_1_WAVE           WAVE_BASS
    SCC_CH_1_NOTE_VOL       NOTE_G1, 15
    _FRAMES 9
    SCC_CH_1_NOTE_VOL       NOTE_G1, 0
    _FRAMES 9
    _FRAMES 12
    SCC_CH_1_NOTE_VOL       NOTE_A1, 15
    _FRAMES 6    
    SCC_CH_1_NOTE_VOL       NOTE_A1, 0

    ;
    _FRAMES 36

    ;
    SCC_CH_1_WAVE           WAVE_SINSIN2
    SCC_CH_1_NOTE_VOL       NOTE_Fs2, 15
    SCC_CH_1_AUTO_MORPH     WAVE_TRI, 5
    SCC_CH_1_LFO_FREQ       20, 8
    _FRAMES 18
    _FRAMES 6
    SCC_CH_1_LFO_FREQ       0, 0
    SCC_CH_1_NOTE_VOL       NOTE_Fs2, 0
    _FRAMES 6
    SCC_CH_1_WAVE           WAVE_BASS
    SCC_CH_1_NOTE_VOL       NOTE_G2, 15
    _FRAMES 6    
    SCC_CH_1_NOTE_VOL       NOTE_G2, 0

    ;
    _FRAMES 36

    ;
    SCC_CH_1_NOTE_VOL       NOTE_Cs2, 15
    _FRAMES 9
    SCC_CH_1_NOTE_VOL       NOTE_Cs2, 0
    _FRAMES 9
    _FRAMES 12
    SCC_CH_1_NOTE_VOL       NOTE_D2, 15
    _FRAMES 6    
    SCC_CH_1_NOTE_VOL       NOTE_D2, 0

    ;
    _FRAMES 36
    _RETURN

SoundString_SCC_0_BassLoop_music2:
    SCC_CH_1_WAVE           WAVE_BASS

    ;
    SCC_CH_1_NOTE_VOL       NOTE_D2, 14
    SCC_CH_1_AUTO_MORPH     WAVE_SINSIN2, 5
    _FRAMES 9
    SCC_CH_1_NOTE_VOL       NOTE_D1, 13
    _FRAMES 9
    SCC_CH_1_NOTE_VOL       NOTE_E1, 12
    _FRAMES 9
    SCC_CH_1_NOTE_VOL       NOTE_E2, 14
    _FRAMES 9    
    SCC_CH_1_NOTE_VOL       0, 0

    ;
    _FRAMES 36

    ;
    SCC_CH_1_WAVE           WAVE_BASS
    SCC_CH_1_NOTE_VOL       NOTE_G1, 13
    _FRAMES 9
    SCC_CH_1_NOTE_VOL       NOTE_G1, 0
    _FRAMES 9
    _FRAMES 12
    SCC_CH_1_NOTE_VOL       NOTE_A1, 14
    _FRAMES 6    
    SCC_CH_1_NOTE_VOL       NOTE_A1, 0

    ;
    _FRAMES 36

    ;
    SCC_CH_1_NOTE_VOL       NOTE_Fs2, 13
    _FRAMES 9
    SCC_CH_1_NOTE_VOL       NOTE_Fs2, 0
    _FRAMES 9
    _FRAMES 12
    SCC_CH_1_NOTE_VOL       NOTE_G2, 14
    _FRAMES 6    
    SCC_CH_1_NOTE_VOL       NOTE_G2, 0

    ;
    _FRAMES 36

    ;
    SCC_CH_1_NOTE_VOL       NOTE_Cs2, 13
    _FRAMES 9
    SCC_CH_1_NOTE_VOL       NOTE_Cs2, 0
    _FRAMES 9
    _FRAMES 12
    SCC_CH_1_NOTE_VOL       NOTE_D2, 14
    _FRAMES 6    
    SCC_CH_1_NOTE_VOL       NOTE_D2, 0

    ;
    _FRAMES 36

    ;
    SCC_CH_1_NOTE_VOL       NOTE_D2, 14
    SCC_CH_1_AUTO_MORPH     WAVE_SINSIN2, 1
    _FRAMES 9
    SCC_CH_1_NOTE_VOL       NOTE_D1, 13
    _FRAMES 9
    SCC_CH_1_NOTE_VOL       NOTE_E1, 12
    _FRAMES 9
    SCC_CH_1_NOTE_VOL       NOTE_E2, 13
    _FRAMES 9    
    SCC_CH_1_NOTE_VOL       0, 0
    _FRAMES 36
    _FRAMES 36
    _FRAMES 36

    _CALL SoundString_bar
    _RETURN

SoundString_PSG_A_DrumLoop_8_bars_music2:
    _CALL SoundString_Drums_A_4OTF
    _CALL SoundString_Drums_A_4OTF
    _CALL SoundString_Drums_A_4OTF
    _CALL SoundString_Drums_A_4OTF
    _CALL SoundString_Drums_A_4OTF
    _CALL SoundString_Drums_A_4OTF
    _CALL SoundString_Drums_A_4OTF
    _CALL SoundString_Drums_A_4OTF
    _RETURN

SoundString_PSG_B_DrumLoop_8_bars_music2:
    _CALL SoundString_Drums_B_HIHAT
    _CALL SoundString_Drums_B_HIHAT_2
    _CALL SoundString_Drums_B_HIHAT
    _CALL SoundString_Drums_B_HIHAT_2
    _CALL SoundString_Drums_B_HIHAT_SNARE
    _CALL SoundString_Drums_B_HIHAT_SNARE_2
    _CALL SoundString_Drums_B_HIHAT_SNARE
    _CALL SoundString_Drums_B_HIHAT_SNARE_2
    _RETURN

SoundString_PSG_B_DrumLoop_8_bars_music2_chorus:
    _CALL SoundString_Drums_B_OPEN_HIHAT_SNARE
    _CALL SoundString_Drums_B_OPEN_HIHAT_SNARE
    _CALL SoundString_Drums_B_OPEN_HIHAT_SNARE
    _CALL SoundString_Drums_B_OPEN_HIHAT_SNARE2
    _CALL SoundString_Drums_B_OPEN_HIHAT_SNARE
    _CALL SoundString_Drums_B_OPEN_HIHAT_SNARE
    _CALL SoundString_Drums_B_OPEN_HIHAT_SNARE
    _CALL SoundString_Drums_B_OPEN_HIHAT_SNARE2
    _RETURN

SoundString_Drums_B_OPEN_HIHAT_SNARE:
    _FRAMES 18
    _CALL SoundString_OPEN_HIHAT_6
    _FRAMES 12
    _CALL SoundString_SNARE_9
    _FRAMES 9
    _CALL SoundString_OPEN_HIHAT_6
    _FRAMES 12
    _FRAMES 18
    _CALL SoundString_OPEN_HIHAT_6
    _FRAMES 12
    _CALL SoundString_SNARE_9
    _FRAMES 9
    _CALL SoundString_OPEN_HIHAT_6
    _FRAMES 12
    _RETURN

SoundString_Drums_B_OPEN_HIHAT_SNARE2:
    _FRAMES 18
    _CALL SoundString_OPEN_HIHAT_6
    _FRAMES 12
    _CALL SoundString_SNARE_9
    _FRAMES 9
    _CALL SoundString_OPEN_HIHAT_6
    _FRAMES 12
    _FRAMES 18
    _CALL SoundString_OPEN_HIHAT_6
    _FRAMES 12
    _CALL SoundString_SNARE_9
    _FRAMES 9
    _CALL SoundString_OPEN_HIHAT_6
    _FRAMES 6
    _CALL SoundString_SNARE_6
    _RETURN

SoundString_Drums_B_HIHAT:
    _FRAMES 18
    _CALL SoundString_HIHAT_6
    _FRAMES 12
    _FRAMES 18
    _CALL SoundString_HIHAT_6
    _FRAMES 12
    _FRAMES 18
    _CALL SoundString_HIHAT_6
    _FRAMES 12
    _FRAMES 18
    _CALL SoundString_HIHAT_6
    _FRAMES 12
    _RETURN

SoundString_Drums_B_HIHAT_SNARE:
    _FRAMES 18
    _CALL SoundString_HIHAT_6
    _FRAMES 12
    _CALL SoundString_SNARE_9
    _FRAMES 9
    _CALL SoundString_HIHAT_6
    _FRAMES 12
    _FRAMES 18
    _CALL SoundString_HIHAT_6
    _FRAMES 12
    _CALL SoundString_SNARE_9
    _FRAMES 9
    _CALL SoundString_HIHAT_6
    _FRAMES 12
    _RETURN

SoundString_Drums_B_HIHAT_SNARE_2:
    _FRAMES 18
    _CALL SoundString_HIHAT_6
    _FRAMES 12
    _CALL SoundString_SNARE_9
    _FRAMES 9
    _CALL SoundString_HIHAT_6
    _FRAMES 12
    _FRAMES 18
    _CALL SoundString_HIHAT_6
    _FRAMES 12
    _CALL SoundString_SNARE_9
    _FRAMES 9
    _CALL SoundString_HIHAT_6
    _FRAMES 6
    _CALL SoundString_HIHAT_6_A
    _RETURN

SoundString_Drums_B_HIHAT_2:
    _FRAMES 18
    _CALL SoundString_HIHAT_6
    _FRAMES 12
    _FRAMES 18
    _CALL SoundString_HIHAT_6
    _FRAMES 12
    _FRAMES 18
    _CALL SoundString_HIHAT_6
    _FRAMES 12
    _FRAMES 18
    _CALL SoundString_HIHAT_6
    _FRAMES 6
    _CALL SoundString_HIHAT_6_A
    _RETURN

SoundString_Drums_A_4OTF: ; 4 on the floor kick pattern
    _CALL SoundString_KICK_9
    _FRAMES 9
    _FRAMES 18
    _CALL SoundString_KICK_9
    _FRAMES 9
    _FRAMES 18
    _CALL SoundString_KICK_9
    _FRAMES 9
    _FRAMES 18
    _CALL SoundString_KICK_9
    _FRAMES 9
    _FRAMES 18
    _RETURN

;======================================================================
; PSG drum sounds.
;======================================================================
SoundString_KICK_9:                 ; 16th kick (PSG A)
    db SSP_PPI_CLICK
    db PSG_MIXER, _MIX_nnn_TTT      ; Enable tone ABC
    PSG_CH_A_NOTE_VOL NOTE_C1, 15
    _FRAME
     PSG_CH_A_NOTE_VOL NOTE_B1, 12
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_Bb1, 11
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_A1, 9
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_Ab1, 7
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_G1, 5
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_Gb1, 3
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_F1, 1
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_E1, 0
    _FRAME
    _RETURN

SoundString_KICK_6:                 ; 16th triplet kick (PSG A)
    db SSP_PPI_CLICK
    db PSG_MIXER, _MIX_nnn_TTT      ; Enable tone ABC
    PSG_CH_A_NOTE_VOL NOTE_C1, 15
    _FRAME
     PSG_CH_A_NOTE_VOL NOTE_B1, 12
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_Bb1, 11
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_A1, 9
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_Ab1, 7
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_G1, 5
    _FRAME
    PSG_CH_A_NOTE_VOL NOTE_E1, 0
    _RETURN

SoundString_SNARE_9:                ; 16th snare (PSG B)
    db SSP_PPI_CLICK
    db PSG_MIXER, _MIX_nnn_TTT          ; tone on B
    PSG_CH_B_NOTE_VOL NOTE_A3, 15
    db PSG_NOISE_FREQ, 3
    _FRAME
    db PSG_MIXER, %10101010             ; noise on B
    db PSG_CH_B_VOL, 11
    _FRAME
    db PSG_CH_B_VOL, 9
    _FRAME
    db PSG_CH_B_VOL, 7
    _FRAME
    db PSG_CH_B_VOL, 5
    _FRAME
    db PSG_CH_B_VOL, 4
    _FRAME
    db PSG_CH_B_VOL, 3
    _FRAME
    db PSG_CH_B_VOL, 2
    _FRAME
    db PSG_CH_B_VOL, 0
    _FRAME
    _RETURN

SoundString_SNARE_6:                ; 16th triplet snare (PSG B)
    db SSP_PPI_CLICK
    db PSG_MIXER, _MIX_nnn_TTT          ; tone on B
    PSG_CH_B_NOTE_VOL NOTE_A3, 15
    db PSG_NOISE_FREQ, 3
    _FRAME
    db PSG_MIXER, %10101010             ; noise on B
    db PSG_CH_B_VOL, 11
    _FRAME
    db PSG_CH_B_VOL, 9
    _FRAME
    db PSG_CH_B_VOL, 7
    _FRAME
    db PSG_CH_B_VOL, 5
    _FRAME
    db PSG_CH_B_VOL, 4
    _FRAME
    db PSG_CH_B_VOL, 0
    _RETURN

SoundString_HIHAT_6:                ; 16th hi-hat
    ; db SSP_PPI_CLICK
    db PSG_MIXER, _MIX_nNn_TTT      ; noise and tone on B
    db PSG_CH_B_FINE, 9           
    db PSG_CH_B_COARSE, 0
    db PSG_NOISE_FREQ, 0
    db PSG_CH_B_VOL, 11
    _FRAME
    db PSG_CH_B_VOL, 5
    _FRAME
    db PSG_CH_B_VOL, 2
    _FRAME
    db PSG_CH_B_VOL, 0
    _FRAME
    _FRAME
    _FRAME
    _RETURN

SoundString_HIHAT_6_A:              ; 16th hi-hat, accented
    ; db SSP_PPI_CLICK
    db PSG_MIXER, _MIX_nNn_TTT      ; noise and tone on B
    db PSG_CH_B_FINE, 9           
    db PSG_CH_B_COARSE, 0
    db PSG_NOISE_FREQ, 3
    db PSG_CH_B_VOL, 12
    _FRAME
    db PSG_CH_B_VOL, 10
    _FRAME
    db PSG_CH_B_VOL, 5
    _FRAME
    db PSG_CH_B_VOL, 0
    _FRAME
    _FRAME
    _FRAME
    _RETURN

SoundString_OPEN_HIHAT_6:
    ; db SSP_PPI_CLICK
    db PSG_MIXER, %10110001         ; noise only
    db PSG_NOISE_FREQ, 0
    db PSG_CH_A_VOL, 11
    _FRAME
    db PSG_NOISE_FREQ, 1
    db PSG_CH_A_VOL, 8
    _FRAME
    db PSG_NOISE_FREQ, 10
    db PSG_CH_A_FINE, 9        
    db PSG_CH_A_COARSE, 0
    db PSG_MIXER, %10110000         ; noise and tone
    db PSG_CH_A_VOL, 7
    _FRAME
    db PSG_NOISE_FREQ, 15
    db PSG_CH_A_VOL, 6
    _FRAME
    _FRAME
    _FRAME
    _RETURN

; SoundString_TOM_8:
;     db SSP_PPI_CLICK
;     db PSG_MIXER, %10111000         ; tone
;     PSG_CH_A_NOTE_VOL NOTE_A3, 15
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_Gs3, 13
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_G3, 12
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_Fs3, 11
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_F3, 11
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_E3, 10
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_Ds3, 9
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_D3, 0
;     _FRAME
;     _RETURN

; SoundString_TOM_L_8:
;     db SSP_PPI_CLICK
;     db PSG_MIXER, %10111000         ; tone
;     PSG_CH_A_NOTE_VOL NOTE_E3, 15
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_Ds3, 13
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_D3, 12
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_Cs3, 12
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_C3, 10
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_B2, 9
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_As2, 9
;     _FRAME
;     PSG_CH_A_NOTE_VOL NOTE_A2, 0
;     _FRAME
;     _RETURN

; ; Unused drum sound from Konami Metal Gear
; ; This is just here as a reference, and some tweaking was done to make it work inside of this game (only in the mixer settings).
; ; Konami did some interesting things with the PSG to squeeze punchy drum sounds from it (note the use of the envelope generator).
; SoundString_SNARE_KONAMI_METAL_GEAR:      ; Metal Gear intro snare sound
;     db PSG_MIXER, %10110001               ; noise A, tone C         
;     db PSG_ENV_COARSE, 0         
;     db PSG_ENV_FINE, $B8
;     PSG_CH_A_NOTE   NOTE_D4
;     db PSG_MIXER, %10111000               ; tone AC, no noise
;     db PSG_ENV_SHAPE, $0A                 ; \/\/\
;     db PSG_CH_A_VOL, $10                  ; enable envelope
;     _FRAME
;     db PSG_MIXER, %10111000               ; tone AC, no noise 
;     db PSG_NOISE_FREQ, 8
;     db PSG_CH_A_COARSE, 0
;     db PSG_CH_A_FINE, 0
;     db PSG_MIXER, %10110001               ; noise A, tone C
;     db PSG_CH_A_VOL, 12
;     _FRAME
;     db PSG_MIXER, %10110001               ; noise A, tone C
;     db PSG_CH_A_COARSE, 0
;     db PSG_CH_A_FINE, 0
;     db PSG_CH_A_VOL, 8
;     db PSG_MIXER, %10110001               ; noise A, tone C
;     db PSG_CH_A_VOL, 9
;     _FRAME
;     db PSG_CH_A_VOL, 0
;     _RETURN


SoundString_bar: ; 1 bar of nothing (4 beats * 36 frames)
    _FRAMES 64
    _FRAMES 64
    _FRAMES 16
    ; rept 4 ; 4 beats
    ; _FRAMES 36
    ; endm
    _RETURN

SoundString_4bars_music2:
    _CALL SoundString_bar
    _CALL SoundString_bar
    _CALL SoundString_bar
    _CALL SoundString_bar
    _RETURN

;======================================================================
; Waveform data for SCC channels
;======================================================================
WAVE_BASS:
    db $99,$C1,$ED,$16,$37,$4F,$5F,$66,$66,$5F,$55,$48,$3B,$2D,$24,$1D
    db $1E,$25,$1E,$0E,$FC,$EA,$DA,$CB,$BF,$B4,$AA,$A1,$98,$90,$87,$81
WAVE_CLAVI:
    ; db $30,$1E,$F0,$D8,$EB,$11,$21,$0D,$EF,$E6,$F8,$10,$1B,$2A,$3C,$1F
    ; db $D4,$8A,$81,$DE,$51,$64,$0F,$B6,$B3,$FE,$42,$3A,$F9,$C7,$D5,$0D
    db $18,$0F,$F8,$EC,$F5,$08,$10,$06,$F7,$F3,$FC,$08,$0D,$15,$1E,$0F
    db $EA,$C5,$C0,$EF,$28,$32,$07,$DB,$D9,$FF,$21,$1D,$FC,$E3,$EA,$06
WAVE_CLAVI_2:
    ; db $A5,$BA,$E1,$0F,$36,$4C,$4B,$35,$11,$EA,$CC,$C2,$D9,$11,$50,$70
    ; db $5C,$1E,$D4,$9A,$81,$8D,$B9,$F6,$33,$5E,$6C,$5B,$31,$FB,$CA,$AA
    db $D2,$DD,$F0,$07,$1B,$26,$25,$1A,$08,$F5,$E6,$E1,$EC,$08,$28,$38
    db $2E,$0F,$EA,$CD,$C0,$C6,$DC,$FB,$19,$2F,$36,$2D,$18,$FD,$E5,$D5

WAVE_RHODES:
    db $22,$59,$72,$7B,$7E,$7F,$7E,$7C,$78,$73,$6B,$60,$4F,$3A,$23,$0C
    db $F4,$DD,$C6,$B1,$A0,$95,$8D,$88,$84,$82,$81,$82,$85,$8E,$A7,$DE