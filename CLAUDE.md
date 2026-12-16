# grid-hero-lab

## Video renders

Run every ffmpeg command and every other video render through the shared heavy-work queue:

```bash
~/.claude/tools/review-ports/heavy.sh --lane <lane> --kind render -- <command>
```

A render takes 2 of the queue's slots. It waits while the Mac is short of memory, and the queue stops it if it uses more than 12 GB. On 14 Dec 2026 a render run outside the queue used 77 GB and crashed the Mac.

`render/loop.sh` puts itself in the queue. Set `HEAVY_LANE` to name your lane. Wrap the other scripts that call ffmpeg (`render.mjs`, `rebuild.sh`, `finish.sh`, `logo-all.sh`) yourself.
