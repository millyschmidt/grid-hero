# grid-hero-lab

## Video renders

Run every ffmpeg command and every other video render through the shared heavy-work queue:

```bash
~/.claude/tools/review-ports/heavy.sh --lane <lane> --kind render -- <command>
```

A render takes 2 of the queue's slots. It waits while the Mac is short of memory, and the queue stops it if it uses more than 12 GB. On 14 Dec 2026 a render run outside the queue used 77 GB and crashed the Mac.

`loop.sh`, `rebuild.sh`, `finish.sh` and `logo-all.sh` in `render/` put themselves in the queue. Set `HEAVY_LANE` to name your lane. `rebuild.sh` holds one slot for its whole run, and the scripts it calls stay in that slot. Run `render.mjs` on its own through `heavy.sh`, since it does not queue itself.
