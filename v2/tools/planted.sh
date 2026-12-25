#!/bin/bash
# planted.sh [NAME..] : plants one mistake at a time in a copy of `kernels`, and shows that the proved build refuses it.
# Then it plants a few that no contract speaks about. The proved build lets those pass, and `kernels_test` finds them.
# Run it in a project that builds. The copies go to planted/NAME/, which it makes and removes. The log is planted.log.
#   BAZEL   how to call Bazel, with its startup options     OUT   where tools/fast_build.sh builds, for the second kind
set -uo pipefail
cd "$(dirname "$0")/.."
BAZEL=${BAZEL:-nice -n 10 $HOME/kuma-rattle-xmas/bin/bazel --output_user_root=$HOME/kuma-rattle-xmas/bazel}
export BAZEL
exec python3 - "$@" <<'EOF'
import os, re, shutil, subprocess, sys, time

# What comes after a step down in `closest`, but not in `blocked`: in the tree of one model, and in the one over things.
NEXT = "                    continue;\n                }\n            } else if at < LEAF + BALLS {\n                let pack"
THINGS = "                    continue;\n                }\n            } else {\n                let spot = &self.spots[(at - LEAF) as usize];\n                let tree"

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
    ("depth_unchecked", "tree.rt", "        if most >= DEEPEST as u8 {\n            return None;\n        }\n", "",
     "a path may be of any length"),
    ("seven_children_checked", "tree.rt", "'lanes: while k < 8 {\n            let it = rank_of", "'lanes: while k < 7 {\n            let it = rank_of",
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
    # From here on: what is new in the second film.
    ("model_past_the_end", "upper.rt", "if spots[i].model as usize >= models {", "if spots[i].model as usize > models {",
     "a thing's model may be one past the last"),
    ("last_thing_unchecked", "upper.rt", "'spots: while i < spots.len() {", "'spots: while i + 1 < spots.len() {",
     "nobody looks at the model of the last thing"),
    ("thing_past_the_end", "upper.rt", "let rank = ranks(&nodes, spots.len(), 0)?;", "let rank = ranks(&nodes, spots.len() + 1, 0)?;",
     "a reference may be one past the last thing"),
    ("balls_let_in", "upper.rt", "let rank = ranks(&nodes, spots.len(), 0)?;", "let rank = ranks(&nodes, spots.len(), 1)?;",
     "a reference may be to a pack of balls, of which there are none on this level"),
    ("upper_root_unchecked", "upper.rt", "        if root != NOTHING {\n            rank_of(&rank, spots.len(), 0, 0, root)?;\n        }\n", "",
     "the root may lead anywhere"),
    ("models_uncounted", "upper.rt", "if self.root == NOTHING || self.models > models.len() {\n            return met;", "if self.root == NOTHING {\n            return met;",
     "a ray may be sent through a shorter list of models than the one that was promised"),
    ("shadow_models_uncounted", "upper.rt", "if self.root == NOTHING || self.models > models.len() {\n            return false;", "if self.root == NOTHING {\n            return false;",
     "the same for a shadow ray"),
    ("upper_pop_when_empty", "upper.rt", "            top = drop_far(&reach, top, met.t);\n            if top == 0 {\n                return met;\n            }\n",
     "            top = drop_far(&reach, top, met.t);\n", "the walk doesn't stop when nothing is put off"),
    ("upper_same_node_again", "upper.rt", "(at, top) = descend(&node.child, mask, enter, &mut stack, &mut reach, top);\n" + THINGS,
     "(_, top) = descend(&node.child, mask, enter, &mut stack, &mut reach, top);\n" + THINGS, "the walk stays where it is, and never ends"),
    ("upper_shadow_pop_when_empty", "upper.rt", "            if top == 0 {\n                return false;\n            }\n", "",
     "a shadow ray's walk doesn't stop when nothing is put off"),
    ("wrong_thing", "upper.rt", "hit, place: at - LEAF };", "hit, place: at - LEAF + 1 };", "a hit gets the next thing's number"),
    ("wrong_model", "upper.rt", "                let tree = models[spot.model as usize].tree();\n                let k = spot.inverse;\n                let hit",
     "                let tree = models[0].tree();\n                let k = spot.inverse;\n                let hit", "a ray that comes to a thing looks at the first model instead of the thing's"),
    ("past_the_cut", "window.rt", "let to = if end - here > reach { here + reach + 1 } else { end };", "let to = here + reach + 1;",
     "a picture borrows from the next shot, which then shines through before the cut"),
    ("one_too_few", "window.rt", "{ here + reach + 1 }", "{ here + reach }", "the last of those that may lend is left out, which can be the picture itself"),
    ("infinite_light", "half.rt", "if size >= 0x477f_e000 {", "if size >= 0x4780_0000 {", "light just above the largest that has room becomes an infinity"),
    ("nan_to_light", "half.rt", "    if size > 0x7f80_0000 {\n        return 0;\n    }\n", "", "what isn't a number becomes the brightest light there is"),
    ("cut_off", "half.rt", "((size + 0x1000) >> 13)", "(size >> 13)", "light is cut off and not rounded, so each time it is kept it gets darker"),
    ("one_place_off", "half.rt", "let up = size.leading_zeros() - 8;", "let up = size.leading_zeros() - 9;", "faint light comes back wrong"),
    ("endless_from_a_disk", "half.rt", "    if size >= 0x400 {\n", "    if size >= 0x7c00 {\n        return f32::from_bits(sign + (size << 13) + 0x7000_0000);\n    }\n    if size >= 0x400 {\n",
     "a damaged file may bring an infinity back, and from there it spreads over the whole picture"),
    ("no_rest", "drum.rt", "time < before + rest as u64", "time + 1 < before + rest as u64", "a tooth may be asked a tick before it has rested"),
    ("no_rest_round", "drum.rt", "            if time + rest as u64 > start + turn as u64 {\n                return None;\n            }\n", "",
     "a tooth may be asked at the end of one turn and at once again in the next"),
    ("tooth_past_the_comb", "drum.rt", "|| k >= teeth {", "|| k > teeth {", "a pin may ask for one tooth more than there are"),
    ("pin_past_the_turn", "drum.rt", "at >= turn ||", "at > turn ||", "a pin may stand where the next turn has begun"),
    ("out_of_order", "drum.rt", "if at < now || at >= turn", "if at >= turn", "a pin may come before the one ahead of it"),
    ("loud_turns_over", "sound.rt", "if whole > 0x7f_ffff {", "if whole > 0x80_0000 {", "a sample one step too loud comes out at the other end of the range"),
    ("nan_is_a_bang", "sound.rt", "steps.round()", "steps.max(-8_388_608.0).round()", "what isn't a number is as loud as can be"),
    ("bytes_turned_round", "sound.rt", "[(n % 256) as u8, (n / 256 % 256) as u8, (n / 65_536 % 256) as u8]", "[(n / 65_536 % 256) as u8, (n / 256 % 256) as u8, (n % 256) as u8]",
     "the high byte goes first"),
    ("full_word_cut_short", "small.rt", "let n = if q < FULL { k } else { 16 };", "let n = k;",
     "of a number that is written out in full, only the last digits are read"),
    ("full_word_too_soon", "small.rt", "        if q < FULL {\n            (held, count) = put", "        if q <= FULL {\n            (held, count) = put",
     "a word with twenty noughts is written as a short one, and read as one in full"),
    ("too_little_held", "small.rt", "'bytes: while count <= 48 {", "'bytes: while count <= 24 {", "a long word doesn't fit in what is held, so its end is read as noughts"),
    ("last_byte_left_out", "small.rt", "    out.push(held as u8);\n    out\n", "    out\n", "the digits that don't fill a byte are lost"),
    ("neighbours_mixed_up", "small.rt", "foretold(&at, i, near, wide)", "foretold(&at, i, wide, near)", "the reader takes the one above for the one on the left"),
    ("other_corner", "small.rt", "    let zs = read(raw, len, near, wide, on)?;", "    let zs = read(raw, len, near, wide, near)?;",
     "the reader looks at another neighbour than the writer did"),
    ("one_off_below", "small.rt", "{ z / 2 } else { 0xffff - z / 2 }", "{ z / 2 } else { 0xffff - z / 2 + 1 }", "a number below what was foretold comes back one too high, and the crate may panic"),
    ("damaged_file_stops_it", "small.rt", "        if q > FULL {\n            return None;\n        }\n", "", "noughts without an end, as in a file that was cut short, stop the film"),
]

# The same, but of a kind that the contracts don't speak about.
UNSEEN = [
    ("nothing_is_met", "tree.rt", "if t[i] < hit.t {", "if t[i] > hit.t {", "no ray ever meets a triangle, so every picture is empty"),
    ("thin_things_cast_shadows", "upper.rt", "if !spot.thin {", "{", "what shouldn't cast a shadow casts one"),
    ("size_forgotten", "upper.rt", "t: times(hit.t, spot.size)", "t: hit.t", "how far off a hit is gets told in the model's own measure"),
    ("turned_wrong", "upper.rt", "f32x4::from_array(self.y) * y + f32x4::from_array(self.z) * z", "f32x4::from_array(self.y) * z + f32x4::from_array(self.z) * y",
     "a ray enters each model from the wrong side"),
    ("half_as_bright", "tone.rt", "share(v) * 255.0", "share(v) * 128.0", "white becomes grey"),
]

here = os.getcwd()
wanted = sys.argv[1:]
top = os.path.join(here, "planted")
shutil.rmtree(top, ignore_errors=True)
log = open(os.path.join(here, "planted.log"), "w")

def say(text):
    print(text, flush=True)
    log.write(text + "\n")
    log.flush()

def plant(name, file, old, new):
    """A copy of the crate with one text replaced, which has to be there just once."""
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

def run(command):
    start = time.time()
    done = subprocess.run(command, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")
    return done.returncode, done.stdout.replace(os.path.expanduser("~"), "~"), time.time() - start

def prove(name):
    return run(os.environ["BAZEL"].split() + ["build", "--jobs=8", "--local_resources=cpu=8", "--noshow_progress", "--color=no", "//planted/%s:kernels" % name])

def goals_of(output):
    """The names of the goals that were left open. Bazel shows them for the crate, and again for it with its tests."""
    found, function, other = [], None, None
    for line in output.splitlines():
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
                gone = re.match(r"module \S+ has no `(\S+)-goal`", other)
                found.append("%s (answered by hand)" % names[-1] if names else "%s (not asked any more)" % gone.group(1) if gone else other)
            else:
                found.append("%s:%s: %s" % (m.group(1), m.group(2), other))
            other = None
        m = re.match(r"\s+goal ([^,:]+), line (\d+)", line)
        if m and function:
            found.append("%s: %s" % (function, m.group(1)))
    return list(dict.fromkeys(found))

def test(name):
    """Builds `kernels_test` on the copy, without proofs, and runs it."""
    to = os.path.join(top, name + "_run")
    shutil.copytree(os.path.join(top, name), os.path.join(to, "kernels"))
    for part in ["kernels_test", "maths", "tools"]:
        shutil.copytree(os.path.join(here, part), os.path.join(to, part))
    status, output, took = run([os.path.join(to, "tools", "fast_build.sh"), "kernels_test", "maths", "kernels"])
    if status != 0:
        return "not built", output, took
    program = os.path.expanduser(output.strip().splitlines()[-1].split(": ")[0])
    status, more, longer = run([program, "quick"])
    return "nothing found" if status == 0 else "found", output + more, took + longer

def write(name, wrong, file, old, new, text):
    log.write("\n======== %s: %s\n" % (name, wrong))
    if old:
        log.write("-------- kernels/src/%s\n- %s\n+ %s\n" % (file, old.strip().replace("\n", "\n- "), new.strip().replace("\n", "\n+ ")))
    log.write(text)
    log.flush()

chosen = [m for m in MISTAKES if not wanted or m[0] in wanted]
unseen = [m for m in UNSEEN if not wanted or m[0] in wanted]
for name, file, old, new, wrong in chosen + unseen:
    plant(name, file, old, new)

rows, bad = [], []
for name, file, old, new, wrong in chosen:
    status, output, took = prove(name)
    verdict = "passes" if status == 0 else "refused"
    goals = goals_of(output)
    write(name, wrong, file, old, new, "-------- exit %d after %.0f s\n%s\n" % (status, took, output))
    rows.append((name, wrong, verdict, goals))
    if (verdict == "passes") != (name == "none") or (verdict == "refused" and not goals):
        bad.append(name)
    print("%-26s %-8s %3.0f s  %s" % (name, verdict, took, "; ".join(goals)[:300]), flush=True)

seen = []
for name, file, old, new, wrong in ([m for m in chosen if m[0] == "none"] if unseen else []) + unseen:
    status, output, took = (0, "", 0) if name == "none" else prove(name)
    verdict = "passes" if status == 0 else "refused"
    found, more, longer = test(name)
    write(name, wrong, file, old, new, "-------- proved build: exit %d after %.0f s\n%s-------- kernels_test: %s after %.0f s\n%s\n" % (status, took, output, found, longer, more))
    lines = [l for l in more.splitlines() if re.search(r": [1-9]\d* (of \d+ (rays|walks) differ|differences)", l)]
    seen.append((name, wrong, verdict, found, lines))
    if verdict != "passes" or found != ("nothing found" if name == "none" else "found"):
        bad.append(name)
    print("%-26s %-8s %3.0f s  %s by the test, %.0f s  %s" % (name, verdict, took, found, longer, "; ".join(lines)[:200]), flush=True)

if rows:
    say("\n| mistake | what is wrong | build | what it couldn't prove |\n|---|---|---|---|")
    for name, wrong, verdict, goals in rows:
        marked = [re.sub(r"^(\S+) \((not asked any more|answered by hand)\)$", lambda m: "`%s`%s" % (m.group(1), " *" if m.group(2)[0] == "a" else " (not asked any more)"), g) for g in goals]
        say("| `%s` | %s | %s | %s |" % (name, wrong, verdict, "<br>".join(g if g.startswith("`") else "`%s`" % g for g in marked)))
if seen:
    say("\n| mistake | what is wrong | build | `kernels_test` |\n|---|---|---|---|")
    for name, wrong, verdict, found, lines in seen:
        say("| `%s` | %s | %s | %s |" % (name, wrong, verdict, "<br>".join([found] + lines[:3])))
say("\n%d mistakes planted, %d refused. %d more that no contract speaks about, %d found by the test%s" % (
    sum(r[0] != "none" for r in rows), sum(r[2] == "refused" for r in rows), sum(r[0] != "none" for r in seen),
    sum(r[3] == "found" for r in seen), ". NOT AS EXPECTED: " + ", ".join(bad) if bad else "."))
shutil.rmtree(top, ignore_errors=True)
sys.exit(1 if bad else 0)
EOF
