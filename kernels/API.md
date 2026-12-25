# How to call `kernels`

Plain Rattle, no dependencies but `std`. No function has a `requires`, so code in the Rust dialect can call all of
them, with any arguments, also in a proved build. Fast build: put `kernels` below `maths` in the list, as in
`tools/fast_build.sh snowglobe music post render scene letters accel maths kernels story`.

The signatures below are final. What is proved: see `PROVED.md`.

## The proved build of the whole film program

```sh
bazel build --jobs=10 --local_resources=cpu=10 //snowglobe:snowglobe     # then bazel-bin/snowglobe/snowglobe reel ...
```

Each crate has a `BUILD.bazel`. The build takes 12 to 35 s once the standard library has been proved. Its executable
makes the same light, pictures and sound as the fast build's, byte for byte, and is as fast. The end card alone differs:
it prints the size of the program that develops it. A crate that starts to use another needs it in its `deps`, and a
crate with constants made by another crate's `const fn` (such as `v3`) needs `const_eval = True`.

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
800,000 triangles. Derives: `Drop` only, no `Clone` (wrap it in an `Arc` or tell me if you need one).

The hits are the same bits as those of `accel` before: 0 of 184,708 rays differ, NaN and infinite ones included. Both
walks are as fast as before in the film. Since 22:45 `blocked` goes to the nearest box first. The bench is in
`PROVED.md`.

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
