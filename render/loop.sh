#!/bin/zsh
# Closes a loop: the extra seconds rendered past the loop length are faded into the opening seconds, so the last
# frame runs into the first with no cut. loop.sh <name> <loopSeconds> <extraSeconds>
set -e
# A render runs in a heavy-work slot, so it waits its turn and is stopped if it uses more than 12 GB of memory.
# HEAVY_LANE names the lane in the queue. Scripts this one calls see IN_HEAVY_SLOT and stay in its slot.
heavy=$HOME/.claude/tools/review-ports/heavy.sh
if [[ -z $IN_HEAVY_SLOT && -x $heavy ]]; then
  IN_HEAVY_SLOT=1 exec "$heavy" --lane "${HEAVY_LANE:-grid-hero-lab}" --kind render -- "$0" "$@"
fi
n=$1; L=$2; F=$3; d=/Users/millyschmidt/Dev/grid-hero-lab/out
# three separately seeked inputs, so ffmpeg never buffers the whole clip while one branch waits for another
ffmpeg -y -loglevel error -threads 4 -filter_threads 2 \
  -ss ${L} -t ${F} -i "$d/$n.raw.mp4" \
  -t ${F} -i "$d/$n.raw.mp4" \
  -ss ${F} -t $((L-F)) -i "$d/$n.raw.mp4" \
  -filter_complex "[0:v][1:v]xfade=transition=fade:duration=${F}:offset=0[x];[x][2:v]concat=n=2:v=1:a=0[out]" \
  -map "[out]" -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p -movflags +faststart "$d/$n.mp4"
ffmpeg -y -loglevel error -i "$d/$n.mp4" -frames:v 1 "$d/$n.png"
echo "$n: $(ffprobe -v error -show_entries format=duration -of csv=p=0 "$d/$n.mp4")s"
