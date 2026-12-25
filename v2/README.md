# Silent Night in Rattle, the second film

A short film for Christmas, 125 seconds at 1920 by 1080 and 30 pictures a second, to the whole of "Silent Night" (Gruber,
1818). One program, written in Rattle alone, makes the set, the light, the camera, the darkroom, the letters and the
orchestra. There is no engine under it, and it reads no picture, model, font or sound: everything is arithmetic in
these files.

It is drawn with one stroke. A line of molten gold flies past the lens, winds itself round the key of a music box and
turns it. It dances on the pins of the tune and runs through the wheels, the last of which becomes the driving wheel of
an engine. It lies down as the rail on which that engine bursts out of a hill, weaves through the arches of a viaduct,
skims the ice, and winds round a small bear that comes to a village with a lantern. It lights the lanes door by door,
follows the skates, ties the roofs together, and climbs a tree to light its star. It sets the clock of the church going,
winds about the bell and pours itself into its ornaments; the bell is struck, and the gold writes "Silent Night" over
the ice in a round hand. The northern lights open, and the bear lets its lantern go. Hundreds follow it, up to the end of
the sky, which turns out to be glass. Beyond it a giant of the same bear looks in. Line and lens go out through the
glass, over the sill and through the window, and rise over the same village once more, where the line writes the last
words.

The bear is Kuma Studio's, made after a drawing of it. The studio's name is on a bridge of the music box, over the station
and in the brass beneath the globe, and after the last words the line signs the film: Kuma Studio, @darkest_alex, and
the bear's face in a few strokes. All of it is stuff in the world like everything else, and nothing is laid over a picture.

The globe on the sill holds the world of the film, and that world holds the room with the globe. A ray that meets the
glass goes on in the smaller world; nothing is pasted there.

## The crates, lowest first

| crate | what it does |
|---|---|
| `kernels` | the walks through both trees, tiles, windows of pictures, Fresnel's shares, bytes, halves, the packer, hashes, noise: plain Rattle with proofs |
| `story` | when everything happens, in bars and beats, for the picture and the music alike |
| `maths` | vectors, poses, sample points, noise |
| `accel` | builds the trees of boxes, eight to a node: one for each model, and one over all that stand in the world |
| `letters` | a typeface of strokes for the name plates, and a round hand for the line: splines, weight, order and speed of the strokes |
| `craft` | the workbench: sheets, lathes, tubes, wrapped shapes, fur, ink, the bell's ornaments, and the kinds of stuff things are made of |
| `stage` | a set: things and where they stand while the shutter is open, their looks, the lamps, the sky, the globe |
| `props` | the models: music box, engine and coaches, railway, bear, lanterns, skaters, room, houses, church, firs |
| `render` | follows the light |
| `post` | takes out the noise over space and over thirteen pictures, with bright things before the focus as a layer of their own; bloom, tone curve, PNG, video stream |
| `air` | what hangs in the air: haze, beams, steam, snow, sparks, stars; how it lies on rims that the lens has blurred |
| `world` | the acts: what stands and moves where, the shots, and what the air is like |
| `music` | the music box, the orchestra, the choir, the bell, the sounds of things, the halls they stand in |
| `night` | the program |

`storycheck`, `postcheck` and `kernels_test` are small programs that try the parts out. What is proved, what isn't, and
which planted mistakes the build refuses: `kernels/PROVED.md`.

## Building

It needs x86-64 Linux with AVX2 and FMA, and Rattle's sources in `../src/rattle`, at commit 3237c1496bb7.

```
bazel build //night:night                         # with proofs and a verdict on the whole program
tools/fast_build.sh night world air post render props stage craft letters accel music maths story kernels   # without, for quick looks
tools/planted.sh                                  # plants mistakes in `kernels`, one at a time; all must be refused
```

## Making the film

```
night room 0 3750 1 32                            # how much room the lens has in every picture
night pen                                         # when the pen sets out on each stroke of the two written lines
night quick 960 12 32 out 36.5 104.4 118:125:0.5  # single pictures, finished at once
night light 0 3750 1920 8 32 light                # the light of each picture; can be broken off and taken up again
tools/film.sh DIR 1920 8 4 8                      # the same shot by shot, four at a time, eight threads each
night develop 0 3750 1 32 light                   # a YUV4MPEG2 stream, Rec. 709, to standard output
night develop 3290 3291 1 32 light out            # or pictures, as PNG
night sound film.wav 8                            # the sound, 48 kHz, 24 bits
```

The light takes hours and the development about a second a picture, so the haze, the glow, the snow in the air and the
colours can be tried as often as one likes. ffmpeg only packs the stream and the sound into an MP4.
