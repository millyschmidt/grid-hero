#!/bin/zsh
# Renders, closes, brands and shrinks every loop in turn, then packs the screensavers. One job at a time.
set -e
# A render runs in a heavy-work slot, so it waits its turn and is stopped if it uses more than 12 GB of memory.
# HEAVY_LANE names the lane in the queue. Scripts this one calls see IN_HEAVY_SLOT and stay in its slot.
heavy=$HOME/.claude/tools/review-ports/heavy.sh
if [[ -z $IN_HEAVY_SLOT && -x $heavy ]]; then
  IN_HEAVY_SLOT=1 exec "$heavy" --lane "${HEAVY_LANE:-grid-hero-lab}" --kind render -- "$0" "$@"
fi
cd /Users/millyschmidt/Dev/grid-hero-lab/render; o=/Users/millyschmidt/Dev/grid-hero-lab/out
rm -f $o/ALL-DONE $o/FAILED
for spec in day:day:36:1 night:night:36:1 day-to-night:cycle:72:0.5; do
  IFS=: read n mode L sp <<< "$spec"
  node render.mjs $n $mode $L 2 $sp 0 2>&1 | grep -v toNonIndexed | tail -1
  ./loop.sh $n $L 2
  mv $o/$n.mp4 $o/backgrounds/$n.mp4; mv $o/$n.png $o/backgrounds/$n.png; rm -f $o/$n.raw.mp4
  ./logo-all.sh $n
  ffmpeg -y -loglevel error -i $o/backgrounds/$n.mp4 -c:v hevc_videotoolbox -b:v 28M -maxrate 40M -tag:v hvc1 -pix_fmt yuv420p -movflags +faststart $o/backgrounds/smaller-hevc/$n.mp4
  echo "$n: all done"
done
cp $o/backgrounds/smaller-hevc/day-to-night.mp4 $o/screensaver/screensaver-day-to-night.mp4
cp $o/backgrounds/smaller-hevc/day-to-night-logo.mp4 $o/screensaver/screensaver-day-to-night-logo.mp4
/Users/millyschmidt/Dev/grid-hero-lab/saver/assemble.sh
touch $o/ALL-DONE
