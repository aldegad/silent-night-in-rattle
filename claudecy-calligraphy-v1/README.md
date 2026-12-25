# Claudecy Calligraphy Christmas (v1)

A 38-second 1080p golden calligraphy Christmas short written in **pure Rattle (`.rt`)** — 5,665 lines across 8 crates, compiled to a single 1.13 MB standalone binary (`golden`).

- **Output**: `1920x1080`, `30 fps`, 1,140 frames (`38.0 s`), Rec. 709 (`bt709`), 48 kHz stereo
- **Audio**: Procedural *Deck the Halls* arrangement (celesta, bells, harp, strings, drums, sleigh bells, pen stroke foley) synthesized directly in Rattle (`music/`), synchronized to the exact stroke beat table in `story/`
- **Input**: Single character cutout (`ref/winter_pointing.cut2.png`); `ffmpeg` is used only to mux raw video + WAV into MP4

## Crates

| Crate | Role |
|---|---|
| `story` | Master beat table shared by stroke animation and music |
| `pen` | Hand-designed centerline and pressure curves for *"Merry Christmas"* |
| `maths` | Vectors, noise, RNG, SIMD helpers |
| `picture` | PNG loader |
| `post` | Bloom, cross-star glare, tone curve, video frame output |
| `night` | Layered 2.5D snowy village backdrop and lighting grid |
| `music` | Procedural synthesis and mastering (`-15.5 LUFS`, `-2.1 dBTP`) |
| `golden` | Camera choreography, stroke renderer, and CLI entry point |

## Building

Requires x86-64 Linux with Rattle compiler binary (`RATTLE`) and standard library sources (`RATTLE_SRC`):

```bash
RATTLE=/path/to/rattle-main RATTLE_SRC=/path/to/rattle \
  tools/build.sh golden music night picture post pen story maths
```
