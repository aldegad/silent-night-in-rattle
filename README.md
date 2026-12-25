<div align="center">

# Silent Night in Rattle

**Pure-Rattle 3D Christmas short films rendered from single standalone binaries with formally proved kernels.**

*0 external 3D engines | 0 downloaded assets | 0 external libraries | Whole-program UB-free verdict*

<br>

<img src="docs/v2-the-sky-was-glass.webp" alt="Lanterns rising to the top of the night sky, revealing it is glass with the bear looking in from outside the snow globe" width="800">

*Silent Night in Rattle v2 (125 s, 1080p 30fps): hundreds of paper lanterns rise until they meet the glass dome of the snow globe, revealing the bear looking in from the room outside.*

</div>

---

## v2 — The Second Film (`v2/`, 125 seconds)

One standalone **7.79 MB** binary written entirely in **Rattle (`.rt`)** renders a 5-act, 19-shot, 125-second 1080p 3D short film to the full *Silent Night* (Gruber, 1818) — geometry, two-level BVH path tracing, glass refraction, optical recursion, temporal denoising, 3D molten-gold calligraphy, and a synthesized full orchestra, choir, organ, and music box.

It reads no image, no 3D mesh, no font, and no audio sample. Everything in the film is pure arithmetic across 14 crates (~33,000 lines of `.rt` + 2,313 lines of formal specs and proofs).

<div align="center">
  <img src="docs/v2-silent-night.webp" alt="A line of molten gold writing Silent Night over the village ice beneath the aurora" width="720">
  <br><sub>Act IV: 3D molten-gold calligraphy lighting the snow and ice directly inside the path-traced world</sub>
</div>

<br>

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/v2-still-train.webp" alt="Steam locomotive bursting out of the tunnel onto a line of molten gold">
      <br><sub>Act II: Locomotive bursting out of the mountain tunnel</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/v2-still-silent-night.webp" alt="Silent Night written in glowing gold over the snowy village">
      <br><sub>Act IV: "Silent Night" written over the village beneath the aurora</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/v2-still-glass.webp" alt="The night sky revealed as glass with the giant bear looking in">
      <br><sub>Act IV climax: the sky turns out to be glass</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/v2-still-finale.webp" alt="Merry Christmas signed in 3D gold calligraphy by Kuma Studio and @darkest_alex">
      <br><sub>Act V finale: 3D gold signature over the recursive valley</sub>
    </td>
  </tr>
</table>

<div align="center">
  <img src="docs/v2-merry-christmas-signed.webp" alt="Merry Christmas and Kuma Studio signature drawn in 3D gold strokes above the snow village" width="720">
  <br><sub>Act V finale: "Merry Christmas" signed in 3D geometry — no 2D overlays or compositing</sub>
</div>

### v2 Measured Numbers

| Metric | Value |
|---|---|
| Output video | `1920x1080`, `30 fps`, 3,750 frames (`125.0 s`), Rec. 709 (`bt709`), 48 kHz 24-bit stereo |
| Standalone binary | `7,793,624 bytes` (`7.79 MB`), zero shared runtime libraries |
| Rays traced | `505,755,100,000` (~505.8 billion rays total across renders; ~326.5 billion in the final 3,750 frames) |
| Procedural scene | ~`16.2M` valley triangles + `593k` music-box triangles (instanced firs and houses counted once) |
| Codebase | 14 Rattle crates (~33,000 lines of `.rt` + 2,313 lines of formal specs and proofs) in [`v2/`](v2/README.md) |
| Formal verification | 26 proved kernels (19 with postconditions), whole-program UB-free verdict, `57/57` planted faults rejected |
| Proof boundary | See [`v2/kernels/PROVED.md`](v2/kernels/PROVED.md) for exact proved vs. tested boundaries and planted-fault log |

---

## v1 — The First Film (root `.`, 25 seconds)

<div align="center">
  <img src="docs/highlight.webp" alt="Camera flying through the glass dome of the snow globe and peering through the cabin window into the recursive room" width="720">
  <br><sub>One continuous 25-second shot entering the snow globe and looking through the cabin window into the room holding the same globe.</sub>
</div>

### What v1 Is

One standalone program (`1.92 MB`) written entirely in **Rattle (`.rt`)** generates the geometry, path-traced lighting, glass refraction, optical recursion, camera motion, temporal denoiser, procedural stroke typeface, and the 25-second *Silent Night* soundtrack (music box, strings, hearth, and room hall).

It reads no image, no 3D mesh, no font, and no audio sample. Everything in the film is pure arithmetic inside these ten crates.

## Optical Recursion, Not Compositing

The camera moves through the glass dome, crosses the snowy village, and looks straight through the cabin window into the room where this very snow globe sits on a wooden table. At the end, the lens pulls back out of that room's window and stands in front of the snowy cabin again.

Nothing is pasted or rendered to a texture: a ray hitting the cabin window pane continues directly into the room scene, which holds the globe, which holds the cabin.

<div align="center">
  <img src="docs/recursion.webp" alt="Camera pulling back from the snow globe through the room window to stand in front of the snowy cabin again" width="720">
</div>

## Stills

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/still-globe.webp" alt="Snow globe lit on a wooden table">
      <br><sub>The snow globe on Christmas Eve</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/still-village.webp" alt="Inside the snow globe looking at the Christmas tree and log cabin">
      <br><sub>Inside the glass dome: fir needles, snow, and cabin</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/still-window.webp" alt="Looking through the cabin window at the snow globe inside the room">
      <br><sub>Through the cabin window: the room holding the globe</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/still-table.webp" alt="Wide shot of the snow globe on the table with candles and ornaments">
      <br><sub>Wide finale on the table with procedural brass lettering</sub>
    </td>
  </tr>
</table>

## Measured Numbers

| Metric | Value |
|---|---|
| Output video | `1920x1080`, `30 fps`, 750 frames (`25.0 s`), Rec. 709 (`bt709`), 48 kHz stereo |
| Standalone binary | `1,924,576 bytes` (`1.92 MB`), zero shared runtime libraries |
| Rays traced | `507,182,494,841` (~507.2 billion rays, adaptive ~56 spp average) |
| Procedural scene | `16,059,777` triangles (10.19M snow, 2.45M fir needles), `1,864` spheres, `1,380` snow particles |
| Render time | `4h 50m` on a single 16-core / 32-thread x86-64 CPU (no GPU) |
| Codebase | 10 Rattle crates (~10,800 lines of `.rt` + 899 lines of formal specs and proofs) |
| Formal verification | 17 proved kernels, whole-program UB-free verdict, `22/22` planted faults rejected by build |

## Crate Architecture (Lowest First)

| Crate | Responsibility |
|---|---|
| `story` | Master timeline synchronizing lighting cues, camera beats, and musical phrasing |
| `letters` | Procedural stroke typeface for the brass nameplate and end card |
| `kernels` | BVH traversal, tile grid, Fresnel split, byte encoding, hashes, noise (formally proved) |
| `maths` | Vectors, sampling distributions, procedural noise |
| `accel` | 8-wide BVH builder |
| `scene` | Procedural fir, log cabin, snow, table, room, lights, and the recursive window portal |
| `render` | Multi-threaded CPU path tracer |
| `post` | Spatial + 5-frame temporal denoiser, bloom, tone curve, PNG and YUV4MPEG2 output |
| `music` | Synthesized music box, strings, hearth crackle, and concert hall reverb |
| `snowglobe` | Camera choreography, end card, and CLI entry point |

`musicbox` renders the standalone audio track, and `kernels_test` cross-checks proved kernels against unproved reference code.
See [`kernels/PROVED.md`](kernels/PROVED.md) for the exact boundary between what is formally proved, what is tested, and all 22 planted faults rejected by the verifier.

## Building

Requires x86-64 Linux with AVX2 and FMA, plus Rattle's compiler sources in `../src/rattle` (commit `3237c1496bb7`).

```bash
# Full verified build (formal proofs + whole-program UB-free verdict)
bazel build //snowglobe:snowglobe

# Fast unproved build for quick visual iteration
tools/fast_build.sh snowglobe music post render scene story letters accel maths kernels

# Plant 22 deliberate mistakes into kernels one at a time; all 22 must be refused
tools/planted.sh
```

## Rendering the Film

```bash
# 1. Path-trace raw light buffers for frames 0..750 (resumable)
snowglobe film 0 750 1920 56 light 27

# 2. Synthesize 25 s of 48 kHz 24-bit stereo audio
snowglobe sound film.wav

# 3. Develop to a Rec. 709 YUV4MPEG2 video stream (RAYS in millions for the end card)
snowglobe develop 0 750 1920 light RAYS -

# Or develop individual PNG stills
snowglobe develop 562 563 1920 light RAYS out
```

`ffmpeg` is used only at the end to mux the raw YUV4MPEG2 stream and WAV audio into an MP4 container.

---

## Companion Pure-Rattle Christmas Films in This Repository

This repository collects our Christmas 2026 pure-Rattle shorts together:

| Folder | Film | Format | Codebase |
|---|---|---|---|
| [`v2/`](v2/README.md) | **Silent Night in Rattle (v2)** — 5-act 19-shot 3D path-traced short with 3D gold calligraphy & full orchestra | `125.0 s`, `1920x1080` 30fps | 14 crates (~33,000 lines `.rt` + 26 proved kernels, `57/57` faults rejected) |
| `.` (root) | **Silent Night in Rattle (v1)** — Recursive snow-globe 3D path-traced short | `25.0 s`, `1920x1080` 30fps | 10 crates (~10,800 lines `.rt` + 17 proved kernels, `22/22` faults rejected) |
| [`claudecy-calligraphy-v1/`](claudecy-calligraphy-v1/README.md) | **Claudecy Calligraphy Christmas (v1)** — 2.5D golden calligraphy & procedural *Deck the Halls* | `38.0 s`, `1920x1080` 30fps | 8 crates (5,665 lines `.rt`) |
| [`claudecy-cinematic-v2/`](claudecy-cinematic-v2/README.md) | **Claudecy 3D Christmas Cinematic (v2)** — 3D path-traced valley (13,839 firs, 74 houses), wireframe breakdown wipe, seamless loop | `46.0 s`, native `16:9` & `9:16` 30fps | 12 crates (12,006 lines `.rt`) |

<div align="center">
  <img src="docs/claudecy-v2-highlight.webp" alt="Golden calligraphy breaking through a wireframe winter world into a 3D snow valley" width="720">
  <br><sub>Claudecy 3D Christmas Cinematic (v2): wireframe portal and 3D calligraphy opening</sub>
</div>

<br>

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/claudecy-v1-still.webp" alt="Claudecy Calligraphy Christmas v1 still">
      <br><sub>Claudecy Calligraphy Christmas (v1, 38s)</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/claudecy-v2-still.webp" alt="Claudecy 3D Christmas Cinematic v2 finale still">
      <br><sub>Claudecy 3D Christmas Cinematic (v2, 46s)</sub>
    </td>
  </tr>
</table>

<div align="center">
  <img src="docs/claudecy-v2-finale.webp" alt="Claudecy waving in front of the golden calligraphy and snowy village in pure Rattle" width="720">
  <br><sub>Claudecy 3D Christmas Cinematic (v2): animated finale and seamless loop closure</sub>
</div>

## License

[MIT](LICENSE)
