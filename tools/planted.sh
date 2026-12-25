#!/bin/bash
# planted.sh [NAME..] : plants one mistake at a time in a copy of `kernels`, and shows that the proved build refuses it.
# Run it in a project that builds. The copies go to planted/NAME/, which it makes and removes. The log is planted.log.
#   BAZEL   how to call Bazel, with its startup options
set -uo pipefail
cd "$(dirname "$0")/.."
BAZEL=${BAZEL:-bazel}
export BAZEL
exec python3 - "$@" <<'EOF'
import os, re, shutil, subprocess, sys, time

# What comes after a step down in `closest`, but not in `blocked`.
NEXT = "                    continue;\n                }\n            } else if at < LEAF + BALLS {\n                let pack"

# name, file, what is there, what is put there instead, what is wrong now
MISTAKES = [
    ("none", "tree.rt", "", "", "nothing: the crate as it is, which has to pass"),
    ("stack_one_short", "tree.rt", "pub const STACK: usize = 7 * DEEPEST;", "pub const STACK: usize = 7 * DEEPEST - 1;",
     "the stack has 125 places"),
    ("cycle", "tree.rt", "if at >= after && at < rank.len() {", "if at < rank.len() {",
     "a node may lead back to itself or to one before it"),
    ("child_past_the_end", "tree.rt", "if at >= after && at < rank.len() {", "if at >= after && at <= rank.len() {",
     "a child may be one past the last node"),
    ("pack_past_the_end", "tree.rt", "if ((at - LEAF) as usize) < tris {", "if ((at - LEAF) as usize) <= tris {",
     "a reference may be one past the last pack of triangles"),
    ("depth_unchecked", "tree.rt", "            if most >= DEEPEST as u8 {\n                return None;\n            }\n", "",
     "a path may be of any length"),
    ("seven_children_checked", "tree.rt", "'lanes: while k < 8 {\n                let it = rank_of", "'lanes: while k < 7 {\n                let it = rank_of",
     "the last child of each node isn't looked at"),
    ("root_unchecked", "tree.rt", "        if root != NOTHING {\n            rank_of(&rank, tris.len(), balls.len(), 0, root)?;\n        }\n", "",
     "the root may lead anywhere"),
    ("number_unchecked", "tree.rt", "if ids[k] >= count && ids[k] != NOTHING {", "if ids[k] > count && ids[k] != NOTHING {",
     "a primitive's number may be one too high"),
    ("pop_when_empty", "tree.rt", "            top = drop_far(&reach, top, hit.t);\n            if top == 0 {\n                return hit;\n            }\n",
     "            top = drop_far(&reach, top, hit.t);\n", "the walk doesn't stop when nothing is put off"),
    ("nearest_put_off_too", "tree.rt", "    let mut nearest = enter[i];\n", "    let mut nearest = enter[i];\n    stack[top] = at;\n    reach[top] = nearest;\n    top += 1;\n",
     "the child that comes next is also put off, so eight are"),
    ("same_node_again", "tree.rt", "(at, top) = descend(&node.child, mask, enter, &mut stack, &mut reach, top);\n" + NEXT,
     "(_, top) = descend(&node.child, mask, enter, &mut stack, &mut reach, top);\n" + NEXT, "the walk stays where it is, and never ends"),
    ("shadow_pop_when_empty", "tree.rt", "            if top == 0 {\n                return false;\n            }\n", "",
     "a shadow ray's walk doesn't stop when nothing is put off"),
    ("wrong_number", "tree.rt", "hit = Hit { t: t[i], u: u[i], v: v[i], id: ids[i] };", "hit = Hit { t: t[i], u: u[i], v: v[i], id: ids[i] + 1 };",
     "a hit gets the next primitive's number"),
    ("tile_too_wide", "film.rt", "x1: (x0 + TILE).min(self.w)", "x1: (x0 + TILE + 1).min(self.w)",
     "a tile takes the first column of the next one, so two threads write a pixel"),
    ("tile_over_the_edge", "film.rt", "y1: (y0 + TILE).min(self.h)", "y1: y0 + TILE",
     "the last tiles go on below the picture"),
    ("edge_left_out", "film.rt", "(self.w + (TILE - 1)) / TILE", "self.w / TILE", "pixels at the right edge are in no tile"),
    ("place_past_the_end", "film.rt", "y.min(self.h - 1) * self.w + x.min(self.w - 1)", "y.min(self.h) * self.w + x.min(self.w - 1)",
     "a place may be past the last pixel"),
    ("clamp_dropped", "optics.rt", "if x < 1.0 { x } else { 1.0 }", "x", "a share may be above 1"),
    ("nan_let_through", "optics.rt", "    if x > 0.0 {\n        if x < 1.0 { x } else { 1.0 }\n    } else {\n        0.0\n    }",
     "    if x < 0.0 {\n        0.0\n    } else if x > 1.0 {\n        1.0\n    } else {\n        x\n    }", "a NaN stays a NaN"),
    ("light_made", "optics.rt", "through: 1.0 - back", "through: 1.0", "more light leaves the glass than came"),
    ("one_bit_too_many", "dice.rt", "(x >> 8) as f32", "(x >> 7) as f32", "a number may be as high as 2"),
    ("one_let_in", "dice.rt", "(1.0 / 16_777_216.0)", "(1.0 / 16_777_215.0)", "a number may be 1"),
]

here = os.getcwd()
wanted = sys.argv[1:]
chosen = [m for m in MISTAKES if not wanted or m[0] in wanted]
top = os.path.join(here, "planted")
shutil.rmtree(top, ignore_errors=True)
log = open(os.path.join(here, "planted.log"), "w")
rows = []

def say(text):
    print(text, flush=True)
    log.write(text + "\n")
    log.flush()

for name, file, old, new, wrong in chosen:
    to = os.path.join(top, name)
    os.makedirs(to)
    for part in ["src", "specs", "proofs"]:
        shutil.copytree(os.path.join(here, "kernels", part), os.path.join(to, part))
    shutil.copy(os.path.join(here, "kernels", "BUILD.bazel"), to)
    path = os.path.join(to, "src", file)
    text = open(path).read()
    if old:
        if text.count(old) != 1:
            sys.exit("%s: what it replaces is there %d times, not once" % (name, text.count(old)))
        open(path, "w").write(text.replace(old, new))

for name, file, old, new, wrong in chosen:
    start = time.time()
    done = subprocess.run(os.environ["BAZEL"].split() + ["build", "--jobs=10", "--local_resources=cpu=10", "--noshow_progress", "--color=no", "//planted/%s:kernels" % name],
                          stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")
    took = time.time() - start
    # Bazel shows a step's errors once for the crate, and once more for the crate with its tests.
    found, function, other = [], None, None
    for line in done.stdout.splitlines():
        if line.startswith("error"):
            m = re.match(r"error: `([^`]+)` has goals", line)
            function = m.group(1) if m else None
            other = None if m else line[7:]
        m = re.match(r"\s+--> .*?((?:src|specs|proofs)/\S+?):(\d+)", line)
        if m and not function and other:
            if "proofs/" in m.group(1):
                # A goal that is answered by hand: its name is that of the definition around the line.
                lines = open(os.path.join(here, "kernels", m.group(1))).read().split("\n")[:int(m.group(2))]
                names = [n.group(1) for n in (re.match(r"(?:pub )?([^\s:=]+)(?: \{𝓁\})? : ", l) for l in lines) if n]
                found.append("%s (answered by hand)" % names[-1])
            else:
                found.append("%s:%s: %s" % (m.group(1), m.group(2), other))
            other = None
        m = re.match(r"\s+goal ([^,:]+), line (\d+)", line)
        if m and function:
            found.append("%s: %s" % (function, m.group(1)))
    goals = list(dict.fromkeys(found))
    log.write("\n======== %s: %s\n" % (name, wrong))
    if old:
        log.write("-------- kernels/src/%s\n- %s\n+ %s\n" % (file, old.strip().replace("\n", "\n- "), new.strip().replace("\n", "\n+ ")))
    log.write("-------- exit %d after %.0f s\n%s\n" % (done.returncode, took, done.stdout))
    log.flush()
    verdict = "passes" if done.returncode == 0 else "refused"
    rows.append((name, wrong, verdict, goals))
    print("%-24s %-8s %3.0f s  %s" % (name, verdict, took, "; ".join(goals)[:300]), flush=True)

say("\n| mistake | what is wrong | build | what it couldn't prove |\n|---|---|---|---|")
for name, wrong, verdict, goals in rows:
    say("| `%s` | %s | %s | %s |" % (name, wrong, verdict, "<br>".join(re.sub(r"^([^\s:]+(?:: [^\s]+)?)", r"`\1`", g) for g in goals)))
bad = [r[0] for r in rows if (r[2] == "passes") != (r[0] == "none")]
say("\n%d mistakes planted, %d refused%s" % (sum(r[0] != "none" for r in rows), sum(r[2] == "refused" for r in rows), ". NOT AS EXPECTED: " + ", ".join(bad) if bad else ""))
shutil.rmtree(top, ignore_errors=True)
sys.exit(1 if bad else 0)
EOF
