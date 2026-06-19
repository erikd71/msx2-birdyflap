# PSG (Programmable Sound Generator) Hardware Reference

**Version:** 2.0 (Refactored)  
**Target Chip:** AY-3-8910 / YM2149 PSG  
**Target Platform:** MSX  
**Language:** Z80 Assembly

---

## 1. Overview

This document describes the PSG hardware layer (`psg.asm`) which provides
low-level access to the AY-3-8910/YM2149 sound chip on MSX systems.

For music and sound effects playback, use the Sound String Player (`ssp.asm`),
documented in [spec_ssp.md](spec_ssp.md).

**Hardware Architecture:**
- Chip: AY-3-8910 (or compatible YM2149)
- Clock: 1.7897725 MHz (MSX standard, NTSC)
- Channels: 3 square wave tone generators (A, B, C)
- Noise: 1 noise generator (can mix with tone channels)
- Volume: 16 levels per channel (0–15)
- Envelope: Hardware envelope generator (shared across channels)
- I/O Ports: 2 general-purpose I/O ports (A, B)

### 1.1 Coding Conventions

To prevent label conflicts across multiple assembly files, all local labels
within a routine **must** include the routine name as a suffix.

**Correct:**
```asm
PSG_Set_Frequency:
    <code>
.write_regs_PSG_Set_Frequency:   ; Good - includes function name
    <code>
    djnz .write_regs_PSG_Set_Frequency
```

**Incorrect:**
```asm
PSG_Set_Frequency:
    <code>
.write_regs:                     ; Bad - generic name may conflict
    <code>
    djnz .write_regs
```

This convention prevents assembler errors when generic labels like `.loop`,
`.done`, `.continue`, `.not_found` are accidentally reused across files.

---

## 2. Hardware Interface

### 2.1 PSG I/O Ports

```
PSG_REG_PORT  = 0xA0    ; Register select port
PSG_DATA_PORT = 0xA1    ; Data write/read port
```

**Writing to PSG:**
1. Write register number (0–13) to `PSG_REG_PORT` (`0xA0`)
2. Write data value to `PSG_DATA_PORT` (`0xA1`)

**Reading from PSG:**
1. Write register number (0–13) to `PSG_REG_PORT` (`0xA0`)
2. Read data value from `PSG_DATA_PORT` (`0xA1`)

Reading is primarily used for I/O port access, not audio registers.

### 2.2 PSG Registers (0–13)

| Register | Name          | Description                    | Bits |
|----------|---------------|-------------------------------|------|
| 0        | `CH_A_FINE`   | Channel A frequency fine tune  | 8    |
| 1        | `CH_A_COARSE` | Channel A frequency coarse     | 4    |
| 2        | `CH_B_FINE`   | Channel B frequency fine tune  | 8    |
| 3        | `CH_B_COARSE` | Channel B frequency coarse     | 4    |
| 4        | `CH_C_FINE`   | Channel C frequency fine tune  | 8    |
| 5        | `CH_C_COARSE` | Channel C frequency coarse     | 4    |
| 6        | `NOISE_FREQ`  | Noise generator frequency      | 5    |
| 7        | `MIXER`       | Mixer control + I/O direction  | 8    |
| 8        | `CH_A_VOL`    | Channel A volume/envelope      | 5    |
| 9        | `CH_B_VOL`    | Channel B volume/envelope      | 5    |
| 10       | `CH_C_VOL`    | Channel C volume/envelope      | 5    |
| 11       | `ENV_FINE`    | Envelope period fine tune      | 8    |
| 12       | `ENV_COARSE`  | Envelope period coarse tune    | 8    |
| 13       | `ENV_SHAPE`   | Envelope shape control         | 4    |

### 2.3 Register Details

**Registers 0–5: Tone Frequency (12-bit per channel)**

Period formula: `Period = 1789773 / (16 × Desired_Frequency_Hz)`
- Fine register (0/2/4): low 8 bits
- Coarse register (1/3/5): high 4 bits (only bits 0–3 used)

Example: Middle C (261.63 Hz) → Period = 428, Fine = `0xAC` (172), Coarse = `0x01` (1)

**Register 6: Noise Frequency (5 bits)**

`Period = Clock / (16 × N × Frequency)`, where N = value in register 6 (0–31, bits 0–4 only).

Example: N=15 → ~1789773 / (16 × 15) ≈ 7457 Hz base frequency.

**Register 7: MIXER (8 bits)**

| Bit | Description                               |
|-----|-------------------------------------------|
| 0   | Channel A tone enable (0=on, 1=off)       |
| 1   | Channel B tone enable (0=on, 1=off)       |
| 2   | Channel C tone enable (0=on, 1=off)       |
| 3   | Channel A noise enable (0=on, 1=off)      |
| 4   | Channel B noise enable (0=on, 1=off)      |
| 5   | Channel C noise enable (0=on, 1=off)      |
| 6   | I/O port A direction (0=input, 1=output)  |
| 7   | I/O port B direction (0=input, 1=output)  |

**MSX I/O Port Safety:** Register 7 **must always** be written with bit pattern `%10xxxxxx`
(bit 7 = 1, bit 6 = 0). Joysticks and other peripherals are connected to the PSG I/O
ports; other patterns may cause hardware conflicts, data corruption, or emulator warnings.

| Value | Pattern     | Effect                               |
|-------|-------------|--------------------------------------|
| `$B8` | `%10111000` | All tone channels on, all noise off  |
| `$B1` | `%10110001` | Tone on B/C, Noise on A              |
| `$87` | `%10000111` | All noise on, all tone off           |
| `$BF` | `%10111111` | All channels off (init default)      |

**Registers 8–10: Channel Volume (5 bits)**

- Bits 0–3: volume level (0–15, 0=silent, 15=loudest)
- Bit 4: envelope mode (0=use bits 0–3, 1=use hardware envelope)

Fixed volume mode (bit 4=0): `0b0VVVV` where VVVV = 0–15.  
Envelope mode (bit 4=1): `0b1xxxx` — bits 0–3 ignored; channel uses the hardware envelope shape.

**Registers 11–12: Envelope Period (16-bit)**

`Period = Clock / (256 × Desired_Frequency_Hz)`. Fine (reg 11) = low byte, coarse (reg 12) = high byte.
Envelope frequency is typically much slower than tone frequency; used for tremolo, fade-in/out, etc.

**Register 13: Envelope Shape (4 bits)**

| Value       | Pattern   | Description                   |
|-------------|-----------|-------------------------------|
| `$00`–`$03` | `\_____`  | Attack once, hold low         |
| `$04`–`$07` | `/\|||||` | Attack once, hold high        |
| `$08`       | `\\\\\`   | Sawtooth down, repeating      |
| `$09`       | `\_____`  | Attack once, hold low         |
| `$0A`       | `\/\/\`   | Triangle repeating            |
| `$0B`       | `\‾‾‾‾`   | Attack, hold high             |
| `$0C`       | `/////`   | Sawtooth up, repeating        |
| `$0D`       | `/‾‾‾‾`   | Decay once, hold high         |
| `$0E`       | `/\/\/`   | Triangle repeating, inverted  |
| `$0F`       | `/____`   | Decay once, hold low          |

Writing to register 13 restarts the envelope generator from the beginning.

---

## 3. API Functions

### 3.1 `PSG_Write`

Write a value to a PSG register.

```
Input:    A = PSG register number (0–13)
          E = data value to write
Output:   none
Preserves: BC, HL
Modifies:  A
```

```asm
ld a, PSG_CH_A_VOL    ; Register 8
ld e, 12              ; Volume = 12
call PSG_Write
```

### 3.2 `PSG_Init`

Initialize PSG hardware to a safe default state.

```
Input:    none
Output:   none
Preserves: BC, HL
Modifies:  A, E
```

1. Write `$BF` (`%10111111`) to register 7 — safe I/O configuration, all channels disabled.
2. Write `0` to registers 8, 9, 10 (volumes A, B, C).

**Note:** Does not initialize the Sound String Player — call `SSP_Init` separately.

```asm
call PSG_Init    ; Initialize PSG hardware
call SSP_Init    ; Initialize Sound String Player
```

### 3.3 `PSG_Stop`

Silence all PSG channels immediately.

```
Input:    none
Output:   none
Preserves: BC, HL
Modifies:  A, E
```

Writes `0` to registers 8, 9, 10 (volumes A, B, C). Does not change frequency,
mixer, or other settings — only mutes output.

```asm
call PSG_Stop    ; Silence all channels
```

---

## 4. Musical Note Frequency Table

A complete chromatic scale of pre-calculated PSG frequency values is provided
for musical composition. The table covers C1 to C8 (97 notes total).

Each note defines three constants:
- `NOTE_xx` — full 12-bit period value
- `NOTE_xx_FINE` — low byte for the PSG fine tune register
- `NOTE_xx_COARSE` — high nibble for the PSG coarse tune register

Sharp/flat notes use an `s` suffix (e.g. `NOTE_Cs4` for C#4/Db4).

**Frequency formula:** `Period = 1789773 / (16 × Frequency_Hz)`

```asm
ld a, PSG_CH_A_FINE
ld e, NOTE_C4_FINE      ; Middle C fine tune
call PSG_Write
ld a, PSG_CH_A_COARSE
ld e, NOTE_C4_COARSE    ; Middle C coarse tune
call PSG_Write
ld a, PSG_CH_A_VOL
ld e, 12                ; Volume = 12
call PSG_Write
ld a, PSG_MIXER
ld e, %10111110         ; Enable tone A only
call PSG_Write
```

**Complete note list:**
- Octave 1: C1, Cs1, D1, Ds1, E1, F1, Fs1, G1, Gs1, A1, As1, B1
- Octave 2: C2, Cs2, D2, Ds2, E2, F2, Fs2, G2, Gs2, A2, As2, B2
- Octave 3: C3, Cs3, D3, Ds3, E3, F3, Fs3, G3, Gs3, A3, As3, B3
- Octave 4: C4 (Middle C), Cs4, D4, Ds4, E4, F4, Fs4, G4, Gs4, A4, As4, B4
- Octave 5: C5, Cs5, D5, Ds5, E5, F5, Fs5, G5, Gs5, A5, As5, B5
- Octave 6: C6, Cs6, D6, Ds6, E6, F6, Fs6, G6, Gs6, A6, As6, B6
- Octave 7: C7, Cs7, D7, Ds7, E7, F7, Fs7, G7, Gs7, A7, As7, B7
- Octave 8: C8

`NOTE_REST = 0` (prefer setting volume to 0 over using this constant).

**Selected frequencies:**

| Note | Frequency   | Period | Fine | Coarse | Notes         |
|------|-------------|--------|------|--------|---------------|
| C1   | 32.70 Hz    | 3420   | 92   | 13     |               |
| C2   | 65.41 Hz    | 1710   | 174  | 6      |               |
| C3   | 130.81 Hz   | 855    | 87   | 3      |               |
| C4   | 261.63 Hz   | 428    | 172  | 1      | Middle C      |
| C5   | 523.25 Hz   | 214    | 214  | 0      |               |
| C6   | 1046.50 Hz  | 107    | 107  | 0      |               |
| C7   | 2093.00 Hz  | 54     | 54   | 0      |               |
| C8   | 4186.01 Hz  | 27     | 27   | 0      |               |
| A4   | 440.00 Hz   | 254    | 254  | 0      | Concert pitch |
| A5   | 880.00 Hz   | 127    | 127  | 0      |               |

---

## 5. Direct Hardware Usage

For applications that need direct PSG control (e.g. real-time synthesis,
speech experiments, custom effects), use `PSG_Write` directly without the
Sound String Player.

### 5.1 Basic Tone Generation

```asm
; Play Middle C on Channel A
call PSG_Init             ; Initialize hardware

ld a, PSG_CH_A_FINE
ld e, NOTE_C4_FINE
call PSG_Write

ld a, PSG_CH_A_COARSE
ld e, NOTE_C4_COARSE
call PSG_Write

ld a, PSG_CH_A_VOL
ld e, 12
call PSG_Write

ld a, PSG_MIXER
ld e, %10111110           ; Enable tone A only
call PSG_Write
```

### 5.2 Noise Generation

```asm
; Generate white noise on Channel C
ld a, PSG_NOISE_FREQ
ld e, 15                  ; Noise frequency
call PSG_Write

ld a, PSG_CH_C_VOL
ld e, 10
call PSG_Write

ld a, PSG_MIXER
ld e, %10011011           ; Enable noise C only
call PSG_Write
```

### 5.3 Real-Time Frequency Modulation

```asm
; Vibrato effect — call from VBLANK or main loop
Vibrato:
    ld a, (VibratoPhase)
    inc a
    and 31                    ; 0-31 phase
    ld (VibratoPhase), a

    ld hl, SineTable
    ld d, 0
    ld e, a
    add hl, de
    ld a, (hl)                ; Get vibrato offset

    ld hl, (BaseFrequency)
    ld e, a
    add hl, de

    ld a, PSG_CH_A_FINE
    ld e, l
    call PSG_Write
    ld a, PSG_CH_A_COARSE
    ld e, h
    call PSG_Write
    ret

VibratoPhase:  db 0
BaseFrequency: dw NOTE_C4
SineTable:     db 0, 1, 2, 3, 4, 5, 6, 7, 8, 7, 6, 5, 4, 3, 2, 1
               db 0, -1, -2, -3, -4, -5, -6, -7, -8, -7, -6, -5, -4, -3, -2, -1
```

### 5.4 Envelope Effects

```asm
; Tremolo using hardware envelope
ld a, PSG_ENV_FINE
ld e, 50                  ; Envelope period (low)
call PSG_Write

ld a, PSG_ENV_COARSE
ld e, 0                   ; Envelope period (high)
call PSG_Write

ld a, PSG_ENV_SHAPE
ld e, $0A                 ; Triangle wave repeating
call PSG_Write

ld a, PSG_CH_A_VOL
ld e, %00010000           ; Enable envelope mode (bit 4=1)
call PSG_Write

ld a, PSG_CH_A_FINE
ld e, NOTE_C4_FINE
call PSG_Write

ld a, PSG_CH_A_COARSE
ld e, NOTE_C4_COARSE
call PSG_Write

ld a, PSG_MIXER
ld e, %10111110           ; Enable tone A only
call PSG_Write
```

---

## 6. Integration with Sound String Player

`psg.asm` is designed to work seamlessly with the Sound String Player (`ssp.asm`).
Both modules are required for typical game audio.

**Initialization:**
```asm
call PSG_Init    ; Initialize PSG hardware first
call SSP_Init    ; Then initialize Sound String Player
```

**Main loop:**
```asm
VBLANK:
    call SSP_Update_SoundString    ; SSP calls PSG_Write internally
    ret
```

Direct PSG access can coexist with SSP if channels are carefully managed:
- SSP writes to PSG registers every frame for active channels
- Direct `PSG_Write` calls will be overwritten on the next SSP update
- Use separate channels for SSP and direct control, or pause SSP playback when using direct control

**Hybrid usage:**
```asm
; Background music on SSP channels 0-2
ld a, 0
ld hl, Music_ChannelA
call SSP_Start_SoundString

; Direct control for real-time pitch sweep (must write every frame)
Sweep:
    ld hl, (CurrentPitch)
    inc hl
    ld (CurrentPitch), hl
    ld a, PSG_CH_C_FINE
    ld e, l
    call PSG_Write
    ld a, PSG_CH_C_COARSE
    ld e, h
    call PSG_Write
    ret

CurrentPitch: dw NOTE_C3
```

---

## 7. Hardware Limitations and Considerations

### 7.1 Square Wave Harmonics

PSG tone channels generate pure square waves with very strong odd harmonics
(3rd, 5th, 7th, etc.). This gives PSG sound its characteristic "chiptune" quality
but makes it unsuitable for realistic instrument emulation or intelligible speech
synthesis without external processing.

For speech synthesis, consider offline processing:
- Analyse WAV files using FFT to extract frequency peaks per frame
- Generate SSP sound strings that approximate the formants
- Reference: SMS Power "Talking PSG" proof-of-concept

### 7.2 Volume Resolution

Only 16 volume levels (0–15) are available. Smooth fades require careful timing
and may exhibit audible stepping artifacts.

### 7.3 Frequency Range

**Tone generators:**
- Minimum period: 1 (highest pitch, ~6991 Hz)
- Maximum period: 4095 (lowest pitch, ~27.3 Hz)
- Practical range: C1 (32.7 Hz) to C8 (4186 Hz)

**Noise generator:** Adjustable via `NOISE_FREQ` register (5-bit, 0–31).
Lower values = higher pitch (whiter noise); higher values = lower pitch (rumble).

### 7.4 Clock Accuracy

MSX PSG clock is 1.7897725 MHz (NTSC). PAL systems use 1.7734475 MHz, causing
~0.9% pitch shift. Consider separate note tables for PAL if accuracy is critical.

### 7.5 I/O Port Usage

The PSG's I/O ports (registers 14–15 for data, register 7 for direction) are used
on MSX for joystick input and other peripherals. **Never** write to registers 14–15
or change bits 6–7 of register 7 unless you fully understand MSX hardware.

Violations may cause joystick malfunction, data corruption in external peripherals,
hardware damage in extreme cases, or OpenMSX emulator warnings.

**Safe practice:** Always use `%10xxxxxx` for register 7.

---

## 8. Troubleshooting

**No sound output**  
Check `PSG_Init` was called, check MIXER register enables channels, check volume registers are non-zero.

**OpenMSX warns "unsafe I/O access"**  
Verify all MIXER writes use `%10xxxxxx` bit pattern.

**Sound cuts out when joystick moved**  
I/O port conflict — fix MIXER register bits 6–7 configuration.

**Pitch sounds wrong**  
Verify correct FINE/COARSE byte order, check `NOTE_xx` constants.

**Envelope doesn't work**  
Ensure volume register bit 4 = 1 for envelope mode; verify envelope shape register (13) was written to trigger the envelope.

**Clicking/popping on note changes**  
Set volume to 0 before changing frequency dramatically, or use gradual pitch sweeps.

---

## 9. Version History

**Version 2.0 (2026)**
- Refactored from combined PSG + Sound String Player
- Separated hardware layer (`psg.asm`) from sequencer (`ssp.asm`)
- Removed sound string player functionality (moved to `ssp.asm`)
- Simplified to three core functions: `PSG_Init`, `PSG_Write`, `PSG_Stop`
- Added comprehensive hardware reference documentation
- Maintained note frequency table for direct usage

**Version 1.0 (2025)**
- Initial implementation (combined hardware + sound string player)
- Included in `psg.asm` with all playback logic
- 8-channel sound string system with control bytes
