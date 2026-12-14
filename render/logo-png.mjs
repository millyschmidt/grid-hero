// Draws the logo as it sits in the page (7% wide, 3% from the left, 4.5% from the top) on a transparent 4K
// frame, in the day ink and the night white, for overlaying on the day-only and night-only loops.
import { chromium } from 'playwright';
import { readFileSync } from 'node:fs';
const svg = readFileSync('/Users/millyschmidt/Dev/grid-hero-lab/logo.svg', 'utf8').replace(/fill="#fff"/g, 'fill="currentColor"').replace(/width="\d+"/, 'width="100%"');
const browser = await chromium.launch();
for (const [name, color] of [['logo-day', 'rgb(27,29,33)'], ['logo-night', 'rgb(250,251,249)']]) {
  const page = await browser.newPage({ viewport: { width: 3840, height: 2160 }, deviceScaleFactor: 1 });
  await page.setContent(`<body style="margin:0;background:transparent"><div style="position:absolute; left:3%; top:4.5%; width:7%; color:${color}">${svg}</div></body>`);
  await page.screenshot({ path: `/Users/millyschmidt/Dev/grid-hero-lab/out/${name}.png`, omitBackground: true });
  await page.close();
}
await browser.close();
