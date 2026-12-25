#!/usr/bin/env python3
"""mac.py [cargo args..] : quick looks on the Mac. The sources are Rattle in its Rust dialect, so the Mac's own rustc can
compile them too. This copies them to a scratch workspace as .rs files and builds there. The film itself is never made
this way: tools/go.sh builds it with Rattle on x86-64 Linux."""
import os, re, subprocess, sys, pathlib, tempfile
here = pathlib.Path(__file__).resolve().parent.parent
work = pathlib.Path(os.environ.get("MAC_WORK", pathlib.Path(tempfile.gettempdir()) / "rattle-claudecy-xmas-v2"))
crates = {
    "maths": [], "story": ["maths"], "letters": [], "picture": [],
    "pen": ["maths", "story"], "accel": ["maths"], "post": ["maths"],
    "music": ["maths", "story", "pen"],
    "figure": ["maths", "picture", "post", "story"],
    "world": ["maths", "accel", "story", "pen", "letters"],
    "sound": ["maths", "story", "pen", "music"],
    "film": ["maths", "accel", "story", "pen", "letters", "picture", "post", "music", "figure", "world"],
}
def put(p, s):
    p.parent.mkdir(parents=True, exist_ok=True)
    if not p.exists() or p.read_text() != s:
        p.write_text(s)
only = os.environ.get("ONLY", "").split()
have = [c for c in crates if list((here / c / "src").glob("*.rt")) and (not only or c in only)]
put(work / "Cargo.toml", "[workspace]\nresolver = \"2\"\nmembers = [%s]\n[profile.release]\nopt-level = 3\ndebug = false\npanic = \"abort\"\nincremental = true\n" % ", ".join('"%s"' % c for c in have))
for c in have:
    deps = "".join('%s = { path = "../%s" }\n' % (d, d) for d in crates[c] if d in have)
    put(work / c / "Cargo.toml", '[package]\nname = "%s"\nversion = "0.0.0"\nedition = "2024"\n[dependencies]\n%s' % (c, deps))
    names = set()
    for f in sorted((here / c / "src").rglob("*.rt")):
        s = f.read_text().replace("#![dialect(Rust)]\n", "#![feature(portable_simd)]\n#![allow(warnings)]\n")
        out = work / c / "src" / f.relative_to(here / c / "src").with_suffix(".rs")
        names.add(out)
        put(out, s)
    for f in (work / c / "src").rglob("*.rs"):
        if f not in names: f.unlink()
env = dict(os.environ, RUSTC_BOOTSTRAP="1", RUSTFLAGS="-C target-cpu=native")
args = sys.argv[1:] or ["build", "--release"]
sys.exit(subprocess.call(["cargo", *args], cwd=work, env=env))
