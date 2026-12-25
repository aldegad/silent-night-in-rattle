#!/bin/bash
# film.sh DIR WIDTH SAMPLES WORKERS THREADS : films all pictures with DIR/night into DIR/l, shot by shot, WORKERS at a time.
# DIR/jobs has one "FROM TO" to a line, the dearest first. What is there already is left alone, so it may be started again
# at any time; it ends when nothing is missing.
cd "$1" || exit 1
WIDTH=$2; SAMPLES=$3; WORKERS=$4; THREADS=$5
# Every worker inherits the lock, so it is free only when the last of them has ended.
exec 9> lock; if ! flock -n 9; then echo "it is running already"; exit 2; fi
mkdir -p l log; rm -rf taken; mkdir taken
work() {
  while read -r from to; do
    mkdir "taken/$from" 2> /dev/null || continue
    nice -n "${NICE:-10}" ./night light "$from" "$to" "$WIDTH" "$SAMPLES" "$THREADS" l >> "log/$from.txt" 2>&1 || echo "$from $to: ended with $?" >> log/ended.txt
  done < jobs
}
for _ in $(seq "$WORKERS"); do work & sleep 0.2; done
wait
echo "$(ls l | wc -l) pictures"
