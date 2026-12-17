// Renders the hero to a video at a fixed time step: node render.mjs <name> <mode> <seconds> <extraSeconds> [speed] [logo] [W] [H]
// Frames are screenshots of a headless page piped into ffmpeg, so what is encoded is exactly what the page draws.
import { spawn, spawnSync } from 'node:child_process';
import { accessSync, constants, mkdirSync } from 'node:fs';
import { homedir } from 'node:os';
import { fileURLToPath } from 'node:url';

// A render runs in a heavy-work slot, so it waits its turn and is stopped if it uses more than 12 GB of memory.
// HEAVY_LANE names the lane in the queue. Run from a script already in a slot (IN_HEAVY_SLOT), it stays in that slot.
const heavy = `${homedir()}/.claude/tools/review-ports/heavy.sh`;
const canQueue = (() => { try { accessSync(heavy, constants.X_OK); return true; } catch { return false; } })();
if (!process.env.IN_HEAVY_SLOT && canQueue) {
  const r = spawnSync(heavy, ['--lane', process.env.HEAVY_LANE || 'grid-hero-lab', '--kind', 'render', '--', process.execPath, fileURLToPath(import.meta.url), ...process.argv.slice(2)],
    { stdio: 'inherit', env: { ...process.env, IN_HEAVY_SLOT: '1' } });
  process.exit(r.status ?? 1);
}
const { chromium } = await import('playwright');

const [name, mode = 'cycle', secs = '36', extra = '2', speed = '1', logo = '0', W = '3840', H = '2160'] = process.argv.slice(2);
const FPS = 30, total = Math.round((+secs + +extra) * FPS), out = `/Users/millyschmidt/Dev/grid-hero-lab/out/${name}.raw.mp4`;
mkdirSync('/Users/millyschmidt/Dev/grid-hero-lab/out', { recursive: true });
const browser = await chromium.launch({ args: ['--use-angle=metal', '--ignore-gpu-blocklist', '--enable-gpu-rasterization'] });
const page = await browser.newPage({ viewport: { width: +W, height: +H }, deviceScaleFactor: 1 });
await page.goto(`http://127.0.0.1:4321/?hero&render&mode=${mode}&loop=${secs}${logo === '1' ? '&logo' : ''}`);
await page.waitForFunction(() => window.__renderReady && (!document.getElementById('logo') || document.getElementById('logo').style.display !== 'none' || !location.search.includes('logo')));
await page.evaluate((sp) => { const S = window.__heroState; S.speedTarget = sp; S.speed = sp; S.playing = true; S.drift = true; }, +speed);
// run one whole loop first, so the idle orbit, the spotlight and the traffic are in their steady state when the
// first frame is kept and the loop's end lands on its start
for (let i = 0; i < Math.round(+secs * 30); i += 30) await page.evaluate(() => { for (let k = 0; k < 30; k++) window.__renderStep(1 / 30); });
const ff = spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-framerate', String(FPS), '-i', '-', '-c:v', 'libx264', '-preset', 'medium', '-crf', '17', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', out], { stdio: ['pipe', 'inherit', 'inherit'] });
const t0 = Date.now();
for (let i = 0; i < total; i++) {
  await page.evaluate(() => window.__renderStep(1 / 30));
  const buf = await page.screenshot({ type: 'jpeg', quality: 95 });
  if (!ff.stdin.write(buf)) await new Promise((r) => ff.stdin.once('drain', r));
  if (i % 150 === 0) console.log(`${name}: ${i}/${total} frames, ${((Date.now() - t0) / 1000) | 0}s`);
}
ff.stdin.end();
await new Promise((r) => ff.on('close', r));
await browser.close();
console.log(`${name}: done -> ${out}`);
