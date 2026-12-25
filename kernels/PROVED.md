# What is proved about `kernels`, and about the film program

State of 23:18 on 24 December 2026, and of 00:16 on the 25th for the film program (see "The last build"). "Proved"
means that `bazel build` of the crate ended with exit status 0, with no axiom, no hole, no `unsafe` block and no module
left out. Such a build checks every statement below with AnTT's kernel.

## In one paragraph

Every function of the crate ends and never panics, whatever it is called with. No ray, NaN and infinite ones
included, can make the walk through the tree read outside a list, overflow its stack or go on for ever. Every pixel
belongs to exactly one tile. The shares into which glass divides light are between 0 and 1. The film program as a
whole, ten crates and about 10,800 lines, has a verdict: it has no undefined behavior, for any input and any order
in which its threads run. That says nothing about whether its pictures are right, or whether it panics.

## The number on the end card: 17 verified kernels

These are the functions of `kernels` that run in the film, called by it or by another of them, without the getters.
Each has a proved contract. For all 17 it says that the function never panics and always returns, for any arguments.
For the first 11 it also says something about the result, which the next section spells out.

| | |
|---|---|
| with a statement about the result | `Tree::seal`, `Tree::closest`, `Grid::new`, `Grid::across`, `Grid::down`, `Grid::tiles`, `Grid::tile`, `Grid::index`, `optics::share`, `optics::fresnel`, `dice::unit_of` |
| never panics and always returns, and no more | `Tree::blocked`, `tone::byte`, `dice::hash`, `dice::hash2`, `dice::hash3`, `noise::noise3` |

The crate has 23 public functions. The other six are five getters of `Tree`, and `Grid::tile_of`, which the film doesn't
call.

## Statement by statement

`#![total]` at the top of `src/lib.rt` makes "never panics, and ends" part of the contract of every function here.

**`tree`**

- `Tree::seal` takes any five arguments. If it gives a tree, that holds exactly the nodes, packs, root and count that
  went in (`IsSealed`), and it has been checked, which the type itself carries from then on:
  - each child of each node leads to a node or a pack that is there (`Leads`), and goes less far down than the node
    does (`AreAllWoven`), so there is no cycle;
  - no path down the tree has more than 18 nodes (`AreRanked`);
  - each number in a pack is below `count`, or `NOTHING` (`AreTrisKnown`, `AreBallsKnown`).
- `Tree::closest`, for every tree that `seal` gave and every ray: no index is out of range, no more than 126
  references are ever put off, the walk ends, and the `id` that comes back is below `count` or `NOTHING` (`IsKnown`).
- `Tree::blocked`: the same about the walk. It gives a `bool`, and nothing is stated about which.

**`film`**, for pictures from 1 by 1 to 65,536 by 65,536

- `Grid::tile(i)`: a tile has at least one pixel and lies in the picture. The pixels in it are exactly those whose
  tile has the number `i`, which is `y / 24 * across + x / 24` (`IsTile`). So each pixel is in one tile and in no
  other, and two threads that work on different tiles never work on the same pixel. It gives nothing only from the
  number of tiles on.
- `Grid::tile_of(x, y)` is that number, and always below the number of tiles.
- `Grid::index(x, y)` is always below `w * h`, and `y * w + x` for a pixel of the picture (`IsPlace`).

**`optics`**, for any three floats, NaN and infinities too

- `share(x)` is from 0 to 1 and never a NaN (`IsShare`).
- `fresnel(c, a, b)`: `back` is from 0 to 1, `through` is the float `1 - back` and also from 0 to 1 (`IsSplit`), and
  `cos` is from 0 to 1. If the numbers make no sense, such as 0 over 0, `back` is 1 and `through` is 0. (That last
  sentence is what the code does and a test shows. It isn't in the contract.)

**`tone`**: `byte(v, dither)` gives a byte for any two floats, and never panics. Which byte isn't stated.

**`dice`**: `unit_of(x)` is at least 0 and below 1 for all of the 2^32 values of `x` (`IsUnit`). The hashes never panic.

**`noise`**: `noise3(p)` gives a float for any three floats, and never panics. Its value isn't stated.

## What isn't proved

- That `closest` finds the nearest primitive, or that `blocked` finds one if there is one. The tests of boxes,
  triangles and balls are arithmetic that no contract describes. A test program, `kernels_test`, compares both with the
  walk that the renderer had before: 184,708 rays, 0 different.
- That `fresnel` is Fresnel's law, that the bytes are the right ones, or that the noise is Perlin's. The same program
  compares `optics`, `tone` and `dice` with the formulas from before in 2,000,000 rounds, 0 different. Another run
  compared 3,006,840 values of `noise3` with the old one, bit by bit, 0 different.
- Anything about the other nine crates but that they have no undefined behavior.
- How long anything takes, and that the stack and the memory suffice. A proved program may still abort for want of them.

## The film program

`bazel build //snowglobe:snowglobe` builds the program in the Rust dialect with a verdict. Its ten crates are
`story`, `letters`, `kernels`, `maths`, `accel`, `scene`, `render`, `post`, `music` and `snowglobe`. By Rattle's own
account (`docs/THREAT_MODEL.md`, `docs/GUIDE.md`), this is what that means:

- Every run of the executable has no undefined behavior, for any input and any order of its threads. In particular no
  code reads or writes outside a list, uses memory that was given back, or has two threads race for the same place.
- It may still panic, run for ever, run out of memory or stack, or make the wrong picture.
- The program has no foreign code and lists no axiom, so the verdict is the full one, about the bytes of the
  executable and not only about the compiler's intermediate code.
- Taken on trust: AnTT, which checks the proofs; the front end, from source to intermediate code; the definitions of
  what the machine, Linux and the language do; the contracts of the standard library as statements (they are proved);
  the `rattle` executable itself, which was built without a verdict; and Bazel. The processor has to have AVX2 and FMA.

## Mistakes planted

`tools/planted.sh` puts one mistake at a time into a copy of the crate and builds it. The copy without a mistake
passes, and all 22 with one are refused. The whole output is in `planted.log` beside this file. The names are those of
the goals that were left open. A star marks a goal that is proved by hand in `proofs/`, where the proof no longer fits.

| mistake | what is wrong | build | what it couldn't prove |
|---|---|---|---|
| `none` | nothing: the crate as it is, which has to pass | passes |  |
| `stack_one_short` | the stack has 125 places | refused | `tree-descend-lanes-preserved` *<br>`tree-descend: in_bounds-stack`<br>`tree-descend: in_bounds-stack-2`<br>`tree-drop_far: in_bounds-reach`<br>`tree-impl-Tree-blocked: in_bounds-stack` |
| `cycle` | a node may lead back to itself or to one before it | refused | `tree-rank_of: returns` |
| `child_past_the_end` | a child may be one past the last node | refused | `tree-rank_of: in_bounds-rank`<br>`tree-rank_of: returns` |
| `pack_past_the_end` | a reference may be one past the last pack of triangles | refused | `tree-rank_of: returns` |
| `depth_unchecked` | a path may be of any length | refused | `tree-impl-Tree-seal-nodes-preserved` *<br>`tree-impl-Tree-seal: overflow_add-deref_mut` |
| `seven_children_checked` | the last child of each node isn't looked at | refused | `tree-impl-Tree-seal-nodes-preserved` * |
| `root_unchecked` | the root may lead anywhere | refused | `tree-impl-Tree-seal-invariant_of-result` * |
| `number_unchecked` | a primitive's number may be one too high | refused | `tree-are_known: lanes-preserved` |
| `pop_when_empty` | the walk doesn't stop when nothing is put off | refused | `tree-impl-Tree-closest-walk-smaller-2` *<br>`tree-impl-Tree-closest: overflow_sub-top`<br>`tree-impl-Tree-closest: walk-preserved-2` |
| `nearest_put_off_too` | the child that comes next is also put off, so eight are | refused | `tree-descend-lanes-init` *<br>`tree-descend-lanes-preserved` * |
| `same_node_again` | the walk stays where it is, and never ends | refused | `tree-impl-Tree-closest-walk-preserved` *<br>`tree-impl-Tree-closest-walk-smaller` * |
| `shadow_pop_when_empty` | a shadow ray's walk doesn't stop when nothing is put off | refused | `tree-impl-Tree-blocked-walk-smaller-2` *<br>`tree-impl-Tree-blocked: overflow_sub-top`<br>`tree-impl-Tree-blocked: walk-preserved-2` |
| `wrong_number` | a hit gets the next primitive's number | refused | `tree-nearest-lanes-preserved` *<br>`tree-nearest: overflow_add-hit` |
| `tile_too_wide` | a tile takes the first column of the next one, so two threads write a pixel | refused | `film-impl-Grid-tile-returns-clause-first` * |
| `tile_over_the_edge` | the last tiles go on below the picture | refused | `film-impl-Grid-tile-returns-clause-first` * |
| `edge_left_out` | pixels at the right edge are in no tile | refused | `film-impl-Grid-across: returns` |
| `place_past_the_end` | a place may be past the last pixel | refused | `film-impl-Grid-index: returns` |
| `clamp_dropped` | a share may be above 1 | refused | `optics-share: returns` |
| `nan_let_through` | a NaN stays a NaN | refused | `optics-share: returns` |
| `light_made` | more light leaves the glass than came | refused | `optics-fresnel-returns-clause-shares` * |
| `one_bit_too_many` | a number may be as high as 2 | refused | `dice-unit_of-returns` *<br>`dice-unit_of: cast-result` |
| `one_let_in` | a number may be 1 | refused | `dice-unit_of-returns` * |

## Numbers

| | |
|---|---|
| proved build of `kernels` after a change in it, the standard library's proofs at hand | 4 to 19 s |
| the same with the proofs of the standard library, once | 83 s |
| proved build of the film program | 12 to 34 s, by how many crates changed |
| all 22 mistakes and the copy without one | 82 s |
| code of `kernels` (`src/`), with contracts and comments | 705 lines |
| what the contracts mean (`specs/`) | 175 lines |
| proofs (`proofs/`) | 724 lines |

All times are from an AMD Ryzen 9 9950X3D workstation.

**The walk.** A bench of 800,000 thin triangles, in million rays a second. "Before" is the unproved walk that `accel`
had, with the usual check of each index. The first pair of columns is from 21:50, when the machine was quieter, the
second from 22:49, with the present code:

| | before | `kernels` | before | `kernels`, as it is now |
|---|---|---|---|---|
| `closest`, 1 thread | 0.448 | 0.477 | 0.323 | 0.287 |
| `closest`, 8 threads | 4.80 | 4.93 | 3.76 | 3.76 |
| `blocked`, 1 thread | 0.786 | 0.860 | 0.489 | 0.487 |
| `blocked`, 8 threads | 8.39 | 8.89 | 6.62 | 6.02 |

So `closest` is as fast as before, as far as such runs can tell. `blocked` has changed since 21:50: it now goes to the
nearest box first. In this bench, where most shadow rays meet nothing, that is 9 to 14 % slower with 8 threads. On rays
like the film's, with one thread, it took 506 and 521 ns a ray in two runs, instead of 641 and 590 ns. For three whole
pictures of the film the processor time went from 28.8 to 29.5 s, from 31.9 to 30.1 s and from 37.9 to 37.0 s, which is
2 % less in all (best of 3 runs in turns, on a busy machine). The answers are the same.

**The noise.** 25 ns a call instead of 124 ns. With it, two pictures of the film took 0.86 s instead of 1.02 s and
1.17 s instead of 1.31 s (best of 5 runs in turns). A third was disturbed and doesn't count. All three came out as the
same files.

**What didn't help the walk**, so that nobody tries it again: boxes picked by the ray's sign, stacks without branches,
lists in huge pages, and loading ahead of time what was put off. On rays like the film's half of the time is waiting for
memory: 384 ns a ray, and 196 ns when the same ray goes again at once.

**The film program.** Built from the sources of 23:16:50 the proved program has 1,912,304 bytes, and 1,907,392 without
proofs. Both make the same light for pictures 330 and 565 (480 wide), the same PNGs of them, and the same sound, byte
for byte. The eight builds of the 40 minutes before made the same light as well, and the one of 23:10 also for picture
700 at 1920 by 1080. Only the end card differs, since it prints the size of the program that develops it. The proved
program is as fast: two pictures (640 wide, 24 samples) took 26.8 and 35.2 s of processor time, and 28.8 and 35.6 s
without proofs (best of 4 runs in turns, build of 23:10).

## The last build

At 00:16 on 25 December the whole program was built and proved once more, because three files of `music` had changed
(`hearth.rt`, `mix.rt`, `score.rt`). Bazel ended with exit status 0. This program has 1,924,576 bytes, sha256
`5bdd61dd3e371fa0c56839c61eda406352f256f3f14c0afde3d7a5e2bf4386cc`. It made the film's sound, developed all of its
pictures, and prints its own size on the end card.

The light of the 750 pictures was traced by the proved program before it (1,912,304 bytes, sha256 `1275a8e4...ebad85a`),
since the render had begun by then. `kernels`, and all else that makes light, is the same in both. As a check the last
program traced pictures 200, 330, 463 and 672 again in the film's quality (1920 by 1080, 56 samples), and each came out
the same, byte for byte.

## How to repeat it

```sh
bazel build --jobs=8 --local_resources=cpu=8 //kernels:kernels        # proves the crate
bazel build --jobs=8 --local_resources=cpu=8 //snowglobe:snowglobe    # proves and builds the film program
tools/planted.sh                                                      # plants the mistakes
tools/fast_build.sh kernels_test maths kernels && $OUT/kernels_test   # compares and times the walks
```

Go by Bazel's exit status (`BAZEL=bazel tools/planted.sh`).

## Where the ideas come from

Rattle's example `examples/ray_tracer` was read for how to state a walk with a stack and how to prove that it ends.
It limits the steps of a ray and gives up beyond that. Here the code, the statements and the proofs are new: each node
has a rank, a child's is lower, and a walk ends because each step replaces a reference by at most eight that weigh a
ninth of it each.
