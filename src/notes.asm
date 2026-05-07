;------------------------------------------------------------------------------
; Musical Note Frequency Table for PSG and SCC
;------------------------------------------------------------------------------
; Formula: Period = 1789773 / (16 * Frequency_Hz)
; Complete chromatic scale: C1 to C8 (97 notes)
; This table is used for both PSG and SCC frequency calculations as they share 
; the same formula for period values.
;------------------------------------------------------------------------------

; Octave 0 (lowest possible notes within 12-bit hardware limit)
NOTE_LOWEST     equ $0FFF       ; 27.31 Hz      (absolute hardware minimum frequency, just below A0)
NOTE_A0         equ $0FE4       ; 27.50 Hz
NOTE_As0        equ $0EFF       ; 29.14 Hz
NOTE_Bb0        equ $0EFF       ; 29.14 Hz
NOTE_B0         equ $0E28       ; 30.87 Hz

; Octave 1
NOTE_C1         equ $0D5C       ; 32.71 Hz
NOTE_Cs1        equ $0C9C       ; 34.65 Hz
NOTE_Db1        equ $0C9C       ; 34.65 Hz
NOTE_D1         equ $0BE7       ; 36.71 Hz
NOTE_Ds1        equ $0B3C       ; 38.89 Hz
NOTE_Eb1        equ $0B3C       ; 38.89 Hz
NOTE_E1         equ $0A9B       ; 41.20 Hz
NOTE_F1         equ $0A02       ; 43.66 Hz
NOTE_Fs1        equ $0973       ; 46.24 Hz
NOTE_Gb1        equ $0973       ; 46.24 Hz
NOTE_G1         equ $08EB       ; 49.00 Hz
NOTE_Gs1        equ $086B       ; 51.91 Hz
NOTE_Ab1        equ $086B       ; 51.91 Hz
NOTE_A1         equ $07F2       ; 55.00 Hz
NOTE_As1        equ $0780       ; 58.26 Hz
NOTE_Bb1        equ $0780       ; 58.26 Hz
NOTE_B1         equ $0714       ; 61.73 Hz

; Octave 2
NOTE_C2         equ $06AE       ; 65.42 Hz
NOTE_Cs2        equ $064E       ; 69.31 Hz
NOTE_Db2        equ $064E       ; 69.31 Hz
NOTE_D2         equ $05F4       ; 73.40 Hz
NOTE_Ds2        equ $059E       ; 77.79 Hz
NOTE_Eb2        equ $059E       ; 77.79 Hz
NOTE_E2         equ $054E       ; 82.37 Hz
NOTE_F2         equ $0501       ; 87.32 Hz
NOTE_Fs2        equ $04B9       ; 92.52 Hz
NOTE_Gb2        equ $04B9       ; 92.52 Hz
NOTE_G2         equ $0475       ; 98.04 Hz
NOTE_Gs2        equ $0435       ; 103.86 Hz
NOTE_Ab2        equ $0435       ; 103.86 Hz
NOTE_A2         equ $03F9       ; 109.99 Hz
NOTE_As2        equ $03C0       ; 116.52 Hz
NOTE_Bb2        equ $03C0       ; 116.52 Hz
NOTE_B2         equ $038A       ; 123.47 Hz

; Octave 3
NOTE_C3         equ $0357       ; 130.83 Hz
NOTE_Cs3        equ $0327       ; 138.61 Hz
NOTE_Db3        equ $0327       ; 138.61 Hz
NOTE_D3         equ $02FA       ; 146.80 Hz
NOTE_Ds3        equ $02CF       ; 155.58 Hz
NOTE_Eb3        equ $02CF       ; 155.58 Hz
NOTE_E3         equ $02A7       ; 164.74 Hz
NOTE_F3         equ $0281       ; 174.51 Hz
NOTE_Fs3        equ $025D       ; 184.89 Hz
NOTE_Gb3        equ $025D       ; 184.89 Hz
NOTE_G3         equ $023B       ; 195.90 Hz
NOTE_Gs3        equ $021B       ; 207.53 Hz
NOTE_Ab3        equ $021B       ; 207.53 Hz
NOTE_A3         equ $01FD       ; 219.77 Hz
NOTE_As3        equ $01E0       ; 233.04 Hz
NOTE_Bb3        equ $01E0       ; 233.04 Hz
NOTE_B3         equ $01C5       ; 246.93 Hz

; Octave 4 (Middle Octave)
NOTE_C4         equ $01AC       ; 261.36 Hz
NOTE_Cs4        equ $0194       ; 276.88 Hz
NOTE_Db4        equ $0194       ; 276.88 Hz
NOTE_D4         equ $017D       ; 293.60 Hz
NOTE_Ds4        equ $0168       ; 310.72 Hz
NOTE_Eb4        equ $0168       ; 310.72 Hz
NOTE_E4         equ $0153       ; 329.97 Hz
NOTE_F4         equ $0140       ; 349.57 Hz
NOTE_Fs4        equ $012E       ; 370.40 Hz
NOTE_Gb4        equ $012E       ; 370.40 Hz
NOTE_G4         equ $011D       ; 392.49 Hz
NOTE_Gs4        equ $010D       ; 415.84 Hz
NOTE_Ab4        equ $010D       ; 415.84 Hz
NOTE_A4         equ $00FE       ; 440.40 Hz
NOTE_As4        equ $00F0       ; 466.09 Hz
NOTE_Bb4        equ $00F0       ; 466.09 Hz
NOTE_B4         equ $00E2       ; 494.96 Hz

; Octave 5
NOTE_C5         equ $00D6       ; 522.71 Hz
NOTE_Cs5        equ $00CA       ; 553.77 Hz
NOTE_Db5        equ $00CA       ; 553.77 Hz
NOTE_D5         equ $00BE       ; 588.74 Hz
NOTE_Ds5        equ $00B4       ; 621.45 Hz
NOTE_Eb5        equ $00B4       ; 621.45 Hz
NOTE_E5         equ $00AA       ; 658.00 Hz
NOTE_F5         equ $00A0       ; 699.13 Hz
NOTE_Fs5        equ $0097       ; 740.80 Hz
NOTE_Gb5        equ $0097       ; 740.80 Hz
NOTE_G5         equ $008F       ; 782.24 Hz
NOTE_Gs5        equ $0087       ; 828.60 Hz
NOTE_Ab5        equ $0087       ; 828.60 Hz
NOTE_A5         equ $007F       ; 880.79 Hz
NOTE_As5        equ $0078       ; 932.17 Hz
NOTE_Bb5        equ $0078       ; 932.17 Hz
NOTE_B5         equ $0071       ; 989.92 Hz

; Octave 6
NOTE_C6         equ $006B       ; 1045.43 Hz
NOTE_Cs6        equ $0065       ; 1107.53 Hz
NOTE_Db6        equ $0065       ; 1107.53 Hz
NOTE_D6         equ $005F       ; 1177.48 Hz
NOTE_Ds6        equ $005A       ; 1242.90 Hz
NOTE_Eb6        equ $005A       ; 1242.90 Hz
NOTE_E6         equ $0055       ; 1316.01 Hz
NOTE_F6         equ $0050       ; 1398.26 Hz
NOTE_Fs6        equ $004C       ; 1471.85 Hz
NOTE_Gb6        equ $004C       ; 1471.85 Hz
NOTE_G6         equ $0047       ; 1575.50 Hz
NOTE_Gs6        equ $0043       ; 1669.56 Hz
NOTE_Ab6        equ $0043       ; 1669.56 Hz
NOTE_A6         equ $0040       ; 1747.83 Hz
NOTE_As6        equ $003C       ; 1864.35 Hz
NOTE_Bb6        equ $003C       ; 1864.35 Hz
NOTE_B6         equ $0039       ; 1962.47 Hz

; Octave 7
NOTE_C7         equ $0036       ; 2071.50 Hz
NOTE_Cs7        equ $0033       ; 2193.35 Hz
NOTE_Db7        equ $0033       ; 2193.35 Hz
NOTE_D7         equ $0030       ; 2330.43 Hz
NOTE_Ds7        equ $002D       ; 2485.80 Hz
NOTE_Eb7        equ $002D       ; 2485.80 Hz
NOTE_E7         equ $002A       ; 2663.35 Hz
NOTE_F7         equ $0028       ; 2796.52 Hz
NOTE_Fs7        equ $0026       ; 2943.71 Hz
NOTE_Gb7        equ $0026       ; 2943.71 Hz
NOTE_G7         equ $0024       ; 3107.24 Hz
NOTE_Gs7        equ $0022       ; 3290.02 Hz
NOTE_Ab7        equ $0022       ; 3290.02 Hz
NOTE_A7         equ $0020       ; 3495.65 Hz
NOTE_As7        equ $001E       ; 3728.69 Hz
NOTE_Bb7        equ $001E       ; 3728.69 Hz
NOTE_B7         equ $001C       ; 3995.03 Hz

; Octave 8
NOTE_C8         equ $001B       ; 4142.99 Hz
NOTE_Cs8        equ $0019       ; 4474.43 Hz
NOTE_Db8        equ $0019       ; 4474.43 Hz
NOTE_D8         equ $0018       ; 4660.35 Hz
NOTE_Ds8        equ $0016       ; 5085.72 Hz
NOTE_Eb8        equ $0016       ; 5085.72 Hz
NOTE_E8         equ $0015       ; 5326.11 Hz
NOTE_F8         equ $0014       ; 5593.04 Hz
NOTE_Fs8        equ $0013       ; 5887.41 Hz
NOTE_Gb8        equ $0013       ; 5887.41 Hz
NOTE_G8         equ $0012       ; 6214.49 Hz
NOTE_Gs8        equ $0011       ; 6579.31 Hz
NOTE_Ab8        equ $0011       ; 6579.31 Hz
NOTE_A8         equ $0010       ; 6991.30 Hz
NOTE_As8        equ $000F       ; 7457.39 Hz
NOTE_Bb8        equ $000F       ; 7457.39 Hz
NOTE_B8         equ $000E       ; 7989.17 Hz

; Octave 9 and above: period resolution is very coarse — adjacent semitones increasingly
; share the same period value. Entries are included for completeness.
NOTE_C9         equ $000D       ; 8604.68 Hz
NOTE_Cs9        equ $000D       ; 8604.68 Hz  (same period as C9)
NOTE_Db9        equ $000D       ; 8604.68 Hz  (same period as C9)
NOTE_D9         equ $000C       ; 9321.73 Hz
NOTE_Ds9        equ $000B       ; 10169.16 Hz
NOTE_Eb9        equ $000B       ; 10169.16 Hz
NOTE_E9         equ $000B       ; 10169.16 Hz  (same period as Ds9/Eb9)
NOTE_F9         equ $000A       ; 11186.08 Hz
NOTE_Fs9        equ $0009       ; 12428.98 Hz
NOTE_Gb9        equ $0009       ; 12428.98 Hz
NOTE_G9         equ $0009       ; 12428.98 Hz  (same period as Fs9/Gb9)
NOTE_Gs9        equ $0008       ; 13982.60 Hz
NOTE_Ab9        equ $0008       ; 13982.60 Hz
NOTE_A9         equ $0008       ; 13982.60 Hz  (same period as Gs9/Ab9)
NOTE_As9        equ $0007       ; 15980.12 Hz
NOTE_Bb9        equ $0007       ; 15980.12 Hz
NOTE_B9         equ $0007       ; 15980.12 Hz  (same period as As9/Bb9)

; Octave 10 and above: each period value now spans three or more semitones.
; One entry per remaining period down to the hardware minimum ($0001).
NOTE_C10        equ $0007       ; 15980.12 Hz  (same period as As9/Bb9/B9)
NOTE_Cs10       equ $0006       ; 18643.47 Hz
NOTE_Db10       equ $0006       ; 18643.47 Hz
NOTE_E10        equ $0005       ; 22372.16 Hz
NOTE_G10        equ $0004       ; 27965.20 Hz
NOTE_C11        equ $0003       ; 37286.94 Hz
NOTE_A12        equ $0002       ; 55930.41 Hz
NOTE_A13        equ $0001       ; 111860.81 Hz  (absolute hardware maximum frequency limit and very inaccurate))