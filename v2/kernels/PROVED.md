# What is proved about `kernels`, and about the film program

State of 21:33 on 25 December 2026, for the second film. "Proved" means that `bazel build` of the crate ended with exit
status 0, with no axiom, no hole, no `unsafe` block and no module left out. Such a build checks every statement below
with AnTT's kernel. A verdict is about the sources that it was given: whoever changes one has to build again.

## In one paragraph

Every function of the crate ends and never panics, whatever it is called with. A ray goes through two levels, a tree
over things and then the tree of a thing's model. No ray, NaN and infinite ones included, can make that walk read
outside a list, overflow a stack or go on for ever, and what it says that it met is there. Every pixel belongs to
exactly one tile. The share of the light that a face of glass throws back is between 0 and 1. Light kept in 16 bits is
never an infinity or a NaN, and keeping it a second time doesn't change it. The numbers that a picture's light is
rounded to are written to disk in little room, and read back the same, whatever they are. A picture borrows light only
from its own shot. No tooth of the music box is asked before it has rested. No sample of the sound comes out at the
wrong end of its range.

The film program as a whole, 14 crates and about 33,000 lines, has a verdict: it has no undefined behavior, for any
input and any order in which its threads run. That says nothing about whether its pictures are right, or whether it
panics.

## The number for the end card: 26 verified kernels

These are the functions of `kernels` that the film's program runs, for the pictures and for the sound. It calls them, or
another of these does. Each has a proved contract. For all 26 it says that the function never panics and always returns,
for any arguments. For the first 19 it also says something about the result, which the next section spells out. A star
marks the ten that are new in the second film.

| | |
|---|---|
| with a statement about the result | `Tree::seal`, `Tree::closest`, `Upper::seal` *, `Upper::closest` *, `Grid::new`, `Grid::across`, `Grid::down`, `Grid::tiles`, `Grid::tile`, `optics::share`, `optics::fresnel`, `dice::unit_of`, `half::pack` *, `half::unpack` *, `small::press` *, `small::swell` *, `window::span` *, `Drum::seal` *, `sound::sample` * |
| never panics and always returns, and no more | `Tree::blocked`, `Upper::blocked` *, `tone::byte`, `dice::hash`, `dice::hash2`, `dice::hash3`, `noise::noise3` |

Not counted: eight getters, and `Grid::tile_of`, `Grid::index`, `half::again` and `small::again`, which the film doesn't
call.

## Statement by statement

`#![total]` at the top of `src/lib.rt` makes "never panics, and ends" part of the contract of every function here.

**`tree`**, the tree of one model

- `Tree::seal` takes any five arguments. If it gives a tree, that holds exactly the nodes, packs, root and count that
  went in (`IsSealed`), and it has been checked, which the type itself carries from then on:
  - each child of each node leads to a node or a pack that is there (`Leads`), and goes less far down than the node does
    (`AreAllWoven`), so there is no cycle;
  - no path down the tree has more than 18 nodes (`AreRanked`);
  - each number in a pack is below `count`, or `NOTHING` (`AreTrisKnown`, `AreBallsKnown`).
- `Tree::closest`, for every tree that `seal` gave and every ray: no index is out of range, no more than 126 references
  are ever put off, the walk ends, and the `id` that comes back is below `count` or `NOTHING` (`IsKnown`).
- `Tree::blocked`: the same about the walk. It gives a `bool`, and nothing is stated about which.

**`upper`**, the tree over things, each of which has a place and a model

- `Upper::seal` takes any four arguments. If it gives a set, that holds exactly what went in, and it has been checked:
  each child of each node leads to a node or a thing that is there, and goes less far down; no path has more than 18
  nodes; and each thing's model is one of the `models` that were promised (`AreAllModelled`).
- `Upper::closest`, for every such set, every list of models and every ray: no index is out of range on either level, no
  stack overflows, and the walk ends. It says that it met nothing, or else a thing that is there, whose model is there,
  and a triangle or ball of that model that is there (`IsMet`, `IsThere`). If the list of models is shorter than was
  promised, no ray enters.
- `Upper::blocked`: the same about the walk. Nothing is stated about the `bool` that it gives.
- What the renderer pays for this is one comparison for each ray, of the two numbers of models. No step has a check that
  wasn't there before.

**`film`**, for pictures from 1 by 1 to 65,536 by 65,536

- `Grid::tile(i)`: a tile has at least one pixel and lies in the picture. The pixels in it are exactly those whose tile
  has the number `i`, which is `y / 24 * across + x / 24` (`IsTile`). So each pixel is in one tile and in no other, and
  two threads that work on different tiles never work on the same pixel. It gives nothing only from the number of tiles
  on.
- `Grid::tile_of(x, y)` is that number, and always below the number of tiles.
- `Grid::index(x, y)` is always below `w * h`, and `y * w + x` for a pixel of the picture (`IsPlace`).

**`half`**, light in 16 bits, for any float

- `pack(x)` is never an infinity or a NaN (`IsFiniteHalf`). From 2^-14 to 65,504, and the same below nought, what is
  kept is at most half a step away from `x` and has its sign (`IsNear`). All of `pack` is stated as a formula on the
  bits (`packed`): from 65,504 on it gives 65,504, for a NaN 0, and below 2^-14 it rounds to steps of 2^-24.
- `unpack(h)` is just the number that the pattern stands for, digit by digit (`StandsFor`), and never an infinity or a
  NaN, whatever comes from the disk (`IsFinite`). The patterns that are kept for those elsewhere go on as numbers.
- `pack(unpack(h))` is `h` for every finite pattern. That is the contract of `again`.

**`small`**, numbers written down in little room, such as those of a picture's light, for any list of numbers of 16 bits

- What `press` writes, `swell` reads back the same: for every list, and for every `near` and `wide`, which say how far
  back in the list the neighbours are that foretell a number. That is the contract of `again`, which does the one after
  the other: `result ≡ Some at`.
- What stands in the bytes is stated too (`Tells`). All of them together are one large number, lowest digits first. In
  it there is a word for each number of the list (`tell`), about how far that is (`folded`) from what its neighbours
  foretell (`foretold`). `swell` gives the list for any bytes that tell it like this.
- `swell` gives an answer for any bytes at all, and neither panics nor goes on for ever. So a file that is damaged or
  cut short can't stop the film. That it notices the damage isn't stated, and it doesn't always.

**`window`**, for any four numbers

- `span(here, first, end, reach)`: if `here` is in the shot, the pictures that it gives are exactly those of the shot
  that are at most `reach` away. `here` is one of them, and there are no more than `2 * reach + 1` (`IsSpan`). If `here`
  isn't in the shot, there are none.

**`drum`**, the cylinder of the music box

- `Drum::seal` takes any four arguments. If it gives a cylinder, that holds the pins that went in, and it has been
  checked: every pin asks a tooth that is there, within the turn (`AreThere`); no pin comes before the one ahead of it
  (`AreOrdered`); from one pin of a tooth to a later one there are at least `rest` ticks (`AreRested`), and so there are
  from any pin of a tooth to each of them in the next turn (`AreRestedRound`). The film's cylinder has 152 pins, 45
  teeth, 168 ticks in a turn, and a rest of 4 ticks, which is a third of a bar.

**`sound`**, for any float of 64 bits

- `sample(steps)`: whoever reads the three bytes as a signed number of 24 bits gets `steps` rounded to the nearest whole
  number, if there is room for that, and otherwise the end of the range that is nearest to it (`IsHeld`). For a NaN it
  is 0.

**`optics`**, for any three floats, NaN and infinities too

- `share(x)` is from 0 to 1 and never a NaN (`IsShare`).
- `fresnel(c, a, b)`: `back` is from 0 to 1, `through` is the float `1 - back` and also from 0 to 1 (`IsSplit`), and
  `cos` is from 0 to 1. The film uses `back`, for its panes. If the numbers make no sense, such as 0 over 0, `back` is 1
  and `through` is 0. (That last sentence is what the code does and a test shows. It isn't in the contract.)

**`tone`**: `byte(v, dither)` gives a byte for any two floats, and never panics. Which byte isn't stated.

**`dice`**: `unit_of(x)` is at least 0 and below 1 for all of the 2^32 values of `x` (`IsUnit`). The hashes never panic.

**`noise`**: `noise3(p)` gives a float for any three floats, and never panics. Its value isn't stated.

## What isn't proved

- That `closest` finds the nearest thing, on either level, or that `blocked` finds one if there is one. The tests of
  boxes, triangles and balls, and the step from the set into a model's own measures, are arithmetic that no contract
  describes. Nor is it stated that `blocked` passes over things that cast no shadow. All of this is tested: see below.
- That `fresnel` is Fresnel's law, that the bytes are the right ones, or that the noise is Perlin's.
- That below 2^-14 `pack` picks the nearest pattern. The contract gives the formula, and the test says it's the nearest.
- The rounding before `press`. The film leaves out the last two of a half's ten digits for light, and the last one for
  distances (`night::reel::keep`). What is proved begins with the numbers that remain.
- That a damaged file of light is noticed. `swell` may read other numbers from it, and the film would show them. Nor is
  it stated how much room `press` saves.
- That the shading is right, all of it: materials, lamps, snow, glass, water and the way light is gathered. Nor that the
  noise remover (`post::quiet`) keeps what should be kept. These were tried and looked at, and nothing about them is
  proved, but that they have no undefined behavior.
- That the fast build and the proved build make the same pictures. Tried with the sources of build D on 61 pictures,
  they were the same byte for byte: 49 single ones from all over the film (320 wide, 2 samples), and 12 that borrow
  light from their neighbours (240 wide, 2 samples). Pictures 12, 1340, 1440 and 2600 of the film, developed at full
  size by L and by the fast build from the same sources, were the same too.
- That the shot's first and last picture, the pins, or the samples are the right ones before they come to a kernel.
- Anything about the other crates but that they have no undefined behavior.
- How long anything takes, and that the stack and the memory suffice. A proved program may still abort for want of them.

## What is tested

`kernels_test` asks the kernels and something simpler the same questions. Its run of 11:40 found nothing wrong:

- **A model's tree.** 200,000 rays went through 300 triangles and 40 balls, and each of those was also asked by itself,
  in floats of 64 bits. 72,986 rays met something. What `closest` and `blocked` said was right for all of them. (What a
  ray meets or misses by less than a five-hundredth isn't judged, as the floats of the walk are shorter.) In a thicket
  of 800,000 triangles both were compared with the unproved walk of the first film's renderer: 184,708 rays, NaN and
  infinite ones among them, 0 different.
- **Both levels.** Sets of 0, 1, 7 and 700 things of three models, against asking the tree of each thing's model by
  itself: 488,192 walks, 0 different. 46,320 met something and 41,261 a shadow. Things that cast none are among them,
  and so are NaN and infinite rays. A set with a model that isn't there is refused, and with too few models nothing is
  met.
- **`half`.** All 65,536 patterns stand for what the book says. For 20,000,000 floats no neighbour was nearer. In one
  more run all 2^32 floats went through `pack` and through the function that the film had before. They differ for
  infinities and numbers from 1e30 up, which were 0 and are now 65,504, for -0, and for one pair near 3e-8 that the
  earlier function rounded the wrong way.
- **`small`.** 20,000 lists with 3,469,898 numbers, smooth, rough and thin ones, half of them with odd distances to the
  neighbours, came back the same. 100,000 times `swell` got damaged bytes, the first part of a file, nonsense, or was
  asked for more numbers than there were. It always answered: 74,784 times that something is wrong, and 24,008 times
  with other numbers. 22 pictures' light from the film came back the same, and took 0.8 % less room than with the
  function that the film had before.
- **`window`.** 67,392 choices of the four numbers, against picking the pictures one by one, 0 wrong.
- **`drum`.** Eight cylinders that are good or bad for a known reason, 0 wrong.
- **`sound`.** All 2^24 whole steps, the same with 0.49 more, and numbers that are far too loud, 0 wrong.
- **`film`.** 3,680 tiles, with each pixel in exactly one.
- **`optics`, `tone` and `dice`** against the formulas from before, in 2,000,000 rounds, 0 different. `noise3` hasn't
  changed since the first film, when 3,006,840 of its values were compared bit by bit with the earlier ones, 0
  different.

**In the film.** With `half`, `window`, `drum` and `sound` from `kernels` and without them, the program made the same
light for pictures 511 to 520, across a cut, and 3746 to 3749, byte for byte (240 wide, 2 samples). The music box has
the same 152 pins, and four of them moved by 0.0000001 bar. With and without `upper` three views of the valley were the
same, byte for byte (640 wide, 4 samples).

## The film program

`bazel build //night:night` builds the program in the Rust dialect with a verdict. Its 14 crates are `night`, `world`,
`props`, `music`, `story`, `air`, `post`, `render`, `stage`, `letters`, `craft`, `accel`, `maths` and `kernels`.

**The film was made with eleven builds of the program, one after the other**, as the first finished pictures showed
faults that were mended while the rest was still being filmed, and as a wish came in that evening. What had been filmed
well wasn't filmed again, but where the new things can be seen.

- D began. In the room about the globe it left patches of light on a cup and a plate, so the noise remover of E smooths
  more where there are few samples.
- H lays steam and haze over blurred rims without single dots, has a round point of the pen, and holds the final music.
- I mends the light of one picture, 3187, that was darker than its neighbours, and lets the golden line in the room go
  to dust, where it had broken into small blocks.
- J does the same for the long line beside the last words.
- L does it for the rest of the line in the room, and lays the turns of the line round the last wheel of the music box
  one before the other, where they had been in one place.
- M lets sparks fade that come right before the lens. Two of them had looked like thick rods, in eight pictures of the
  room. Those pictures were made again later.
- N brings in what was asked for last: the bear remade after a drawing, KUMA STUDIO over the station and in the brass
  plate of the globe, a keyboard and a mouse on the sill, and the signature under the last words.
- O asks the lamps beside the bear far more often. The cells that say which lamps a point asks had been too large there:
  a lamp right before the toy's face was asked twice in a thousand times, and now it is two times in three. Before, its
  wool had been dark and rough.
- P lets the signature begin a quarter of a second earlier and the picture stay bright 0.7 seconds longer, so that the
  names can be read.
- Q does for two more pictures, 3228 and 3292, what I did for 3187: the wood behind the globe had gone darker there and
  come back at once. And the paper of the lantern that goes up from the bear's paws has the same shine all over now: as
  it rose out of the small cells that O had made about the bear, a line had run down it in five pictures, 2743 to 2747.
  This build can do all of the film alone, the light too.

Each build has its own proof and its own verdict, about its own sources. For each of them `bazel build //night:night`
ended with exit status 0.

| | sources of | what it did in the film | source files | size of the program |
|---|---|---|---|---|
| D | 14:02 | filmed 0-149, 866-995, 1730-1883, 2010-2324, 2547-2679 | 170 | 6,589,856 bytes |
| E | 14:21 | filmed 657-865, 996-1040, 2325-2501, 2790-2856, 3145-3180, 3436-3496, 3580-3599 | 170 | 6,589,856 bytes |
| H | 15:54 | developed 0-149, 866-1040, 1730-1883, 2010-2324, 2547-2679, 3145-3180, 3436-3449 | 163 | 7,738,880 bytes |
| I | 16:33 | filmed 2857-2869, 3181-3194; developed 657-865, 3450-3496, 3580-3599 | 163 | 7,743,416 bytes |
| J | 17:05 | filmed 516-589; developed 2325-2501, 2790-2856 | 163 | 7,743,416 bytes |
| L | 17:30 | filmed 150-515, 590-656, 1564-1699, 2995-3074, 3195-3219, 3497-3579; developed 150-656, 1564-1699, 2857-2869, 2995-3074, 3181-3219, 3497-3579 | 163 | 7,743,416 bytes |
| M | 17:59 | nothing that is in the film as it is now | 163 | 7,743,416 bytes |
| N | 18:47 | filmed 1041-1223 | 163 | 7,785,000 bytes |
| O | 19:07 | filmed 1314-1439, 3231-3290, 3294-3435 | 163 | 7,793,624 bytes |
| P | 19:23 | filmed 1884-1977, 2754-2789, 3600-3749; developed 1314-1439 | 163 | 7,793,624 bytes |
| Q | 20:10 | filmed 1224-1313, 1440-1563, 1700-1729, 1978-2009, 2502-2546, 2680-2753, 2870-2994, 3075-3144, 3220-3230, 3291-3293; developed 1041-1313, 1440-1563, 1700-1729, 1884-2009, 2502-2546, 2680-2789, 2870-2994, 3075-3144, 3220-3435, 3600-3749 | 163 | 7,793,624 bytes |

SHA-256 of the list of the sums of the sources, and of the program:

```
D  sources  dcfe295a652532f69a3bf6b67ce9bdce43ae3ce04dc9ba9f5f8dc8657d551396
D  program  8c815822ad091f57817e072c420ce2fbeab100555cf9f577b988d0e506913093
E  sources  f8beef8cacb3d96bcbd96ee495ad6efa8bb2c11d33c1848b3deceb77733fd81d
E  program  b69405e9562ede4972aad017d11801d3db81a1da75015942fa28384e30bdfc2d
H  sources  588bb0285d7e2996762893d1f801cf0651e846a4cf6c3514282289908d97321d
H  program  85874f2949c638d3f46d0df03f978255c8616fd334277df088f7641d28769756
I  sources  c6ac61a30f1f1c79a80dd34542b34cacd7bb268f33b66b3aa44a680a7be5e47f
I  program  c1ea78fb0b3a2bec1840a814848db5639a993518bee840e06dc466a855b3ecd1
J  sources  1057cc8b15e3a316f3864be4bf87baedc930e14190a604548aac38606cccc6fc
J  program  cf6986e93b5f0310137f8b40c0c223a3e034dc26fde74828739b543e9c15559b
L  sources  06c8eff80006087ba2b5c393ff1a15218879ad94ac48f4ad35609b36a5e69cd7
L  program  939e91817b0be3f91ba0d5a0c387e4bad003684a9499be6e708104d1904a2af5
M  sources  11b70a5d9319d19c10acc719c3c2f9b0c32ecc11c00c31447717c0c91cba8506
M  program  095a7546d983e8fed3c1c2bca320cd4d8eb19b1e0fc65484e8ed03afb2f6240e
N  sources  ca4cd1ff520d94ce81edd206b76e0aad14102272f1567e76cb16493c7cc3c96f
N  program  ce44c1783dc0329ac9dfc3bc735b8f197cd03a3c2905ac0c64942b9547119650
O  sources  04f1d9f5966b1d4456c17beed6986a9839bed80a9725bb521793ce8128935c90
O  program  b270a37ce21531aa522740d698fb07d01c3921759a00b2155b5d27e934bb1d63
P  sources  87b600448cd01163d5c3bdc37f4d22c7ef76db68b82281b318665064e6afda2c
P  program  15896dab5f106dc947537206a74c0e486090dedc422fa3de6e8a48e6be0e376b
Q  sources  d73df03c0ef7f265a35377ce3c5376c4c40992d64fd1408ac1d0f553e73aa26f
Q  program  4ed59b21da59f001993f5f4115ed5f4b55923a561341921baecf67aeeaf8b905
```

What a repair wasn't meant to change should come out the same by each of them. That isn't proved. It was tried: seven
pictures from three shots by D and E, nine from nine shots by E and L, and ten from ten shots by L and M (200 wide, 8
samples), had the same files of light, byte for byte. So had three pictures of the last shot by I and L (200 wide, 4
samples), twelve pictures from ten shots by O and P, and fifteen from ten shots by P and Q (200 wide, 8 samples). Two
pictures differed, and were meant to: 3602 by O and P, where the signature begins, and 2700 by P and Q, with the paper
lantern. From N on there are more lamps in the world, so another lamp is asked and most pictures have other grain: of 33
pictures by L and by O, 5 were the same. Those of the others that show none of the new things differed by 6 steps of 255
or less in most, and by 15 in one, with both blurred a little. Of the pictures of the film developed at full size from
the same light, eight were the same byte for byte by H and L, and eleven by L and M. Developing 3250 to 3318 by L and by
M gave the same but for 3304 to 3311, the eight that M mends. All builds from H to Q write the same sound.

By Rattle's own account (`docs/THREAT_MODEL.md`, `docs/GUIDE.md`), this is what that means:

- Every run of the executable has no undefined behavior, for any input and any order of its threads. In particular no
  code reads or writes outside a list, uses memory that was given back, or has two threads race for the same place.
- It may still panic, run for ever, run out of memory or stack, or make the wrong picture.
- The program has no foreign code and lists no axiom, so the verdict is the full one, about the bytes of the executable
  and not only about the compiler's intermediate code.
- Taken on trust: AnTT, which checks the proofs; the front end, from source to intermediate code; the definitions of
  what the machine, Linux and the language do; the contracts of the standard library as statements (they are proved);
  the `rattle` executable itself, which was built without a verdict; and Bazel. The processor has to have AVX2 and FMA.

One proof stands outside `kernels`: in `craft`, that the tree that a model shows is its own (`craft/proofs/Lib.antt`).
`Upper::closest` asks for that.

## Mistakes planted

`tools/planted.sh` puts one mistake at a time into a copy of the crate and builds it. The copy without a mistake passes,
and all 57 with one are refused: the 22 of the first film, planted again, and 35 new ones. The whole output is in
`planted.log` beside this file. The names are those of the goals that were left open. A star marks a goal that is proved
by hand in `proofs/`, where the proof no longer fits.

| mistake | what is wrong | build | what it couldn't prove |
|---|---|---|---|
| `none` | nothing: the crate as it is, which has to pass | passes |  |
| `stack_one_short` | the stack has 125 places | refused | `tree-descend-lanes-preserved` *<br>`tree-descend: in_bounds-stack`<br>`tree-descend: in_bounds-stack-2`<br>`tree-drop_far: in_bounds-reach`<br>`tree-impl-Tree-blocked: in_bounds-stack` |
| `cycle` | a node may lead back to itself or to one before it | refused | `tree-rank_of: returns` |
| `child_past_the_end` | a child may be one past the last node | refused | `tree-rank_of: in_bounds-rank`<br>`tree-rank_of: returns` |
| `pack_past_the_end` | a reference may be one past the last pack of triangles | refused | `tree-rank_of: returns` |
| `depth_unchecked` | a path may be of any length | refused | `tree-ranks-nodes-preserved` *<br>`tree-ranks: overflow_add-deref_mut` |
| `seven_children_checked` | the last child of each node isn't looked at | refused | `tree-ranks-nodes-preserved` * |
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
| `model_past_the_end` | a thing's model may be one past the last | refused | `upper-impl-Upper-seal: spots-preserved` |
| `last_thing_unchecked` | nobody looks at the model of the last thing | refused | `upper-impl-Upper-seal-invariant_of-result` * |
| `thing_past_the_end` | a reference may be one past the last thing | refused | `upper-impl-Upper-seal-invariant_of-result` * |
| `balls_let_in` | a reference may be to a pack of balls, of which there are none on this level | refused | `upper-impl-Upper-seal-invariant_of-result` * |
| `upper_root_unchecked` | the root may lead anywhere | refused | `upper-impl-Upper-seal-invariant_of-result` * |
| `models_uncounted` | a ray may be sent through a shorter list of models than the one that was promised | refused | `upper-impl-Upper-closest: walk-init` |
| `shadow_models_uncounted` | the same for a shadow ray | refused | `upper-impl-Upper-blocked: walk-init` |
| `upper_pop_when_empty` | the walk doesn't stop when nothing is put off | refused | `upper-impl-Upper-closest-walk-smaller-2` *<br>`upper-impl-Upper-closest: overflow_sub-top`<br>`upper-impl-Upper-closest: walk-preserved-2` |
| `upper_same_node_again` | the walk stays where it is, and never ends | refused | `upper-impl-Upper-closest-walk-preserved` *<br>`upper-impl-Upper-closest-walk-smaller` * |
| `upper_shadow_pop_when_empty` | a shadow ray's walk doesn't stop when nothing is put off | refused | `upper-impl-Upper-blocked-walk-smaller-2` *<br>`upper-impl-Upper-blocked: overflow_sub-top`<br>`upper-impl-Upper-blocked: walk-preserved-2` |
| `wrong_thing` | a hit gets the next thing's number | refused | `upper-impl-Upper-closest: returns-then-t-near`<br>`upper-impl-Upper-closest: returns-then-top-eq0`<br>`upper-impl-Upper-closest: walk-preserved-2` |
| `wrong_model` | a ray that comes to a thing looks at the first model instead of the thing's | refused | `upper-impl-Upper-closest: returns-then-t-near`<br>`upper-impl-Upper-closest: returns-then-top-eq0`<br>`upper-impl-Upper-closest: walk-preserved-2` |
| `past_the_cut` | a picture borrows from the next shot, which then shines through before the cut | refused | `window-span: overflow_add-to`<br>`window-span: overflow_add-to-2`<br>`window-span: returns-clause-inside` |
| `one_too_few` | the last of those that may lend is left out, which can be the picture itself | refused | `window-span: returns-clause-inside` |
| `infinite_light` | light just above the largest that has room becomes an infinity | refused | `half-pack_size: returns-then-size-ge947912704-clause-is`<br>`half-pack_size: returns-then-size-ge947912704-clause-finite` |
| `nan_to_light` | what isn't a number becomes the brightest light there is | refused | `half-pack: returns-clause-is` |
| `cut_off` | light is cut off and not rounded, so each time it is kept it gets darker | refused | `half-pack_size: returns-then-size-ge947912704-clause-is` |
| `one_place_off` | faint light comes back wrong | refused | `half-unpack-overflow_add-result-2` *<br>`half-unpack-overflow_add-result-3` *<br>`half-unpack-returns-clause-stands` * |
| `endless_from_a_disk` | a damaged file may bring an infinity back, and from there it spreads over the whole picture | refused | `half-unpack-returns-then-size-ge1024-clause-stands` *<br>`half-unpack: returns-then-size-ge31744-clause-stands`<br>`half-unpack: returns-then-size-ge31744-clause-finite` |
| `no_rest` | a tooth may be asked a tick before it has rested | refused | `drum-impl-Drum-seal-pins-preserved` * |
| `no_rest_round` | a tooth may be asked at the end of one turn and at once again in the next | refused | `drum-impl-Drum-seal-overflow_add-start` (not asked any more)<br>`drum-impl-Drum-seal-pins-preserved` * |
| `tooth_past_the_comb` | a pin may ask for one tooth more than there are | refused | `drum-impl-Drum-seal-pins-preserved` *<br>`drum-impl-Drum-seal: in_bounds-value-2`<br>`drum-impl-Drum-seal: in_bounds-value-3`<br>`drum-impl-Drum-seal: in_bounds-value-4`<br>`drum-impl-Drum-seal: in_bounds-value-5` |
| `pin_past_the_turn` | a pin may stand where the next turn has begun | refused | `drum-impl-Drum-seal-pins-preserved` * |
| `out_of_order` | a pin may come before the one ahead of it | refused | `drum-impl-Drum-seal-pins-preserved` * |
| `loud_turns_over` | a sample one step too loud comes out at the other end of the range | refused | `sound-sample: returns-clause-is` |
| `nan_is_a_bang` | what isn't a number is as loud as can be | refused | `sound-sample: returns-clause-is`<br>`sound-sample: returns-clause-quiet` |
| `bytes_turned_round` | the high byte goes first | refused | `sound-sample: returns-clause-is` |
| `full_word_cut_short` | of a number that is written out in full, only the last digits are read | refused | `small-read-numbers-preserved` * |
| `full_word_too_soon` | a word with twenty noughts is written as a short one, and read as one in full | refused | `small-write-numbers-preserved` * |
| `too_little_held` | a long word doesn't fit in what is held, so its end is read as noughts | refused | `small-fill-overflow_add-held` *<br>`small-fill-bytes-preserved` *<br>`small-fill: returns` |
| `last_byte_left_out` | the digits that don't fill a byte are lost | refused | `small-write-returns` * |
| `neighbours_mixed_up` | the reader takes the one above for the one on the left | refused | `small-gather-numbers-preserved` * |
| `other_corner` | the reader looks at another neighbour than the writer did | refused | `small-swell: returns-in_err-zs`<br>`small-swell: returns` |
| `one_off_below` | a number below what was foretold comes back one too high, and the crate may panic | refused | `small-unfold: overflow_add-d`<br>`small-unfold: returns` |
| `damaged_file_stops_it` | noughts without an end, as in a file that was cut short, stop the film | refused | `small-read-returns-then-q-gt20` (not asked any more)<br>`small-read-numbers-preserved` *<br>`small-read: overflow_shr-held`<br>`small-read: overflow_sub-count`<br>`small-read: overflow_sub-count-2` |

**Mistakes that no contract speaks about.** The other half of the truth is that a proved build lets such ones pass. Here
are five, and what finds them is only the test:

| mistake | what is wrong | build | `kernels_test` |
|---|---|---|---|
| `none` | nothing: the crate as it is, which has to pass | passes | nothing found |
| `nothing_is_met` | no ray ever meets a triangle, so every picture is empty | passes | found<br>thicket: 22951 of 60000 rays differ, 22951 hit<br>thicket, short rays: 1811 of 60000 rays differ, 1811 hit<br>strange rays: 58 of 1536 rays differ, 58 hit |
| `thin_things_cast_shadows` | what shouldn't cast a shadow casts one | passes | found<br>things: 5059 of 488192 walks differ from asking each, 46320 hit, 41261 dark |
| `size_forgotten` | how far off a hit is gets told in the model's own measure | passes | found<br>things: 46320 of 488192 walks differ from asking each, 46320 hit, 41261 dark |
| `turned_wrong` | a ray enters each model from the wrong side | passes | found<br>things: 65584 of 488192 walks differ from asking each, 36723 hit, 41261 dark |
| `half_as_bright` | white becomes grey | passes | found<br>optics, tone and dice: 1827495 differences in 2000000 rounds |

## Numbers

| | |
|---|---|
| proved build of `kernels` after a change in it, the standard library's proofs at hand | 4 to 24 s |
| the same with the proofs of the standard library, once | 3 to 6 min |
| proved build of the film program | 24 s to 3 min 8 s, by what has changed and how busy the machine is |
| all 57 mistakes, the copy without one, and the tests | 7 min, and 14 min with the standard library's proofs before them |
| code of `kernels` (`src/`), with contracts and comments | 1,327 lines |
| what the contracts mean (`specs/`) | 438 lines |
| proofs (`proofs/`) | 1,872 lines |
| `Tree::seal` for 800,000 triangles | 24 to 28 ms |
| a whole picture into 16 bits and back, 1920 by 1080, one thread | 9 to 14 ms, 8 to 10 ms |
| `small`: the light of a picture written down and read back, 960 by 540, one thread | 11 to 17 ms, 9 to 13 ms |

All with 8 jobs or fewer on a PC with a Ryzen 9 9950X3D, which others used too.

**What the proved walk costs.** `kernels::upper` against the unproved walk that it took the place of, in the sources of
10:15: a picture of the valley 640 wide, 6 samples, 6 threads, four runs each, taken in turns. Processor seconds for the
light alone, the best run and the mean:

| second of the film | before | with `kernels::upper` |
|---|---|---|
| 50 | 10.75, 11.06 | 10.37, 11.01 |
| 75 | 10.89, 12.37 | 11.02, 12.14 |
| 100 | 13.03, 13.70 | 12.05, 13.93 |

In all that is 3.5 % less by the best runs and 0.2 % less by the mean, so no difference stands out from the noise.

**What the proof costs the whole program.** An earlier proved build against the fast one, from the same sources of
11:54: one picture 960 wide with 6 samples and 8 threads, in turns, on a busy machine. Processor seconds for the whole
run of the program:

| second of the film | proved build | fast build |
|---|---|---|
| 7 | 22.7, 22.8 | 22.9, 23.3 |
| 100 | 20.4, 21.1, 23.9 | 21.7, 22.8, 23.4 |

No difference stands out from the noise here either.

## How to repeat it

```sh
bazel build --jobs=8 --local_resources=cpu=8 //kernels:kernels        # proves the crate
bazel build --jobs=8 --local_resources=cpu=8 //night:night            # proves and builds the film program
tools/planted.sh                                                      # plants the mistakes
tools/fast_build.sh kernels_test maths kernels && $OUT/kernels_test   # compares, and times the walks
```

Go by Bazel's exit status. `MODULE.bazel` wants Rattle's sources at `../src/rattle`.

## Where the ideas come from

Rattle's example `examples/ray_tracer` was read for how to state a walk with a stack and how to prove that it ends. It
limits the steps of a ray and gives up beyond that. Here the code, the statements and the proofs are new: each node has
a rank, a child's is lower, and a walk ends because each step replaces a reference by at most eight that weigh a ninth
of it each. The tree over things is held to the very same statements as a model's tree, with its things in the place of
packs, so both walks end for the same reason. The words in which `small` tells numbers are Rice's codes with the
foretelling of JPEG-LS (Weinberger, Seroussi and Sapiro, 2000). The statement about them and its proof were written for
this film.
