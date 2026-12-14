#!/bin/zsh
# Lays the official white logo top-left (7% wide, 3% in, 4.5% down) over one closed loop, one file at a time:
# H.264 master, HEVC copy, and a still. logo-all.sh <name>
set -e
d=/Users/millyschmidt/Dev/grid-hero-lab/out; L=/Users/millyschmidt/Dev/grid-hero-lab/logo-white.png
n=$1; cd $d/backgrounds
ffmpeg -y -loglevel error -threads 4 -i $n.mp4 -i $L -filter_complex "[1:v]scale=269:-1[l];[0:v][l]overlay=115:97" -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p -movflags +faststart $n-logo.mp4
ffmpeg -y -loglevel error -i $n-logo.mp4 -c:v hevc_videotoolbox -b:v 28M -maxrate 40M -tag:v hvc1 -pix_fmt yuv420p -movflags +faststart smaller-hevc/$n-logo.mp4
ffmpeg -y -loglevel error -i $n-logo.mp4 -frames:v 1 $n-logo.png
echo "$n-logo: $(ffprobe -v error -show_entries format=duration -of csv=p=0 $n-logo.mp4)s"
