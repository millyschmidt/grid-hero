#!/bin/zsh
# After all.sh: lays the logo over the day and night loops, writes a 4K still of each loop, and lists the results.
set -e
d=/Users/millyschmidt/Dev/grid-hero-lab/out; cd $d
ffmpeg -y -loglevel error -i day.mp4 -i logo-day.png -filter_complex "[0:v][1:v]overlay=0:0" -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p -movflags +faststart day-logo.mp4
ffmpeg -y -loglevel error -i night.mp4 -i logo-night.png -filter_complex "[0:v][1:v]overlay=0:0" -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p -movflags +faststart night-logo.mp4
for n in day night day-logo night-logo day-to-night day-to-night-logo; do ffmpeg -y -loglevel error -i $n.mp4 -frames:v 1 $n.png; done
rm -f *.raw.mp4 logo-day.png logo-night.png
mkdir -p backgrounds screensaver
mv day.mp4 day-logo.mp4 night.mp4 night-logo.mp4 day-to-night.mp4 day-to-night-logo.mp4 *.png backgrounds/ 2>/dev/null || true
cp backgrounds/day-to-night.mp4 screensaver/screensaver-day-to-night.mp4; cp backgrounds/day-to-night-logo.mp4 screensaver/screensaver-day-to-night-logo.mp4
ls -la backgrounds screensaver
