#!/usr/bin/env python3
"""words.py : checks that every line of code that the film shows stands in the film's own sources."""
import glob, os, re, sys

here = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
even = lambda s: re.sub(r"\s+", " ", s).strip()
sources = "\n".join(open(f).read() for f in sorted(glob.glob(here + "/*/src/*.rt")) if not f.endswith("/code.rt"))
sources, shown, missing = even(sources), 0, []
code = open(here + "/world/src/code.rt").read()
for name in ("LEFT", "RIGHT"):
    for line in re.findall(r'"((?:[^"\\]|\\.)*)"', re.search(r"pub const " + name + r"[^=]*=\s*\[(.*?)\];", code, re.S).group(1)):
        shown += 1
        if even(line.replace('\\"', '"')) not in sources:
            missing.append(line)
print(f"{shown} lines shown, {len(missing)} not in the sources")
for line in missing:
    print("  ", line)
sys.exit(bool(missing))
