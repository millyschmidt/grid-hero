# Gridsight grid: hero, wallpapers and screensaver

A stylised town and its electricity grid, drawn live in the browser, and the looping videos rendered from it.

## Downloads

The videos and screensavers are on the [Releases](../../releases) page:

- `backgrounds/` six 4K (3840x2160, 30 fps) loops that join seamlessly: day and night (36 s), day to night (72 s, one full day), each with and without the Gridsight logo top left. H.264 MP4, plus smaller HEVC copies and a PNG still of each.
- `screensaver/` two macOS screensavers (`.saver`, with and without the logo), and the day-to-night loops as MP4 for Windows.

| Day | Night | Day to night |
| --- | --- | --- |
| ![](preview/day-logo.jpg) | ![](preview/night-logo.jpg) | ![](preview/day-to-night-logo.jpg) |

### Using them

- **Mac wallpaper**: macOS has no setting for a video wallpaper. Use a PNG still in System Settings, or an app such as [Phosphene](https://github.com/kageroumado/phosphene) to play a loop.
- **Mac screensaver**: double-click the `.saver`. The first time, System Settings asks you to allow it, because it is not signed with an Apple developer certificate.
- **Windows**: Wallpaper Engine or Lively play the MP4s as wallpaper or screensaver.

## The live page

`index.html` is the hero itself (Three.js, one file). Serve the folder and open it:

```bash
python3 -m http.server 4321
```

Options in the URL: `?hero` hides the controls, `?mode=day|night|cycle` picks the lighting, `?logo` shows the logo. Phones and tablets get a lighter build, which `?lite` turns on anywhere.

## Rendering the videos

`render/` renders the page headless at a fixed time step and closes each loop:

```bash
render/rebuild.sh
```

It needs Node, ffmpeg and a Playwright Chromium. Each loop is rendered a little longer than its length, and the extra seconds are faded into the start. `saver/` holds the screensaver source (Swift) and the script that packs the bundles.
