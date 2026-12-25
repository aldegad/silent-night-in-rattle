#!/bin/bash
# mux.sh FOLDER WIDTH HEIGHT SOUND.wav OUT.mp4 : packs the raw pictures of a folder (00000.yuv ..) and the sound into a film. The
# bits (RATE, on the average) go where the pictures need them, so it goes over them twice.
folder=$1 w=$2 h=$3 sound=$4 out=$5
n=$(ls "$folder"/*.yuv | wc -l | tr -d ' '); size=$((w * h * 3 / 2))
bad=$(find "$folder" -name '*.yuv' ! -size ${size}c | wc -l); [ "$bad" -eq 0 ] || { echo "$bad pictures are broken" >&2; exit 1; }
colour=(-pix_fmt yuv420p -color_range tv -colorspace bt709 -color_primaries bt709 -color_trc bt709)
notes=$(mktemp -d); trap 'rm -r "$notes"' EXIT
pack() {
  ls "$folder"/*.yuv | sort | xargs cat | ffmpeg -hide_banner -loglevel warning -y -f rawvideo "${colour[@]}" -s "${w}x$h" -r 30 -i - "$@"
}
video=(-c:v libx264 -profile:v high -level:v 4.1 -preset "${PRESET:-slow}" -b:v "${RATE:-16400k}" -maxrate 40000k -bufsize 50000k -g 60 -bf 3 "${colour[@]}" -passlogfile "$notes/x")
pack -map 0:v "${video[@]}" -pass 1 -an -f null /dev/null &&
pack -i "$sound" -map 0:v -map 1:a "${video[@]}" -pass 2 -c:a aac_at -b:a 256k -ar 48000 -movflags +faststart "$out" && echo "$out: $n pictures"
