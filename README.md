# Silent Night in Rattle

A short film: a snow globe on Christmas Eve, 25 seconds at 1920 by 1080 and 30 pictures a second, in one shot. One
program, written in Rattle alone, makes the set, the light, the camera, the darkroom, the letters and the music.
There is no engine under it, and it reads no picture, model, font or sound: everything is arithmetic in these files.

The lens goes through the glass, up to the window of the cabin, and sees through it the room where this globe stands
on a table. At the end it leaves that room by its window, and stands in front of the cabin again. Nothing is pasted
there: a ray that meets the pane goes on in the room, which holds the globe, which holds the cabin.

## The crates, lowest first

| crate | what it does |
|---|---|
| `story` | when everything happens, for the picture and the music alike |
| `letters` | a typeface of strokes for the brass plate and the end card |
| `kernels` | the walk through the tree, tiles, Fresnel's shares, bytes, hashes, noise: plain Rattle with proofs |
| `maths` | vectors, sample points, noise |
| `accel` | builds the tree of boxes, eight to a node |
| `scene` | the set: fir, cabin, snow, table, room, lights, and the window that leads into the room |
| `render` | the path tracer |
| `post` | takes out the noise, over space and over five pictures; bloom, tone curve, PNG, video stream |
| `music` | the music box, the strings, the hearth, the hall |
| `snowglobe` | the camera, the end card and the program |

`musicbox` writes the sound alone, and `kernels_test` compares the kernels with the unproved code they replaced.
What is proved, what isn't, and which planted mistakes the build refuses: `kernels/PROVED.md`.

## Building

It needs x86-64 Linux with AVX2 and FMA, and Rattle's sources in `../src/rattle`, at commit 3237c1496bb7.

```
bazel build //snowglobe:snowglobe      # with proofs and a verdict on the whole program
tools/fast_build.sh snowglobe music post render scene story letters accel maths kernels     # without, for quick looks
tools/planted.sh                       # plants 22 mistakes in `kernels`, one at a time; all must be refused
```

## Making the film

```
snowglobe film 0 750 1920 56 light 27           # the light of each picture, kept in light/; can be broken off and taken up
snowglobe sound film.wav                        # 25 s, 48 kHz, 24 bits
snowglobe develop 0 750 1920 light RAYS -       # a YUV4MPEG2 stream, Rec. 709; RAYS is in millions, for the end card
snowglobe develop 562 563 1920 light RAYS out   # or pictures, as PNG
```

ffmpeg only packs the stream and the sound into an MP4.
