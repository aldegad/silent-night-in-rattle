# Claudecy 3D Christmas Cinematic (v2)

A 46-second seamlessly looping 3D path-traced Christmas short written in **pure Rattle (`.rt`)** — 12,006 lines across 12 crates, rendered in native `16:9` (`1920x1080`) and native `9:16` (`1080x1920`) without letterboxing.

- **Output**: `1920x1080` & `1080x1920`, `30 fps`, 1,380 frames (`46.0 s`, seamless loop), Rec. 709 (`bt709`), 48 kHz stereo
- **3D World**: CPU ray-traced winter valley with 13,839 procedural fir trees, 74 village houses, church, arched bridge, frozen lake, aurora, floating golden calligraphy, wireframe-to-render breakdown wipe, and layered character animation
- **Audio**: Standalone procedural Rattle synthesizer (`sound` + `music/`, `-15.3 LUFS`, `-2.3 dBTP`) synchronized to the shared beat table in `story/`
- **Input**: Single character cutout (`ref/winter_pointing.cut2.png`); `ffmpeg` is used only for final MP4 muxing

## Crates

| Crate | Role |
|---|---|
| `story` | Shared beat table and timing cues for video and audio |
| `maths` | Vectors, procedural noise, distributions |
| `accel` | 8-wide BVH ray-triangle intersection |
| `pen`, `letters` | Procedural calligraphy strokes and stroke font for code/credits |
| `picture` | PNG loader |
| `post` | Bloom, tone curve, PNG and raw YUV frame writer |
| `world` | Terrain, 13,839 firs, 74 houses, bridge, aurora, gold strokes, lights, live source-code overlays |
| `figure` | Multi-layer character rigging/motion from the cutout |
| `film` | Camera, ray tracer, point lights, lens/credits, character performance, compositor (`film` binary) |
| `music`, `sound` | Procedural score, foley, reverb, mastering, WAV output (`sound` binary) |

## Building & Local Checks

Requires x86-64 Linux with Rattle compiler binary (`RATTLE`) and standard library sources (`RATTLE_SRC`):

```bash
# Build film and sound binaries
RATTLE=/path/to/rattle-main RATTLE_SRC=/path/to/rattle \
  tools/build.sh film figure world post picture letters pen accel story maths
RATTLE=/path/to/rattle-main RATTLE_SRC=/path/to/rattle \
  tools/build.sh sound music pen story maths

# Verify every line of source code shown on screen exists verbatim in the crates
python3 tools/words.py
```
