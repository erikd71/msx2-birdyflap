# Copilot Instructions — (MSX2, Z80 assembly)

## Critical domain invariants — always apply these

### MSX SCC period is INVERTED
**Lower period value = higher pitch.**
- `NOTE_B3 = $01C5` is a *higher* pitch than `NOTE_As3 = $01E0` because $01C5 < $01E0
- Direction logic for glide/portamento:
  - `current > target` → period too high, pitch too low → **subtract** speed (raise pitch toward target)
  - `current < target` → period too low, pitch too high → **add** speed (lower pitch toward target)
- Always verify direction comments reflect this inversion before finalising any frequency-related code.

### Channel indexing
- SCC channels 1–5 (user-facing) map to indices **0–4** in all RAM arrays
- SSP_RAM_BASE = `$E000` (8 SSP channels × SSP_CHANNEL_SIZE bytes each)
- SCC_RAM_BASE = `$E200`

### Active flag convention (AutoMorph, AutoFreq, etc.)
- `0` = inactive
- `1` = active
- `2` = first-frame-skip (set on setup; lowered to 1 next frame to prevent same-frame double-update)

### Auto-morph and auto-freq speed parameter
- `0` = stop
- `1–255` = step size per frame (not frames between steps)

## Z80 register discipline — enforce before writing any loop

### Register aliasing rule
In any function that uses a register pair as both an **array index** (`add hl, bc`) and a **data destination** (`ld c, (hl)`), always save the index to a separate register or the stack *before* storing data into it.

**Canonical safe pattern for multi-array lookups:**
```z80
; Load lo byte WITHOUT clobbering BC (channel index)
ld hl, SCC_SomeArray_Lo
add hl, bc          ; BC = (0, channel) — still intact
ld a, (hl)          ; save lo byte in A, not C
ld hl, SCC_SomeArray_Hi
add hl, bc          ; BC still = (0, channel)
ld b, (hl)          ; B = hi byte
ld c, a             ; C = lo byte → BC = 16-bit value
```

**Anti-pattern (causes the BC-clobber bug):**
```z80
ld c, (hl)          ; WRONG: clobbers C, BC is no longer (0, channel)
ld hl, SCC_SomeArray_Hi
add hl, bc          ; BUG: BC is now (0, lo_byte), reads wrong address
```

### Carry vs sign flag for direction after `sub`
When computing a direction from `sub` (e.g. `target_u - current_u` to decide increment/decrement), **always use carry, never the sign flag**.

The sign flag gives the wrong answer whenever the gap exceeds 127 unsigned units — it overflows signed 8-bit and flips, silently routing to the wrong branch.

**Carry is always correct:** set when result wrapped (target_u < current_u), clear otherwise.

```z80
; CORRECT — carry survives any gap magnitude
sub d           ; target_u - current_u
jr z,  .equal
jr c,  .decrement   ; target_u < current_u → must decrement
                    ; (no jump = increment)

; WRONG — sign flag lies when gap > 127
sub d
jp m,  .decrement   ; BUG: gap=$7A−$FF=$7B, sign CLEAR despite needing decrement
```

**Concrete failure case:** `current=$7F` (`current_u=$FF`), `target=$F9` (`target_u=$79`), step=2.
`$79 − $FF = $7A` — carry set (correct: decrement), sign clear (wrong: would increment to $81, an instantaneous full-negative-amplitude spike).

### Pre-submit checklist for any new Z80 function
1. List every register used as both an array index and a storage destination
2. Trace the critical path with one concrete example (e.g. channel=2, speed=1, current=$01E0, target=$01C5), showing register contents after each instruction
3. Verify all direction/comparison comments account for MSX period inversion
4. For any `sub`-based direction check: confirm carry flag is used, not sign flag

## SSP opcode space (current allocation)
| Range | Usage |
|-------|-------|
| `$00–$0F` | PSG registers |
| `$10–$1F` | SCC registers |
| `$40` | SSP_PPI_CLICK |
| `$80–$BF` | Wait control bytes (10nnnnnn) |
| `$C0` | SSP_CTRL_END |
| `$C1` | SSP_CTRL_GOTO |
| `$C2` | SSP_CTRL_CALL |
| `$D0–$EF` | SCC orchestration (AUTO_MORPH, AUTO_VOL, LFO_FREQ, AUTO_FREQ) |
| `$E3–$EF` | Available for future orchestration |

## SCC RAM map (SCC_RAM_BASE = $E200)
| Offset | Symbol | Size | Notes |
|--------|--------|------|-------|
| +0 | `SCC_Found_Slot` | 1 | |
| +1 | `SCC_AutoMorph_Active` | 4 | 0=off, 1=active, 2=first-frame-skip |
| +5 | `SCC_AutoMorph_Target_Low` | 4 | |
| +9 | `SCC_AutoMorph_Target_High` | 4 | |
| +13 | `SCC_AutoMorph_Speed` | 4 | step/frame |
| +17 | `SCC_AutoVol_Active` | 5 | |
| +22 | `SCC_AutoVol_Target` | 5 | |
| +27 | `SCC_AutoVol_Speed` | 5 | |
| +32 | `SCC_AutoVol_Counter` | 5 | |
| +37 | `SCC_AutoVol_Current` | 5 | |
| +42 | `SCC_LfoFreq_Depth` | 5 | |
| +47 | `SCC_LfoFreq_Speed` | 5 | |
| +52 | `SCC_LfoFreq_State` | 5 | SIGNED |
| +57 | `SCC_LfoFreq_Update` | 5 | SIGNED ±step |
| +62 | `SCC_LastSetFreq_Lo` | 5 | base period for LFO tandem |
| +67 | `SCC_LastSetFreq_Hi` | 5 | |
| +72 | `SCC_AutoFreq_Active` | 5 | 0=off, 1=active, 2=first-frame-skip |
| +77 | `SCC_AutoFreq_Target_Lo` | 5 | |
| +82 | `SCC_AutoFreq_Target_Hi` | 5 | |
| +87 | `SCC_AutoFreq_Speed` | 5 | step/frame |
| **Total** | | **92 bytes** | next free: $E25C |

## SCC_Update call order (critical for tandem correctness)
```
SCC_Update_Auto_Volume   ; first
SCC_Update_Auto_Freq     ; updates SCC_LastSetFreq (base period)
SCC_Update_LFO_Freq      ; reads updated base, adds signed offset on top
```

## Tandem model (AutoFreq + LFO)
- AutoFreq owns `SCC_LastSetFreq` — it moves the base period toward the target each frame
- LFO adds a signed offset on top of `SCC_LastSetFreq` when writing to hardware
- Both are fully independent: LFO continues vibrating after AutoFreq reaches its target
- An explicit `SCC_Set_Frequency` call cancels AutoFreq but does not affect LFO

## Glass assembler — local label naming
All local labels within a routine **must** include the routine name as a suffix.
Glass assembler scopes local labels (`.name`) per-file, not per-routine, so identical
short names like `.loop` in different routines across the same file will conflict.

```z80
; Correct
SSP_Update_Channel:
.loop_SSP_Update_Channel:
    djnz .loop_SSP_Update_Channel

; Wrong – conflicts with any other .loop label in the same file
SSP_Update_Channel:
.loop:
    djnz .loop
```

This rule applies to **all** assembly source files, not just `ssp.asm`.
