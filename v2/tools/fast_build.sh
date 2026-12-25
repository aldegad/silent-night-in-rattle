#!/bin/bash
# fast_build.sh CRATE [CRATE_BELOW..] : an unproved build at O3 of the whole program, for quick looks at pictures.
# The crates are folders of this project, the program first and then what it needs, lowest last.
#   RATTLE   the compiler     RATTLE_SRC   the rattle/ folder of Rattle's sources     OUT   where to build
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
R=${RATTLE:-$HOME/kuma-rattle-xmas/toolchain-out/bin/rattle-main}
SRC=${RATTLE_SRC:-$HOME/kuma-rattle-xmas/src/rattle}
OUT=${OUT:-$HOME/kuma-rattle-xmas/fast}
LEVEL=${LEVEL:--O3 --whole-program}
LIB=(core os access heap global alloc std)
LIBS=core,os,access,heap,global,alloc,std
mkdir -p "$OUT/lib" "$OUT/mine"

lib_deps() { sed -n 's/.*"\/\/library\/\([a-z]*\)".*/\1/p' "$SRC/library/$1/BUILD.bazel" | sort -u; [ "$1" = core ] || echo core; }

# The library's crates are compiled once.
if [ ! -e "$OUT/lib/done" ]; then
  for c in "${LIB[@]}"; do
    opts=(); for d in $(lib_deps "$c" | sort -u); do opts+=(--interface "$OUT/lib/$d.interface" --codegen-interface "$OUT/lib/$d.codegen-interface"); done
    "$R" interface --library-crates $LIBS --crate-name "$c" --output "$OUT/lib/$c.interface" "${opts[@]}" "$SRC/library/$c/src/lib.rt" &
    a=$!
    "$R" codegen-interface --library-crates $LIBS --crate-name "$c" --output "$OUT/lib/$c.codegen-interface" "${opts[@]}" "$SRC/library/$c/src/lib.rt" &
    b=$!
    "$R" bodies --library-crates $LIBS --crate-name "$c" --output "$OUT/lib/$c.bodies" "${opts[@]}" "$SRC/library/$c/src/lib.rt" &
    bodies+=($!)
    wait $a; wait $b
  done
  for j in "${bodies[@]}"; do wait "$j"; done
  touch "$OUT/lib/done"
fi

program=$1; shift
below=("$@")
all=()
opts=(); for c in "${LIB[@]}"; do opts+=(--interface "$OUT/lib/$c.interface" --codegen-interface "$OUT/lib/$c.codegen-interface"); all+=("$OUT/lib/$c.bodies"); done
jobs=()
for (( i = ${#below[@]} - 1; i >= -1; i-- )); do
  if (( i >= 0 )); then c=${below[$i]}; else c=$program; fi
  root=$here/$c/src/main.rt; [ -e "$root" ] || root=$here/$c/src/lib.rt
  "$R" interface --library-crates $LIBS --crate-name "$c" --output "$OUT/mine/$c.interface" "${opts[@]}" "$root" & a=$!
  "$R" codegen-interface --library-crates $LIBS --crate-name "$c" --output "$OUT/mine/$c.codegen-interface" "${opts[@]}" "$root" & b=$!
  "$R" bodies --library-crates $LIBS --crate-name "$c" --output "$OUT/mine/$c.bodies" "${opts[@]}" "$root" & jobs+=($!)
  wait $a; wait $b
  opts+=(--interface "$OUT/mine/$c.interface" --codegen-interface "$OUT/mine/$c.codegen-interface")
  (( i >= 0 )) && all+=("$OUT/mine/$c.bodies")
done
for j in "${jobs[@]}"; do wait "$j"; done
rm -f "$OUT/mine/$program.object"
if ! "$R" object --library-crates $LIBS --crate-name "$program" --output "$OUT/mine/$program.object" $LEVEL --threads "${THREADS:-12}" "$OUT/mine/$program.bodies" "${all[@]}" > "$OUT/mine/$program.notes" 2>&1; then
  tail -40 "$OUT/mine/$program.notes" >&2; exit 1
fi
"$R" link --library-crates $LIBS --crate-name "$program" --output "$OUT/$program.new" --unproved "$OUT/mine/$program.object"
chmod +x "$OUT/$program.new"; mv -f "$OUT/$program.new" "$OUT/$program"
echo "$OUT/$program: $(stat -c %s "$OUT/$program") bytes"
