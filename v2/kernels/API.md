# How to call `kernels`

Plain Rattle, no dependencies but `std`. No function has a `requires`, so code in the Rust dialect can call all of
them, with any arguments, also in a proved build. Fast build: put `kernels` last in the list, as in
`tools/fast_build.sh night world props music story air post render stage letters craft accel maths kernels`.

What is proved: see `PROVED.md`.

## The proved build of the whole film program

```sh
bazel build --jobs=8 --local_resources=cpu=8 //night:night     # then bazel-bin/night/night ...
```

Each crate has a `BUILD.bazel`. A crate that starts to use another needs it in its `deps`, and a crate with constants
made by another crate's `const fn` (such as `v3`) needs `const_eval = True`. A type that is given to a `kernels` trait
with a `ghost` member, as `craft::Model` is to `Shape`, needs a `proofs/Lib.antt` with the line
`pub from Rattle.core.specs.Lemmas.Auto use auto as default_tactic`.

## `kernels::noise`

```rust
pub fn noise3(p: [f32; 3]) -> f32;       // the same bits as `maths::noise3` had, NaN and infinities too
```

It works out the eight corners side by side and has no branches: 25 ns a call instead of 124 ns, and 0 of 3,006,840
values differ. It took 15 % off one picture of the film and 10 % off another. `maths::noise3` calls it.

## `kernels::tree`

```rust
pub const LEAF, BALLS, INDEX, NOTHING, DEEPEST, STACK     // as `accel` had them, but STACK is 126
pub struct Node { pub lo: [f32x8; 3], pub hi: [f32x8; 3], pub child: [u32; 8] }                         // Copy
pub struct Tris { pub at: [f32x8; 3], pub e1: [f32x8; 3], pub e2: [f32x8; 3], pub id: [u32; 8] }        // Copy
pub struct Balls { pub at: [f32x8; 3], pub r: f32x8, pub id: [u32; 8] }                                 // Copy
pub struct Hit { pub t: f32, pub u: f32, pub v: f32, pub id: u32 }                                      // Copy

impl Tree {
    pub fn seal(nodes: Vec<Node>, tris: Vec<Tris>, balls: Vec<Balls>, root: u32, count: u32) -> Option<Tree>;
    pub fn closest(&self, o: [f32; 3], d: [f32; 3], near: f32, far: f32) -> Hit;
    pub fn blocked(&self, o: [f32; 3], d: [f32; 3], near: f32, far: f32) -> bool;
    pub fn nodes(&self) -> &[Node];    pub fn tris(&self) -> &[Tris];    pub fn balls(&self) -> &[Balls];
    pub fn root(&self) -> u32;         pub fn count(&self) -> u32;
}
```

How `accel` uses it: it has dropped its own `Node`, `Tris`, `Balls`, `Hit`, `Wide`, `closest` and `blocked`, and has
`pub use kernels::tree::{Node, Tris, Balls, Hit, LEAF, BALLS, INDEX, NOTHING, DEEPEST};`. The builder stays as it is.
At its end:

```rust
let count = (tris.len() + balls.len()) as u32;       // the primitives, not the packs: every id must be below this
let inner = kernels::tree::Tree::seal(nodes, tris, balls, root, count).expect("the builder made a bad tree");
```

`seal` gives `None` if a child's index isn't above its parent's, a reference leads past the end of its list, a path
from the root is longer than `DEEPEST` nodes, or an id is neither below `count` nor `NOTHING`. It takes 20 ms for
800,000 triangles. Derives: `Drop` only, no `Clone` (wrap it in an `Arc` if you need one).

The hits are the same bits as those of `accel` before: 0 of 184,708 rays differ, NaN and infinite ones included. Both
walks go to the nearest box first.

## `kernels::upper`

The walk of a ray through a whole set. `accel::top` builds the tree and `stage::Moment` calls it.

```rust
pub trait Shape { fn tree(&self) -> &Tree; }                    // what has a tree: `craft::Model`
pub struct Spot { pub x: [f32; 4], pub y: [f32; 4], pub z: [f32; 4],        // the x, y and z of s, t, n and at
                  pub size: f32, pub inverse: f32, pub model: u32, pub thin: bool }                      // Copy
pub struct Meet { pub t: f32, pub hit: Hit, pub place: u32 }                                             // Copy

impl Upper {
    pub fn seal(nodes: Vec<Node>, root: u32, spots: Vec<Spot>, models: usize) -> Option<Upper>;
    pub fn closest<M: Shape>(&self, models: &[M], o: [f32; 3], d: [f32; 3], near: f32, far: f32) -> Meet;
    pub fn blocked<M: Shape>(&self, models: &[M], o: [f32; 3], d: [f32; 3], near: f32, far: f32) -> bool;
    pub fn nodes(&self) -> &[Node];    pub fn root(&self) -> u32;
}
```

A child of a node is another node, further on in the list, or `LEAF + i` for the thing `spots[i]`. All eight children
of a node have to lead somewhere: a lane without a thing gets a box that no ray meets and the first child's reference.
`seal` gives `None` for a child that comes before its parent or leads past the end, for a path of more than `DEEPEST`
nodes, and for a thing whose model isn't below `models`. If the list of models is shorter than `models` when a ray
comes, the ray meets nothing. `inverse` is `1.0 / size`. A `thin` thing casts no shadow.

## `kernels::film`

```rust
pub const TILE: usize = 24;    pub const LARGEST: usize = 65_536;
pub struct Rect { pub x0: usize, pub y0: usize, pub x1: usize, pub y1: usize }      // Copy

impl Grid {                                                                         // Copy
    pub fn new(w: usize, h: usize) -> Option<Grid>;    // None for no pixels, or a side above LARGEST
    pub fn across(self) -> usize;    pub fn down(self) -> usize;    pub fn tiles(self) -> usize;
    pub fn tile(self, i: usize) -> Option<Rect>;       // None from `tiles` on
    pub fn tile_of(self, x: usize, y: usize) -> usize;
    pub fn index(self, x: usize, y: usize) -> usize;   // y * w + x inside the picture, and always below w * h
}
```

The order of the tiles is that of `render/src/film.rt`, so its loop becomes `while let Some(r) = grid.tile(next())`.

## `kernels::optics`

```rust
pub struct Split { pub back: f32, pub through: f32, pub cos: f32 }                  // Copy
pub fn share(x: f32) -> f32;                                 // between 0 and 1; a NaN gives 0
pub fn fresnel(c: f32, a: f32, b: f32) -> Split;
```

`back` and `cos` are the same bits as `bsdf::fresnel`'s pair, and `through` is `1.0 - back`. Numbers that make no
sense (a NaN, 0 over 0) give back 1, through 0, cos 0.

## `kernels::tone`

```rust
pub fn byte(v: f32, dither: f32) -> u8;                      // the same byte as `(sat(v) * 255.0 + d) as u8`
```

## `kernels::dice`

```rust
pub fn hash(x: u32) -> u32;    pub fn hash2(x: u32, y: u32) -> u32;    pub fn hash3(x: u32, y: u32, z: u32) -> u32;
pub fn unit_of(x: u32) -> f32;                               // the same bits as `maths`'s
```

## `kernels::window`

```rust
pub fn span(here: usize, first: usize, end: usize, reach: usize) -> (usize, usize);      // from, and one after the last
```

The pictures that `here` may borrow from: those of its shot, `first..end`, that are at most `reach` away. If `here` is
in its shot it's always one of them. Otherwise there are none, and both numbers are `here`.

## `kernels::half`

```rust
pub fn pack(x: f32) -> u16;       // to the nearest, and away from nought if two are as near; never an infinity or a NaN
pub fn unpack(half: u16) -> f32;  // just the number that it stands for; never an infinity or a NaN
pub fn again(half: u16) -> u16;   // pack(unpack(half)): the same again. For the proof, and nothing else calls it
```

What is above 65,504, an infinity too, becomes 65,504, and a NaN becomes 0.

## `kernels::small`

```rust
pub fn press(at: &[u16], near: usize, wide: usize) -> Vec<u8>;                     // writes the numbers down
pub fn swell(raw: &[u8], len: usize, near: usize, wide: usize) -> Option<Vec<u16>>;  // reads `len` numbers back
pub fn again(at: &[u16], near: usize, wide: usize) -> Option<Vec<u16>>;            // one after the other. For the proof
```

`near` is how many places back in the list the neighbour on the left is, and `wide` the one above: 4 and `4 * w` for a
picture with four numbers to a place. Any two will do, but good ones save room. `swell` needs the same two and the
length. It gives `None` when it comes upon bytes that can't be right. Damage may also give other numbers, so whoever has
to know must keep a sum of the file.

## `kernels::drum`

```rust
pub struct Pin { pub at: u32, pub tooth: u32 }                                       // Copy
impl Drum {
    pub fn seal(pins: Vec<Pin>, teeth: usize, turn: u32, rest: u32) -> Option<Drum>;
    pub fn pins(&self) -> &[Pin];
}
```

`None` if a pin comes before the one ahead of it or not before `turn`, asks a tooth that isn't below `teeth`, or asks
one that hasn't rested for `rest` ticks since the last time, be it in this turn or the one before.

## `kernels::sound`

```rust
pub fn sample(steps: f64) -> [u8; 3];     // 24 bits, low byte first; `steps` is the sample times 8,388,607, plus dither
```

Rounded to the nearest step. What is too loud stays at that end of the range, and a NaN is silence.
