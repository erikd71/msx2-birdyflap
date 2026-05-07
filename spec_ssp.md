# SSP — Sound String Player: Functional Specification

**Version:** 3.1  
**Target:** MSX (Z80, 3.58 MHz)  
**Assembler:** Glass (no `if` support; `rept`/`endm` supported)  
**Dependencies:** `psg.asm`, `scc.asm`, `ppi.asm`

---

## 1. Overview

SSP is a lightweight, frame-accurate music/SFX sequencer. Audio is defined as byte
arrays ("sound strings") stored in ROM or RAM. The engine processes all 8 virtual
channels every VSYNC frame, issuing hardware writes until a wait condition is met.

**Features:**
- 8 independent virtual channels
- Frame-accurate timing (60 fps NTSC)
- Sub-sound-string calls with configurable stack depth (default: 8 levels)
- Supports PSG, SCC, and PPI hardware via inline opcodes
- SCC background effects: auto-morph, auto-volume, LFO frequency vibrato, auto-freq (frequency glide/portamento)
- Non-blocking — game logic runs concurrently

---

## 2. Processing Model

`SSP_Update` is called once per frame (VSYNC). It processes all 8
channels sequentially. For each channel:

1. If **IDLE** → skip.
2. If **WAITING** → decrement wait counter; if counter reaches 0, resume PLAYING.
3. If **PLAYING** → execute opcodes in a tight loop until:
   - A WAIT opcode is encountered (channel → WAITING), or
   - An END opcode with an empty call stack (channel → IDLE).

**Hardware opcodes, CALL, GOTO, and END-with-return all execute without consuming a
frame.** Only a WAIT opcode advances frame time.

After all 8 channels are processed, `SCC_Update` is called to advance SCC background
effects in this order: **auto-volume → auto-freq → LFO**. This ordering is critical:
auto-freq updates `SCC_LastSetFreq` (the base period) first; LFO then adds its signed
offset on top, enabling independent glide+vibrato tandem operation.

---

## 3. Opcode Map

| Byte(s)       | Symbol                  | Extra bytes         | Description                         |
|---------------|-------------------------|---------------------|-------------------------------------|
| `$00`–`$0F`   | PSG register write      | `[data]`            | Write `data` to PSG register 0–15   |
| `$10`         | `SSP_SCC_WAVE_1`        | `[ptr_lo] [ptr_hi]` | Load 32-byte waveform into SCC slot 0 (ch 1) |
| `$11`         | `SSP_SCC_WAVE_2`        | `[ptr_lo] [ptr_hi]` | Load waveform into SCC slot 1 (ch 2) |
| `$12`         | `SSP_SCC_WAVE_3`        | `[ptr_lo] [ptr_hi]` | Load waveform into SCC slot 2 (ch 3) |
| `$13`         | `SSP_SCC_WAVE_45`       | `[ptr_lo] [ptr_hi]` | Load waveform into SCC slot 3 (ch 4+5, shared) |
| `$14`         | `SSP_SCC_FREQ_1`        | `[fine] [coarse]`   | Set SCC ch 1 frequency (12-bit period) |
| `$15`         | `SSP_SCC_FREQ_2`        | `[fine] [coarse]`   | Set SCC ch 2 frequency              |
| `$16`         | `SSP_SCC_FREQ_3`        | `[fine] [coarse]`   | Set SCC ch 3 frequency              |
| `$17`         | `SSP_SCC_FREQ_4`        | `[fine] [coarse]`   | Set SCC ch 4 frequency              |
| `$18`         | `SSP_SCC_FREQ_5`        | `[fine] [coarse]`   | Set SCC ch 5 frequency              |
| `$19`         | `SSP_SCC_VOL_1`         | `[vol]`             | Set SCC ch 1 volume (0–15)          |
| `$1A`         | `SSP_SCC_VOL_2`         | `[vol]`             | Set SCC ch 2 volume                 |
| `$1B`         | `SSP_SCC_VOL_3`         | `[vol]`             | Set SCC ch 3 volume                 |
| `$1C`         | `SSP_SCC_VOL_4`         | `[vol]`             | Set SCC ch 4 volume                 |
| `$1D`         | `SSP_SCC_VOL_5`         | `[vol]`             | Set SCC ch 5 volume                 |
| `$1E`–`$1F`   | *(reserved)*            | —                   |                                     |
| `$20`–`$3F`   | *(reserved)*            | —                   |                                     |
| `$40`         | `SSP_PPI_CLICK`         | —                   | Toggle PPI keyclick bit (percussion) |
| `$41`–`$7F`   | *(reserved)*            | —                   |                                     |
| `$80`–`$BF`   | `SSP_CTRL_WAIT`         | —                   | Wait N frames; N = (bits 5–0) + 1   |
| `$C0`–`$CF`   | *(reserved)*            | —                   |                                     |
| `$D0`         | `SSP_SCC_AUTO_MORPH_1`  | `[ptr_lo] [ptr_hi] [speed]` | Start background waveform morph for slot 0 |
| `$D1`         | `SSP_SCC_AUTO_MORPH_2`  | `[ptr_lo] [ptr_hi] [speed]` | Start background morph for slot 1   |
| `$D2`         | `SSP_SCC_AUTO_MORPH_3`  | `[ptr_lo] [ptr_hi] [speed]` | Start background morph for slot 2   |
| `$D3`         | `SSP_SCC_AUTO_MORPH_45` | `[ptr_lo] [ptr_hi] [speed]` | Start background morph for slot 3   |
| `$D4`         | `SSP_SCC_AUTO_VOL_1`    | `[target] [speed]`  | Start background volume fade for ch 1 |
| `$D5`         | `SSP_SCC_AUTO_VOL_2`    | `[target] [speed]`  | Start background volume fade for ch 2 |
| `$D6`         | `SSP_SCC_AUTO_VOL_3`    | `[target] [speed]`  | Start background volume fade for ch 3 |
| `$D7`         | `SSP_SCC_AUTO_VOL_4`    | `[target] [speed]`  | Start background volume fade for ch 4 |
| `$D8`         | `SSP_SCC_AUTO_VOL_5`    | `[target] [speed]`  | Start background volume fade for ch 5 |
| `$D9`         | `SSP_SCC_LFO_FREQ_1`    | `[depth] [step]`    | Start frequency LFO on SCC ch 1     |
| `$DA`         | `SSP_SCC_LFO_FREQ_2`    | `[depth] [step]`    | Start frequency LFO on SCC ch 2     |
| `$DB`         | `SSP_SCC_LFO_FREQ_3`    | `[depth] [step]`    | Start frequency LFO on SCC ch 3     |
| `$DC`         | `SSP_SCC_LFO_FREQ_4`    | `[depth] [step]`    | Start frequency LFO on SCC ch 4     |
| `$DD`         | `SSP_SCC_LFO_FREQ_5`    | `[depth] [step]`    | Start frequency LFO on SCC ch 5     |
| `$DE`         | `SSP_SCC_AUTO_FREQ_1`   | `[lo] [hi] [speed]` | Start frequency glide for SCC ch 1  |
| `$DF`         | `SSP_SCC_AUTO_FREQ_2`   | `[lo] [hi] [speed]` | Start frequency glide for SCC ch 2  |
| `$E0`         | `SSP_SCC_AUTO_FREQ_3`   | `[lo] [hi] [speed]` | Start frequency glide for SCC ch 3  |
| `$E1`         | `SSP_SCC_AUTO_FREQ_4`   | `[lo] [hi] [speed]` | Start frequency glide for SCC ch 4  |
| `$E2`         | `SSP_SCC_AUTO_FREQ_5`   | `[lo] [hi] [speed]` | Start frequency glide for SCC ch 5  |
| `$E3`–`$EF`   | *(available)*           | —                   | Reserved for future orchestration   |
| `$F0`         | `SSP_CTRL_GOTO`         | `[addr_lo] [addr_hi]` | Jump to absolute address           |
| `$F1`         | *(reserved)*            | —                   |                                     |
| `$F2`         | `SSP_CTRL_CALL`         | `[addr_lo] [addr_hi]` | Call sub-sound-string              |
| `$F3`–`$FE`   | *(reserved)*            | —                   |                                     |
| `$FF`         | `SSP_CTRL_END`          | —                   | Return from sub-string or stop channel |

Opcode names use 1-based channel/slot suffixes (`_1`–`_5`, `_45`) to match
user-facing channel numbering. Internally `scc.asm` uses 0-based indexing.

---

## 4. Opcode Details

### 4.1 PSG Register Write (`$00`–`$0F`)

```
[reg 0-15] [data]
```

Calls `PSG_Write(reg, data)` immediately. Processing continues in the same frame.
Uses AY-3-8910 register layout:

| Reg | Symbol          | Description               |
|-----|-----------------|---------------------------|
| 0   | `PSG_CH_A_FINE`   | Channel A frequency low   |
| 1   | `PSG_CH_A_COARSE` | Channel A frequency high  |
| 2   | `PSG_CH_B_FINE`   | Channel B frequency low   |
| 3   | `PSG_CH_B_COARSE` | Channel B frequency high  |
| 4   | `PSG_CH_C_FINE`   | Channel C frequency low   |
| 5   | `PSG_CH_C_COARSE` | Channel C frequency high  |
| 6   | `PSG_NOISE_FREQ`  | Noise frequency (0–31)    |
| 7   | `PSG_MIXER`       | Mixer control — **always write bits 7–6 = `10`** |
| 8   | `PSG_CH_A_VOL`    | Channel A volume (0–15)   |
| 9   | `PSG_CH_B_VOL`    | Channel B volume (0–15)   |
| 10  | `PSG_CH_C_VOL`    | Channel C volume (0–15)   |
| 11  | `PSG_ENV_FINE`    | Envelope period low       |
| 12  | `PSG_ENV_COARSE`  | Envelope period high      |
| 13  | `PSG_ENV_SHAPE`   | Envelope shape            |

**Mixer safety:** Always set bit 7 = 1, bit 6 = 0 (Port B output, Port A input).
Failing to do this can interfere with MSX joystick hardware.

Predefined mixer constants:

| Constant        | Value  | Effect                          |
|-----------------|--------|---------------------------------|
| `_MIX_nnn_TTT`  | `$B8`  | All 3 tone channels ON          |
| `_MIX_NNN_ttt`  | `$87`  | All 3 noise channels ON         |
| `_MIX_nnN_TTt`  | `$B1`  | Tone B+C, Noise A               |
| `_MIX_Nnn_Ttt`  | `$9B`  | Tone C, Noise C                 |
| `_MIX_Nnn_ttt`  | `$9F`  | Noise C only                    |
| `_MIX_nnN_Ttt`  | `$B3`  | Noise A, Tone C                 |
| `_MIX_nnn_tTt`  | `$BA`  | Tone A+C                        |

### 4.2 PPI Keyclick (`$40`)

```
[$40]
```

Toggles bit 7 of PPI Port C (MSX keyclick speaker). Creates a sharp ~6 ms
transient useful for percussion attacks. No extra bytes. Continues immediately.

### 4.3 SCC Waveform Load (`$10`–`$13`)

```
[$10/$11/$12/$13] [ptr_lo] [ptr_hi]
```

Reads a 16-bit little-endian pointer to a 32-byte signed waveform buffer and
calls `SCC_Set_Waveform(slot, ptr)`. The implementation uses 32× `ldi` (not
`ldir`) for performance. Continues immediately in the same frame.

- `WAVE_1` / `WAVE_2` / `WAVE_3` → slots 0–2 (independent per channel)
- `WAVE_45` → slot 3 (shared by SCC channels 4 and 5)

### 4.4 SCC Frequency (`$14`–`$18`)

```
[$14–$18] [fine] [coarse]
```

Sets a 12-bit period for SCC channels 1–5. Calls `SCC_Set_Frequency(ch, period)`.
Same period formula as PSG: `period = 111860.8 / Hz`. PSG note constants
(`NOTE_C4`, `NOTE_A4`, etc.) work directly. Also stores the frequency in
`SCC_LastSetFreq` for the LFO to use as a base. Continues immediately.

### 4.5 SCC Volume (`$19`–`$1D`)

```
[$19–$1D] [vol]
```

Sets volume 0–15 for SCC channels 1–5. Calls `SCC_Set_Volume(ch, vol)`.
Continues immediately.

### 4.6 WAIT (`$80`–`$BF`)

```
[10nnnnnn]
```

Pauses channel processing. Encoded wait duration:

| Bits 5–0 (`nnnnnn`) | Frames waited |
|---------------------|---------------|
| `000000`            | 1 frame       |
| `000001`            | 2 frames      |
| `111111`            | 64 frames     |

Formula: **frames = (nnnnnn) + 1**.

Use the `_FRAME` macro for 1-frame waits, or `_FRAMES N` for N frames (N = 1–64).

### 4.7 GOTO (`$F0`)

```
[$F0] [addr_lo] [addr_hi]
```

Reads a 16-bit little-endian address and sets PTR to it. Execution continues
immediately from the target address **in the same frame**. No frame consumed.
Do not use to jump out of a sub-string — that corrupts the return stack.

### 4.8 CALL (`$F2`)

```
[$F2] [addr_lo] [addr_hi]
```

Pushes the return address (byte after the 3-byte CALL instruction) onto the
channel's call stack, then jumps to the target. Execution continues immediately
from the sub-string **in the same frame**. Maximum nesting = `SSP_STACK_DEPTH`
(default 8). Overflow is not detected.

### 4.9 END (`$FF`)

```
[$FF]
```

- **Stack not empty:** Pop return address, resume caller in same frame. No frame consumed.
- **Stack empty:** Set channel status to IDLE. Processing stops.

### 4.10 AUTO_MORPH (`$D0`–`$D3`)

```
[$D0–$D3] [ptr_lo] [ptr_hi] [speed]
```

Starts background waveform morphing via `SCC_Start_Auto_Morph(slot, target, speed)`.
Each tick, every byte of the current waveform is stepped ±1 toward the target.
Morphing runs in `SCC_Update`, called once per frame after all SSP channels.

**Speed parameter:** `0` = stop; `1`–`255` = number of morph steps applied per frame
(`SCC_Morph_Waveform` is called `speed` times per frame, each call stepping every
sample ±1 toward the target).

**1-frame delay:** The active flag is initialised to `2` on setup. On the first
`SCC_Update` call, the flag is lowered to `1` and the morph step is skipped.
The first actual morph occurs on the **second frame**. This prevents a CPU spike
when a waveform load (`WAVE_x`) and `AUTO_MORPH` fire in the same frame.

Morphing stops automatically when the waveform matches the target. To restart
or redirect, issue a new `AUTO_MORPH` opcode.

### 4.11 AUTO_VOL (`$D4`–`$D8`)

```
[$D4–$D8] [target] [speed]
```

Starts background volume fade via `SCC_Start_Auto_Volume(ch, target, speed)`.
Each tick, the current volume is stepped ±1 toward `target` (0–15).
Runs in `SCC_Update`.

**Speed parameter:** `0` = update every frame; `N` = update every N+1 frames
(counter-based). **Note:** these are the original counter semantics — different from
AUTO_MORPH and AUTO_FREQ which use step-size-per-frame semantics.

Stops automatically when current volume equals target.

### 4.12 LFO Frequency Vibrato (`$D9`–`$DD`)

```
[$D9–$DD] [depth] [step]
```

Starts a triangular LFO on the frequency period of SCC channels 1–5.
Runs every frame in `SCC_Update`.

**Parameters:**
- `depth` — oscillation amplitude in frequency period units (unsigned, 1–255). Set 0 to disable.
- `step` — amount added/subtracted per frame (unsigned, 1–255).

**Behaviour:** A signed `state` register oscillates between `−depth` and `+depth`.
Each frame: `state += update`, where `update = ±step`. When `state` reaches a
boundary, `update` reverses sign and `state` is clamped. The applied frequency
is `LastSetFreq + state`, so `SCC_FREQ_x` must be issued first to establish a
base frequency.

Example: `depth=2, step=1` → period sequence: 0, +1, +2, +1, 0, −1, −2, −1, 0 …
(8-frame full cycle). `depth=4, step=2` → same period, double amplitude.

Setting `depth=0` disables the LFO for that channel.

### 4.13 AUTO_FREQ (`$DE`–`$E2`)

```
[$DE–$E2] [target_lo] [target_hi] [speed]
```

Starts background frequency glide (portamento) via `SCC_Start_Auto_Freq(ch, target, speed)`.
Each frame the channel's base period (`SCC_LastSetFreq`) is stepped toward `target` by
`speed` units. Runs in `SCC_Update` **before** LFO, so LFO vibrato applies on top of
the moving base period throughout the glide.

**Parameters:**
- `target` — 12-bit destination period (little-endian, same format as `NOTE_xx` constants)
- `speed` — `0` = stop glide; `1`–`255` = step size per frame

**MSX period inversion:** Lower period value = higher pitch. Direction is handled
automatically: if current > target the period is decremented (pitch rises); if
current < target the period is incremented (pitch falls). Clamped to target on
overshoot.

**1-frame delay:** Same Active=2 sentinel as AUTO_MORPH — the first update frame
is skipped to prevent a double-write on the same frame as the triggering note.

**Cancellation:** An explicit `SCC_FREQ_x` opcode (or `SCC_CH_x_NOTE_VOL`) cancels
the active glide for that channel. LFO is unaffected and continues vibrating around
the newly set frequency.

**Tandem model:** AUTO_FREQ and LFO_FREQ are fully independent. AUTO_FREQ moves
`SCC_LastSetFreq`; LFO reads the updated `SCC_LastSetFreq` and adds its signed offset
on top. After AUTO_FREQ reaches its target and deactivates, LFO continues vibrating
around that target period.

Example:
```asm
    SCC_CH_3_NOTE_VOL  NOTE_As3, 5          ; Start note at A#3
    SCC_CH_3_AUTO_FREQ NOTE_B3, 1           ; Glide up to B3 at 1 step/frame (~27 frames)
    SCC_CH_3_LFO_FREQ  2, 1                 ; Vibrato continues independently
```

---

## 5. Control Flow and Timing

```
Frame N:   Execute opcodes A, B, C ... until WAIT → channel WAITING
Frame N+1: Decrement wait counter; if 0 → PLAYING, execute opcodes D, E ...
```

Control opcodes (GOTO, CALL, END-with-return) do not consume frame time.
Multiple hardware writes (PSG, SCC freq/vol/wave) can occur in one frame.

**Typical pattern:**
```asm
    SCC_CH_1_NOTE_VOL NOTE_A4, 15   ; Set freq + vol (same frame)
    _FRAME                          ; Wait 1 frame → next note starts next frame
```

---

## 6. RAM Layout

```
SSP_RAM_BASE     equ $E000
SSP_STACK_DEPTH  equ 8                         ; Configurable
SSP_CHANNEL_SIZE equ 7 + (SSP_STACK_DEPTH * 2) ; = 23 bytes per channel
; Total: 8 × 23 = 184 bytes  ($E000–$E0B7)
```

### Channel Structure (23 bytes)

| Offset | Size | Field        | Values / Notes                              |
|--------|------|--------------|---------------------------------------------|
| +0     | 1    | `STATUS`     | 0 = IDLE, 1 = PLAYING, 2 = WAITING         |
| +1     | 2    | `PTR`        | Current read pointer (little-endian)        |
| +3     | 2    | `START`      | Start address (reference; not auto-restart) |
| +5     | 1    | `WAIT_COUNT` | Frames remaining; counts down to 0          |
| +6     | 1    | `STACK_PTR`  | Call stack depth (0 = empty)                |
| +7     | 16   | `STACK`      | Return addresses (8 × 2 bytes, little-endian) |

### Channel Base Addresses (SSP_STACK_DEPTH = 8)

| Channel | Base    | End     |
|---------|---------|---------|
| 0       | `$E000` | `$E016` |
| 1       | `$E017` | `$E02D` |
| 2       | `$E02E` | `$E044` |
| 3       | `$E045` | `$E05B` |
| 4       | `$E05C` | `$E072` |
| 5       | `$E073` | `$E089` |
| 6       | `$E08A` | `$E0A0` |
| 7       | `$E0A1` | `$E0B7` |

Channel addresses are looked up from `SSP_Channel_Offsets` (a 16-byte table of
pre-calculated addresses) to avoid multiplication at runtime. Changing
`SSP_STACK_DEPTH` recompiles the table and all offsets automatically.

---

## 7. API Reference

### `SSP_Init`
Clear all 8 channels to IDLE. Call once at startup.  
Does **not** initialise PSG or SCC hardware — call those separately.  
Preserves: BC, HL.

### `SSP_Start_SoundString`
```
Input:  A = channel (0–7)
        HL = address of sound string
```
Sets STATUS=PLAYING, PTR=HL, START=HL, WAIT_COUNT=0, STACK_PTR=0.  
If A ≥ 8: no-op. Replaces any currently playing string on that channel.

### `SSP_Update_SoundString`
```
Input:  none
Output: none
Preserves: AF, BC, DE, HL
```
Call **once per frame** from the VSYNC handler. Processes all 8 channels
in order (0–7), then calls `SCC_Update` for background SCC effects.

### `SSP_Stop_SoundString`
```
Input:  A = channel (0–7), or $FF to stop all channels
```
Sets STATUS=IDLE, STACK_PTR=0. If A=$FF, also calls `PSG_Stop` and `SCC_Stop`
to silence hardware immediately.  
Preserves: BC, DE, HL.

---

## 8. Convenience Macros

### Control Flow

| Macro              | Expands to                                         | Description            |
|--------------------|----------------------------------------------------|------------------------|
| `_FRAME`           | `db $80`                                           | Wait 1 frame           |
| `_FRAMES N`        | `db $80 \| ((N-1) & $3F)`                          | Wait N frames (1–64)   |
| `_RETURN`          | `db $FF`                                           | End / return           |
| `_GOTO addr`       | `db $F0, addr & $FF, addr >> 8`                    | Jump to address        |
| `_CALL addr`       | `db $F2, addr & $FF, addr >> 8`                    | Call sub-string        |

### PSG Note Writes

| Macro                       | Expands to                                     |
|-----------------------------|------------------------------------------------|
| `PSG_CH_A_NOTE note`        | `db PSG_CH_A_FINE, note & $FF`  `db PSG_CH_A_COARSE, note >> 8` |
| `PSG_CH_B_NOTE note`        | same for channel B                             |
| `PSG_CH_C_NOTE note`        | same for channel C                             |
| `PSG_CH_A_NOTE_VOL note, v` | note write + `db PSG_CH_A_VOL, v`              |
| `PSG_CH_B_NOTE_VOL note, v` | note write + `db PSG_CH_B_VOL, v`              |
| `PSG_CH_C_NOTE_VOL note, v` | note write + `db PSG_CH_C_VOL, v`              |

### SCC Hardware

| Macro                        | Expands to                                    |
|------------------------------|-----------------------------------------------|
| `SCC_CH_1_NOTE note`         | `db $14, note & $FF, note >> 8`               |
| `SCC_CH_2_NOTE note`         | `db $15, note & $FF, note >> 8`               |
| `SCC_CH_3_NOTE note`         | `db $16, ...`                                 |
| `SCC_CH_4_NOTE note`         | `db $17, ...`                                 |
| `SCC_CH_5_NOTE note`         | `db $18, ...`                                 |
| `SCC_CH_1_NOTE_VOL note, v`  | freq write + `db $19, v`                      |
| `SCC_CH_2_NOTE_VOL note, v`  | freq write + `db $1A, v`                      |
| `SCC_CH_3_NOTE_VOL note, v`  | freq write + `db $1B, v`                      |
| `SCC_CH_4_NOTE_VOL note, v`  | freq write + `db $1C, v`                      |
| `SCC_CH_5_NOTE_VOL note, v`  | freq write + `db $1D, v`                      |
| `SCC_CH_1_WAVE ptr`          | `db $10, ptr & $FF, ptr >> 8`                 |
| `SCC_CH_2_WAVE ptr`          | `db $11, ...`                                 |
| `SCC_CH_3_WAVE ptr`          | `db $12, ...`                                 |
| `SCC_CH_4_WAVE ptr`          | `db $13, ...` (slot 3, shared ch 4+5)         |

### SCC Orchestration

| Macro                           | Expands to                                 |
|---------------------------------|--------------------------------------------|
| `SCC_CH_1_AUTO_MORPH ptr, spd`  | `db $D0, ptr & $FF, ptr >> 8, spd`         |
| `SCC_CH_2_AUTO_MORPH ptr, spd`  | `db $D1, ...`                              |
| `SCC_CH_3_AUTO_MORPH ptr, spd`  | `db $D2, ...`                              |
| `SCC_CH_4_AUTO_MORPH ptr, spd`  | `db $D3, ...` (slot 3)                     |
| `SCC_CH_1_AUTO_VOL tgt, spd`    | `db $D4, tgt, spd`                         |
| `SCC_CH_2_AUTO_VOL tgt, spd`    | `db $D5, tgt, spd`                         |
| `SCC_CH_3_AUTO_VOL tgt, spd`    | `db $D6, tgt, spd`                         |
| `SCC_CH_4_AUTO_VOL tgt, spd`    | `db $D7, tgt, spd`                         |
| `SCC_CH_5_AUTO_VOL tgt, spd`    | `db $D8, tgt, spd`                         |
| `SCC_CH_1_LFO_FREQ depth, step` | `db $D9, depth, step`                      |
| `SCC_CH_2_LFO_FREQ depth, step` | `db $DA, depth, step`                      |
| `SCC_CH_3_LFO_FREQ depth, step` | `db $DB, depth, step`                      |
| `SCC_CH_4_LFO_FREQ depth, step` | `db $DC, depth, step`                      |
| `SCC_CH_5_LFO_FREQ depth, step` | `db $DD, depth, step`                      |
| `SCC_CH_1_AUTO_FREQ tgt, spd`   | `db $DE, tgt & $FF, tgt >> 8, spd`         |
| `SCC_CH_2_AUTO_FREQ tgt, spd`   | `db $DF, tgt & $FF, tgt >> 8, spd`         |
| `SCC_CH_3_AUTO_FREQ tgt, spd`   | `db $E0, tgt & $FF, tgt >> 8, spd`         |
| `SCC_CH_4_AUTO_FREQ tgt, spd`   | `db $E1, tgt & $FF, tgt >> 8, spd`         |
| `SCC_CH_5_AUTO_FREQ tgt, spd`   | `db $E2, tgt & $FF, tgt >> 8, spd`         |

---

## 9. Sound String Examples

### Basic PSG melody
```asm
SoundString_Melody:
    db PSG_MIXER, _MIX_nnn_TTT
    PSG_CH_A_NOTE_VOL NOTE_C5, 12
    _FRAMES 8
    PSG_CH_A_NOTE NOTE_E5
    _FRAMES 8
    PSG_CH_A_NOTE NOTE_G5
    _FRAMES 8
    db PSG_CH_A_VOL, 0
    _RETURN
```

### Looping SCC lead with vibrato
```asm
SoundString_Lead:
    SCC_CH_1_WAVE Waveform_Sine         ; Load waveform
    SCC_CH_1_LFO_FREQ 3, 1              ; Vibrato: depth=3, step=1
.loop:
    SCC_CH_1_NOTE_VOL NOTE_A4, 15
    _FRAMES 16
    SCC_CH_1_NOTE NOTE_G4
    _FRAMES 16
    _GOTO .loop
```

### Sub-string drum pattern
```asm
SoundString_Beat:
.loop:
    _CALL SubStr_Kick
    _FRAMES 4
    _CALL SubStr_Snare
    _FRAMES 4
    _GOTO .loop

SubStr_Kick:
    db PSG_MIXER, _MIX_nnN_Ttt
    db PSG_NOISE_FREQ, 2
    db PSG_CH_C_VOL, 15
    _FRAME
    db PSG_CH_C_VOL, 0
    _RETURN

SubStr_Snare:
    db PSG_MIXER, _MIX_nnN_Ttt
    db PSG_NOISE_FREQ, 10
    db PSG_CH_C_VOL, 12
    _FRAME
    db PSG_CH_C_VOL, 0
    _RETURN
```

### SCC waveform morphing
```asm
SoundString_Morph:
    SCC_CH_1_WAVE Waveform_Sine         ; Load starting waveform
    SCC_CH_1_NOTE_VOL NOTE_C4, 15
    _FRAMES 60                          ; Hold 1 second
    SCC_CH_1_AUTO_MORPH Waveform_Square, 1  ; Morph to square, 1 step/frame
    _FRAMES 60                          ; Morph plays out over ~32 frames
    _RETURN
```

---

## 10. Configuration

```asm
SSP_STACK_DEPTH  equ 8    ; Change to reduce/increase call stack depth.
                           ; RAM per channel: 7 + (SSP_STACK_DEPTH * 2) bytes.
                           ; Tested with 4 and 8.
SSP_RAM_BASE     equ $E000 ; Change to relocate SSP RAM block.
```

Changing `SSP_STACK_DEPTH` automatically recompiles `SSP_Channel_Offsets` and
all per-channel RAM address constants — no other code changes needed.

---

## 11. Performance Notes

- **IDLE channel:** ~20 T-states (status check only)
- **WAITING channel:** ~50 T-states (counter decrement)
- **PLAYING channel:** ~100 T-states per opcode parsed
- **SCC waveform load:** 32× `ldi` = 512 T-states (not `ldir`; saves ~160 T-states)
- **AUTO_MORPH:** 32 byte-step comparisons per active slot per tick (~500 T-states)
- **AUTO_FREQ:** 16-bit compare + conditional add/subtract per active channel per tick (~150 T-states)
- **Active=2 first-frame skip** (AUTO_MORPH and AUTO_FREQ) prevents double-write CPU spikes
  on note-on frames.

Frame budget (60 fps NTSC): ~59,659 T-states. The engine is tight but within
budget when all 8 channels are active with SCC effects.
