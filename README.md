# device-screenshot-framer

`framer` is a macOS command-line tool that drops iOS, iPadOS and macOS screenshots into Apple device frames, or shows a Mac app's window on its own, optionally with a marketing title, subtitle and gradient background — the kind of image you upload to App Store Connect.

<table>
  <tr>
    <td align="center"><img src="docs/examples/simple.png" width="200" alt="Settings in a Cosmic Orange iPhone 17 Pro frame"><br><sub>simple mode, native size</sub></td>
    <td align="center"><img src="docs/examples/simple-width-bg.png" width="200" alt="Dark-mode Settings in a Deep Blue frame on a grey gradient"><br><sub>simple mode, <code>--width 900</code>, gradient</sub></td>
    <td align="center"><img src="docs/examples/inset-top.png" width="200" alt="Inset mode with the title Toggles. So many toggles."><br><sub>inset mode, text on top</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/examples/inset-bottom.png" width="200" alt="Inset mode with text at the bottom in Avenir Next"><br><sub>inset mode, text at bottom, Avenir Next</sub></td>
    <td align="center"><img src="docs/examples/inset-solid.png" width="200" alt="Inset mode with a solid blue background and a smaller device"><br><sub>solid background, <code>deviceScale 0.9</code></sub></td>
    <td align="center"><img src="docs/examples/ipad.png" width="200" alt="iPad Settings in an iPad Pro frame on a green gradient"><br><sub>iPad Pro 13" via a borrowed frame</sub></td>
  </tr>
</table>

<table>
  <tr>
    <td align="center"><img src="docs/examples/bleed.png" width="200" alt="Settings in a Cosmic Orange frame running off the bottom of an orange gradient"><br><sub><code>bleed</code></sub></td>
    <td align="center"><img src="docs/examples/hero.png" width="200" alt="An oversized, tilted Maps screenshot cropped by the canvas"><br><sub>hero crop: one large, rotated device</sub></td>
    <td align="center"><img src="docs/examples/two-devices.png" width="200" alt="Light and dark Settings in two overlapping, tilted frames"><br><sub>two devices</sub></td>
    <td align="center"><img src="docs/examples/callout.png" width="200" alt="Photos library with one photo enlarged in a card beside the device"><br><sub>zoom callout</sub></td>
  </tr>
</table>

<table>
  <tr>
    <td align="center"><img src="docs/examples/panorama-1.png" width="200" alt="Panorama page 1"></td>
    <td align="center"><img src="docs/examples/panorama-2.png" width="200" alt="Panorama page 2, with a tilted Maps device crossing into page 3"></td>
    <td align="center"><img src="docs/examples/panorama-3.png" width="200" alt="Panorama page 3"></td>
  </tr>
  <tr><td colspan="3" align="center"><sub>panorama: one canvas cut into three App Store images</sub></td></tr>
</table>

<table>
  <tr>
    <td align="center"><img src="docs/examples/mac-window.png" width="280" alt="A Mac app's window, frameless, with a shadow under a title"><br><sub><code>"frame": "window"</code></sub></td>
    <td align="center"><img src="docs/examples/mac-two-windows.png" width="280" alt="A light main window and a dark Settings window, with one row called out"><br><sub>two windows and a callout</sub></td>
    <td align="center"><img src="docs/examples/mac-macbook.png" width="280" alt="A full-screen Mac capture in a MacBook Air frame"><br><sub>MacBook Air</sub></td>
  </tr>
  <tr><td colspan="3" align="center"><sub>Mac App Store, 2880×1800</sub></td></tr>
</table>

- Detects the device from the screenshot's pixel size (iPhone 5s → iPhone 17 Pro Max / Air, iPads, MacBooks at every Mac App Store size), or force one with `--device`.
- Portrait and landscape (choose which side the notch / Dynamic Island ends up on).
- **Mac windows**: a Mac app's window capture of any size, frameless with rounded corners and a shadow, the usual Mac App Store look.
- Output at any size up to the screenshot's native size (for Mac, up to 2880×1800, the Mac App Store's largest), aspect-fit and centred, or beyond it on request, for images such as the App Store's 3840-pixel product page header.
- **Inset mode**: title + subtitle above or below the device on a linear gradient, rendered with CoreText (system SF font or any installed font).
- **Layouts** (inset mode): let the device bleed off the edge, place and rotate one or more devices anywhere (hero crops, overlapping pairs), enlarge part of a screen into a zoom callout, add drop shadows, and cut one wide canvas into a panorama of several images. The text follows placed devices: it moves down to them (or stays at the top), grows or shrinks to fill the room, and tilts slightly with them.
- **Style** (inset mode): soft glows and pictures (a logo, a shape) over the background gradient, one accented word per title, and a shadow or coloured glow of its own for each callout card.
- Batch rendering from a JSON config.
- No Ruby, ImageMagick or Node — just CoreGraphics, CoreText and ImageIO. Single binary, zero runtime dependencies.

Device frames are downloaded on demand from [fastlane/frameit-frames](https://github.com/fastlane/frameit-frames) and cached locally. They are not part of this repository.

---

## Contents

- [Install](#install)
- [Quick start](#quick-start)
- [CLI reference](#cli-reference)
  - [`framer frame`](#framer-frame)
  - [`framer render`](#framer-render)
  - [`framer download-frames`](#framer-download-frames)
  - [`framer list-devices`](#framer-list-devices)
  - [`framer init`](#framer-init)
  - [Global options](#global-options)
  - [Exit status and output](#exit-status-and-output)
- [Config file reference](#config-file-reference)
  - [Layouts](#layouts)
- [How images are built](#how-images-are-built)
- [Devices](#devices)
  - [Mac](#mac)
- [Frames cache](#frames-cache)
- [Using FramerCore as a library](#using-framercore-as-a-library)
- [Reproducing the example images](#reproducing-the-example-images)
- [Development](#development)

---

## Install

Requires macOS 14+ to run and Xcode 16+ (Swift 6) to build.

```sh
git clone https://github.com/badbundle/device-screenshot-framer.git
cd device-screenshot-framer
swift build -c release
cp .build/release/framer /usr/local/bin/   # or anywhere on your PATH
```

## Quick start

```sh
# Frame a screenshot at its native size (transparent padding, PNG)
framer frame shot.png -o framed/

# Several at once, 800px wide, in a specific colour
framer frame shots/*.png -o framed/ --width 800 --color "Deep Blue"

# Solid or gradient background behind the frame
framer frame shot.png -o framed/ --background "#1E3A8A,#9333EA" --angle 160

# Title + subtitle + gradient from a config file
framer init            # writes framer.json
framer render          # renders every entry in it

# What devices and colours are available?
framer list-devices
```

Capture screenshots from a simulator with `xcrun simctl io booted screenshot shot.png`.

---

## CLI reference

```
framer <subcommand> [options]
```

`frame` is the default subcommand, so `framer shot.png -o out/` works too.

### `framer frame`

Put screenshots into device frames, or show them as Mac windows (simple mode — no text, no background unless asked for).

```
framer frame [options] <inputs> ...
```

| Argument / option | Default | Description |
|---|---|---|
| `<inputs> ...` | — | One or more screenshot files (PNG or JPEG). |
| `-o, --output-dir <dir>` | `framed` | Directory for framed images. Created if missing. Output file name = input basename + format extension. |
| `--width <px>` | screenshot width | Output canvas width. |
| `--height <px>` | screenshot height | Output canvas height. |
| `--frame <device\|window>` | `device` | `device` puts each screenshot in an Apple device frame; `window` shows it as a frameless Mac window, whatever its size. See [Mac](#mac). |
| `--device <name>` | auto | Force a device by name or alias (case-insensitive), e.g. `"iPhone 17 Pro"`, `"iPad Pro 13"`, `"MacBook Air"`. See [`list-devices`](#framer-list-devices). |
| `--color <name>` | device default | Frame colour, e.g. `"Deep Blue"`, `"Natural Titanium"`. Unknown colours fall back to the device default with a warning. |
| `--format <png\|jpeg>` | `png` | Output format. JPEG is flattened onto white when there is no background. |
| `--background <hex[,hex...]>` | none (transparent) | One colour for a solid fill, two or more comma-separated for a linear gradient. |
| `--angle <degrees>` | `180` | Gradient direction, CSS convention (`0` bottom→top, `90` left→right, `180` top→bottom). |
| `--landscape-side <left\|right>` | `left` | For landscape iPhone and iPad screenshots: which side the notch / Dynamic Island is on. |

Plus the [global options](#global-options).

Sizing rules (see [How images are built](#how-images-are-built)): give both `--width` and `--height` for an exact canvas; give one and the other follows the framed image's aspect ratio; give neither for the screenshot's native size. Either dimension is capped at the screenshot's native size — the tool never upscales. Mac screenshots, windows and MacBooks alike, are sized against 2880×1800 instead (see [Mac](#mac)).

### `framer render`

Render screenshots from a JSON config. This is the only way to use inset mode (title, subtitle, background per screenshot).

```
framer render [--config <file>] [--output-dir <dir>] [--only <name> ...]
```

| Option | Default | Description |
|---|---|---|
| `-c, --config <file>` | `framer.json` | Path to the config. Relative paths inside the config resolve against the config file's directory. |
| `-o, --output-dir <dir>` | config's `outputDirectory` | Override where files are written. |
| `--only <name> ...` | all | Render only entries whose `output` name or input basename matches (case-insensitive). Accepts several names. |

Plus the [global options](#global-options). See the [config file reference](#config-file-reference).

### `framer download-frames`

Prefetch every Apple frame into the cache. Not required — `frame` and `render` download what they need on demand — but useful before going offline or in CI.

```
framer download-frames [--force]
```

| Option | Description |
|---|---|
| `--force` | Re-check the upstream version even if a manifest is already cached. |

Downloads run six at a time; files already in the cache are skipped. Non-Apple frames in the upstream repo (Android, Surface, …) are never downloaded.

### `framer list-devices`

List every supported device with its screenshot size as its frame is drawn (portrait for iPhone and iPad, landscape for Mac), available frame colours (default marked with `*`), aliases, and whether it borrows another device's frame.

```
framer list-devices [--json]
```

`--json` prints an array of `{ name, aliases, width, height, frame, borrowedFrame, colors, defaultColor }` objects.

### `framer init`

Write a sample config to get started with `render`.

```
framer init [--path <file>] [--force]
```

| Option | Default | Description |
|---|---|---|
| `--path <file>` | `framer.json` | Where to write the config. |
| `--force` | off | Overwrite an existing file (otherwise `init` refuses). |

### Global options

Accepted by `frame`, `render` and `download-frames`:

| Option | Description |
|---|---|
| `--cache-dir <dir>` | Directory for cached frames. Overrides the `FRAMER_CACHE_DIR` environment variable and the default (`~/Library/Caches/device-screenshot-framer/frames`). |
| `--offline` | Never touch the network. Uses the cached manifest and frames; fails clearly if something needed is not cached. |
| `-v, --verbose` | Extra diagnostics on stderr (e.g. which frame a borrowed-frame device is using). |
| `-h, --help` | Help for any subcommand. |

### Exit status and output

- One line per rendered file on stdout: `✓ <path>  [<device>, <colour>, <WxH>]`. With several devices, each `<device>, <colour>` pair is joined with ` + `.
- Failures are reported per file on stderr (`✗ <input>: <reason>`) and rendering continues with the remaining inputs. Exit status is `1` if any input failed, `0` otherwise.
- Warnings (colour fallback, clamped size, unknown font, screenshot size not matching a forced device) go to stderr and do not affect the exit status.

---

## Config file reference

Used by `framer render`. JSON, UTF-8. Every key except `screenshots` is optional; `{ "screenshots": [{ "path": "a.png" }] }` is a complete config that frames one screenshot in simple mode.

`framer init` writes this:

```json
{
  "outputDirectory": "framed",
  "output": { "width": 1290, "height": 2796, "format": "png", "jpegQuality": 0.9 },
  "mode": "inset",
  "device": null,
  "frameColor": null,
  "landscapeSide": "left",
  "background": { "colors": ["#1E3A8A", "#9333EA"], "angle": 160 },
  "text": {
    "position": "top",
    "title":    { "font": "system", "size": 96, "weight": "bold",    "color": "#FFFFFF" },
    "subtitle": { "font": "system", "size": 56, "weight": "regular", "color": "#FFFFFFCC" },
    "spacing": 24
  },
  "padding": 96,
  "gap": 64,
  "deviceScale": 1.0,
  "screenshots": [
    { "path": "raw/home.png",   "title": "Plan your day",     "subtitle": "Everything in one place" },
    { "path": "raw/detail.png", "title": "Dive into details", "device": "iPhone 17 Pro", "frameColor": "Silver", "output": "02-detail" }
  ]
}
```

### Top level

| Key | Type | Default | Description |
|---|---|---|---|
| `outputDirectory` | string | `"framed"` | Where files are written. Relative to the config file. `--output-dir` overrides. |
| `output` | object | see below | Canvas size and file format. |
| `mode` | `"simple"` \| `"inset"` | `"simple"` | `simple` = frame only. `inset` = frame + text + background. |
| `frame` | `"device"` \| `"window"` | `"device"` | Default for every entry: an Apple device frame, or a frameless Mac window. See [Mac](#mac). |
| `window` | object | see [`window`](#window) | How screenshots shown as windows look. |
| `device` | string \| null | auto-detect | Default device (name or alias) for every entry. |
| `frameColor` | string \| null | device default | Default frame colour for every entry. |
| `landscapeSide` | `"left"` \| `"right"` | `"left"` | Default notch side for landscape screenshots. |
| `background` | object \| null | none | Default background. In simple mode, none means transparent padding. In inset mode, none means white. |
| `text` | object | see below | Text styling for inset mode. Ignored in simple mode. |
| `padding` | number | 5 % of the canvas's shorter side | Inset mode: distance in pixels from the canvas edge to the text and the device. The shorter side is the width of a portrait canvas, the height of a landscape one. |
| `gap` | number | = `padding` | Inset mode: distance between the text block and the device. |
| `deviceScale` | number | `1.0` | Inset mode: multiplier on the device size within its available area. `1` fills the area; `0.8` leaves 20 % breathing room. The device stays pinned to the edge opposite the text. With `bleed`, a multiplier on the device width instead. |
| `bleed` | boolean | `false` | Inset mode: size the device to the text column's width (`× deviceScale`), pin it `gap` below (or above) the text, and let whatever doesn't fit run off the opposite edge. Applies only to the automatic layout, not to `devices`. See [Layouts](#layouts). |
| `shadow` | `true` \| object \| null | none | Inset mode: drop shadow under every device and callout card. `true` uses the defaults. Windows cast the default shadow even without it. See [`shadow`](#shadow). |
| `screenshots` | array | **required** | One entry per input image (or per panorama). |

### `output`

| Key | Type | Default | Description |
|---|---|---|---|
| `width` | integer \| null | screenshot width | Canvas width. |
| `height` | integer \| null | screenshot height | Canvas height. |
| `format` | `"png"` \| `"jpeg"` | `"png"` | PNG keeps transparency. JPEG is flattened onto white if there is no background. |
| `jpegQuality` | number 0–1 | `0.9` | JPEG compression quality. |
| `clamp` | boolean | `true` | Keep the canvas within the screenshot's native size (2880×1800 for Mac). `false` lets `width` and `height` go beyond it, for an image larger than any capture, such as the App Store's product page header (3840×1646). Placed devices are sized in page units, so they grow with the canvas; one drawn wider than its frame image is upscaled (see [Resolution](#layouts)). |
| `opaque` | boolean | `false` | PNG only: write the image without an alpha channel, flattened onto white wherever nothing was drawn, as JPEG is. For images that must have no alpha, such as the App Store's creative assets. |

Sizing: both dims → exact canvas; one dim → the other follows the framed image's aspect; neither → native screenshot size. Never exceeds the screenshot's native size (a warning is printed if clamped), unless `clamp` is `false`. For Mac screenshots, read 2880×1800 for both "framed image" and "native screenshot size": the canvas defaults to 2880×1800, one dimension gives 16:10, and nothing goes above it.

### `background`

A solid colour or a linear gradient.

| Key | Type | Default | Description |
|---|---|---|---|
| `colors` | array of hex strings | **required** | One colour = solid fill. Two or more = gradient, first colour at the start of the gradient line. |
| `angle` | number | `180` | Direction in degrees, CSS convention: `0` bottom→top, `90` left→right, `180` top→bottom, `270` right→left. The gradient line is sized so the first and last colours land exactly on the canvas corners, like CSS `linear-gradient`. |
| `locations` | array of numbers 0–1 | evenly spaced | Optional colour stops, one per colour. |
| `glows` | array | none | Inset mode: soft light over the gradient. See [`background.glows`](#backgroundglows). |
| `images` | array | none | Inset mode: pictures over the gradient and its glows, under the devices. See [`background.images`](#backgroundimages). |

Colours accept `#RGB`, `#RGBA`, `#RRGGBB` and `#RRGGBBAA` (the `#` is optional).

#### `background.glows`

Each glow is `color` at its centre, fading out to nothing at `radius`: level at both ends, so it has no bright point in the middle and no visible rim. Glows are drawn in order, over the gradient. Positions are in [page units](#layouts), like devices, so in a panorama `x` keeps counting across pages.

| Key | Type | Default | Description |
|---|---|---|---|
| `x` | number | `0.5` | Horizontal centre, in page widths. |
| `y` | number | `0.5` | Vertical centre, in page heights. |
| `radius` | number | `0.5` | In page widths. Must be greater than 0. |
| `color` | hex string | **required** | Colour at the centre. Its alpha sets the glow's strength. |

#### `background.images`

A PNG or JPEG drawn over the gradient and its glows, under the devices: a logo, a shape, a texture. Placed like a device, in [page units](#layouts).

| Key | Type | Default | Description |
|---|---|---|---|
| `path` | string | **required** | Image file, relative to the config file or absolute. |
| `x` | number | `0.5` | Horizontal centre, in page widths. |
| `y` | number | `0.5` | Vertical centre, in page heights. |
| `width` | number | `0.5` | In page widths. Height follows the image's aspect. |
| `rotation` | number | `0` | Degrees clockwise about its centre. |
| `opacity` | number 0–1 | `1` | How much of the image shows. |

`glows` and `images` need `"mode": "inset"`; in simple mode they are a config error. An entry's own `background` replaces the top-level one, glows and images included.

### `shadow`

| Key | Type | Default | Description |
|---|---|---|---|
| `color` | hex string | `"#00000073"` | Shadow colour, alpha allowed. |
| `radius` | number | 5 % of the canvas's shorter side | Blur radius in pixels. |
| `offsetX` | number | `0` | Horizontal offset in pixels. |
| `offsetY` | number | 2 % of the canvas's shorter side | Vertical offset in pixels, positive = down. Rotated devices still cast downwards. |

Windows always cast a shadow in inset mode: this one if it's set, otherwise its defaults.

### `window`

How screenshots with `"frame": "window"` look. Sizes are in the screenshot's own pixels, so they scale with the window.

| Key | Type | Default | Description |
|---|---|---|---|
| `cornerRadius` | number | `36` | Corner radius: about a macOS 26 window's, captured at 2×. A capture with transparent corners of its own keeps them. |
| `borderWidth` | number | `2` | Hairline just inside the edge, as macOS draws round a window. `0` for none. |
| `borderColor` | hex string | `"#80808059"` | Hairline colour; the grey reads on light and dark windows alike. |

### `text`

| Key | Type | Default | Description |
|---|---|---|---|
| `position` | `"top"` \| `"bottom"` | `"top"` | Where the text block goes. The device is pushed to the opposite edge. |
| `title` | font object | bold 96 px white | Title style. |
| `subtitle` | font object | regular 56 px white @ 80 % | Subtitle style. |
| `spacing` | number | `0.4 × subtitle.size` | Vertical gap between title and subtitle. |
| `minScale` | number | `0.75` | With `devices`: the smallest the text may shrink to, as a multiple of its size, to keep `gap` from a device that crowds it. At most `1`. |
| `maxScale` | number | `1.5` | With `devices`: the largest the text may grow to, as a multiple of its size, to fill the room above (or below) them. At least `1`; `1` keeps the sizes as given. |
| `maxRotation` | number | `4` | With `devices`: the most, in degrees, the text may tilt to follow them. `0` keeps it level. |
| `anchor` | `"devices"` \| `"edge"` | `"devices"` | With `devices`: `devices` moves the fitted text towards them until it is `gap` away; `edge` keeps it `padding` from its edge of the canvas, so the room goes between the text and the devices instead. |
| `accentColor` | hex string | `"#0A84FF"` | Colour of each title's [`accent`](#screenshots). |

Font object:

| Key | Type | Default | Description |
|---|---|---|---|
| `font` | string \| null | `"system"` | `"system"` (or omitted) is the San Francisco UI font. Otherwise a PostScript name (`"AvenirNext-Bold"`), full name or family name (`"Avenir Next"`) of an installed font. Unknown names fall back to the system font with a warning — CoreText would otherwise silently substitute Helvetica. |
| `size` | number | `64` | Size in pixels of the output canvas. |
| `weight` | string \| null | font's own | `ultraLight`, `thin`, `light`, `regular`, `medium`, `semibold`, `bold`, `heavy`, `black`. Applied as a CoreText weight trait, so it works for the system font and for families like Avenir Next. Omit to use the exact face named in `font`. |
| `color` | hex string | `"#FFFFFF"` | Text colour, alpha allowed. |

Text is word-wrapped to the canvas width minus padding and centred. An entry's (or page's) `accent` names part of its title, such as one word, to draw in `text.accentColor`; only the first occurrence is coloured. Newlines in `title` / `subtitle` start a new line. If the text block leaves no room for the device the entry fails with `title/subtitle block leaves no room for the device`. With `devices` the text fits itself to them instead; see [Text with placed devices](#text-with-placed-devices).

### `screenshots[]`

| Key | Type | Default | Description |
|---|---|---|---|
| `path` | string | **required** unless every entry in `devices` has one | Input image, relative to the config file or absolute. `~` is expanded. With `devices`, the default `path` for devices that don't set one. |
| `title` | string | none | Inset mode title. |
| `subtitle` | string | none | Inset mode subtitle. |
| `accent` | string | none | Inset mode: part of `title` drawn in `text.accentColor`, e.g. `"secret."` in `"Every code.\nEvery secret."`. It must appear in the title. |
| `frame` | `"device"` \| `"window"` | top-level `frame` | Device frame or Mac window for this entry. |
| `device` | string | top-level `device` | Force a device for this entry. |
| `frameColor` | string | top-level `frameColor` | Frame colour for this entry. |
| `output` | string | input basename | Output file name without extension. |
| `background` | object | top-level `background` | Background for this entry (replaces, does not merge). |
| `landscapeSide` | `"left"` \| `"right"` | top-level `landscapeSide` | Notch side for this entry. |
| `bleed` | boolean | top-level `bleed` | Bleed for this entry. |
| `devices` | array | none | Inset mode: place one or more devices explicitly instead of using the automatic layout. See [`screenshots[].devices`](#screenshotsdevices). |
| `callouts` | array | none | Inset mode: enlarge parts of a device's screen. See [`screenshots[].callouts`](#screenshotscallouts). |
| `pages` | array | none | Inset mode: two or more pages make a panorama. Requires `devices`; replaces `title` / `subtitle`. See [`screenshots[].pages`](#screenshotspages). |

In inset mode an entry with neither `title` nor `subtitle` (on any page) renders with an empty text block and a warning.

`devices`, `callouts` and `pages` fail with a config error in simple mode.

### Layouts

Inset mode lays the device out automatically: fitted into the space the text leaves, pinned to the opposite edge. Everything below changes that, per entry.

**Page units.** Positions and sizes in `devices` and `callouts` are fractions of the page (the output canvas): `x` and `width` of its width, `y` of its height. `x` / `y` are the centre of the device or card. `0.5, 0.5` is the middle of the page; values below 0 or above 1 put things partly off the canvas, which is how hero crops work. In a panorama `x` keeps counting across pages, so `x: 1.5` is the middle of the second page.

**Drawing order**: background gradient, its glows, its images, devices (in array order, so later devices sit on top), callout outlines, callout cards, then text. Text is drawn last so a device that reaches into it stays behind it.

**Resolution.** A device drawn wider than its frame image is upscaled (a `width: 1.5` hero on a native-size iPhone 17 Pro canvas is about 1.35×), so it looks slightly softer than the rest of the image.

Recipes, each an entry in `screenshots` with `"mode": "inset"` at the top level:

```jsonc
// Bleed: the device fills the width under the text and runs off the bottom.
{ "path": "raw/home.png", "title": "Plan your day", "bleed": true }

// Hero crop: one oversized device, rotated, mostly off the canvas.
{ "title": "Every metric", "devices": [{ "path": "raw/dashboard.png", "x": 0.75, "y": 1.0, "width": 1.5, "rotation": -16 }] }

// Two devices, overlapping. The second is drawn on top.
{
  "title": "Light or dark",
  "devices": [
    { "path": "raw/dark.png",  "x": 0.66, "y": 0.6,  "width": 0.6, "rotation": 9,  "frameColor": "Deep Blue" },
    { "path": "raw/light.png", "x": 0.35, "y": 0.67, "width": 0.6, "rotation": -6 }
  ]
}

// Zoom callout: enlarge a region of the screenshot into a card. Works with the automatic layout too.
{
  "path": "raw/photos.png",
  "title": "Zoom in on the details",
  "callouts": [{ "region": { "x": 856, "y": 856, "width": 350, "height": 398 }, "x": 0.3, "y": 0.55, "scale": 2.2 }]
}

// Panorama: three images from one canvas; the middle device crosses into page 3.
{
  "output": "tour",
  "pages": [{ "title": "One" }, { "title": "Two" }, { "title": "Three" }],
  "devices": [
    { "path": "raw/a.png", "x": 0.5,  "y": 0.66, "width": 0.72 },
    { "path": "raw/b.png", "x": 1.6,  "y": 0.68, "width": 0.8, "rotation": 12 },
    { "path": "raw/c.png", "x": 2.44, "y": 0.72, "width": 0.72, "rotation": -6 }
  ]
}
```

Add `"shadow": true` at the top level to separate overlapping devices and lift callout cards off the background.

Style, on top of any layout:

```jsonc
{
  "mode": "inset",
  "background": {
    "colors": ["#020409", "#0A1A42"],
    // Light behind the device, and a faint logo behind the title.
    "glows": [{ "x": 0.6, "y": 0.7, "radius": 0.9, "color": "#0A84FF8C" }],
    "images": [{ "path": "art/logo.png", "x": 0.5, "y": 0.12, "width": 1.2, "rotation": -6, "opacity": 0.06 }]
  },
  // Big type that stays at the top, with one word in blue.
  "text": { "anchor": "edge", "maxScale": 1, "accentColor": "#4DA3FF", "title": { "size": 150, "weight": "bold" } },
  "screenshots": [{
    "title": "Every code.\nEvery secret.",
    "accent": "secret.",
    "devices": [{ "path": "raw/home.png", "x": 0.6, "y": 0.78, "width": 1.06, "rotation": -8 }],
    // A card lifted off the screen on a blue glow instead of the drop shadow.
    "callouts": [{
      "region": { "x": 36, "y": 336, "width": 608, "height": 608 },
      "x": 0.34, "y": 0.5, "scale": 1.4, "borderWidth": 0, "highlight": false,
      "shadow": { "color": "#0A84FFB3", "radius": 110, "offsetY": 0 }
    }]
  }]
}
```

#### Text with placed devices

Placed devices don't make room for the text, so the text fits itself to them:

- **Tilt.** It turns by half the tilt of the device or callout card nearest to it straight below (above, for `"position": "bottom"`) its centre, capped at `text.maxRotation` (4°). A device at `-16°` gets `-4°` text; an upright one, or none, keeps it level.
- **Size.** It scales between `text.minScale` and `text.maxScale` (0.75–1.5×) to fill the room between `padding` and the devices, but never onto more lines than it has at its given size.
- **Position.** It moves towards the devices until it is `gap` from the nearest one, measured around the turned text, so the space goes above it rather than between it and the devices. With `"anchor": "edge"` it stays at its edge instead, and the space goes between it and the devices.

Panorama pages share one scale and move the same distance, so their text lines up across the joins; each page tilts with its own device. The text is left at its edge, level and at its given size, if there is nothing in its way or something is within `gap` of it even at `minScale`. The automatic layout (no `devices`) always uses the given sizes; there the device already sits `gap` from the text.

### `screenshots[].devices`

| Key | Type | Default | Description |
|---|---|---|---|
| `path` | string | entry's `path` | Screenshot for this device. |
| `x` | number | `0.5` | Horizontal centre, in page widths. |
| `y` | number | `0.5` | Vertical centre, in page heights. |
| `width` | number | `0.8` | Device width (frame included), in page widths. Height follows the frame's aspect. |
| `rotation` | number | `0` | Degrees clockwise about the device's centre. |
| `frame` | `"device"` \| `"window"` | entry's, then top-level `frame` | Device frame or Mac window, so a window can sit beside a MacBook. |
| `device` | string | entry's, then top-level `device` | Force a device. |
| `frameColor` | string | entry's, then top-level `frameColor` | Frame colour. |
| `landscapeSide` | `"left"` \| `"right"` | entry's, then top-level `landscapeSide` | Notch side for a landscape screenshot. |

With `devices`, `deviceScale` and `bleed` don't apply; `gap` is what the text keeps from the devices (see [Text with placed devices](#text-with-placed-devices)). The first device decides the default output name, the canvas size when only one of `width` / `height` is given, and the native-size cap.

### `screenshots[].callouts`

A callout copies a rectangle of a device's screenshot into a card, enlarged, with a border (and the drop shadow, if `shadow` is set). By default the region is also outlined on the device so the two read as a pair.

| Key | Type | Default | Description |
|---|---|---|---|
| `region` | object | **required** | `{ "x", "y", "width", "height" }` in the screenshot's own pixels, top-left origin. Must lie inside the screenshot. |
| `device` | integer | `0` | Index into `devices` (0 is the automatically laid-out device when there is no `devices`). |
| `x` | number | over the region | Card centre, in page widths. |
| `y` | number | over the region | Card centre, in page heights. |
| `offsetX` | number | `0` | Moves the card from `x` / `y` (or from over the region), in the screenshot's own pixels along the device's axes, so it stays with the region when the device moves, grows or tilts. Positive is right. |
| `offsetY` | number | `0` | As `offsetX`; positive is down the screen. |
| `scale` | number | `1.5` | Card size relative to the region's size on the device. |
| `rotation` | number | the device's | Card rotation in degrees clockwise. |
| `cornerRadius` | number | 3 % of the canvas's shorter side | Card corner radius in pixels. |
| `borderWidth` | number | 0.8 % of the canvas's shorter side | Card border in pixels. `0` for none. |
| `borderColor` | hex string | `"#FFFFFF"` | Card border and region outline colour. |
| `highlight` | boolean | `true` | Outline the region on the device. |
| `shadow` | `true` \| `false` \| object | top-level `shadow` | The card's own shadow, replacing the one devices cast: `false` for none, `true` for the defaults, or a [`shadow`](#shadow) object. With `offsetY: 0` and a colour, it is a glow around the card. |

A card left over its region (no `x` / `y`), at the device's rotation, covers the region completely; with a small `scale` its edges stay in the gaps around it, so nothing half-hidden shows at its edges. `offsetX` / `offsetY` nudge it off-centre without losing that.

### `screenshots[].pages`

Two or more pages turn an entry into a panorama: one canvas `pages.length` pages wide, cut into separate images written as `<output>-1`, `<output>-2`, …. The background gradient spans the whole canvas and devices can cross the joins, so the images line up when shown side by side, as on the App Store. Each page has its own text, styled and positioned by `text` like any other entry.

| Key | Type | Default | Description |
|---|---|---|---|
| `title` | string | none | Title for this page. |
| `subtitle` | string | none | Subtitle for this page. |
| `accent` | string | none | Part of this page's `title` drawn in `text.accentColor`. |

A panorama needs `devices` (the automatic layout only handles one device on one page). Setting the entry's `title`, `subtitle` or `accent` as well is a config error. `--only` matches the entry's `output` name, not the numbered files.

---

## How images are built

1. **Detect** the device from the screenshot's pixel size (either orientation for iPhone and iPad; Macs only landscape). `--device` / `device` overrides; if the forced device's size differs from the screenshot, the screenshot is scaled to fill the frame's screen and a warning is printed. A window (`frame: window`) skips this and the next step.
2. **Fetch the frame** for that device and colour from the cache, downloading it if needed. A config with only windows never touches the cache or the network.
3. **Composite at the frame's native pixel size.** The screenshot is aspect-filled into the screen cutout and clipped to the device's real display corner radius; the frame is drawn on top so the notch / Dynamic Island covers it. Landscape iPhone and iPad screenshots rotate the frame (90° counter-clockwise for `left`, clockwise for `right`); Mac frames are drawn landscape already. A window is the screenshot at its own size, with its corners rounded and a hairline inside its edge.
4. **Size the canvas** (`width` / `height` rules above, using the first device; 2880×1800 for Mac) and **aspect-fit** the framed image into it, centred.
5. **Simple mode**: fill the background if one is set, draw the framed image.
   **Inset mode**: fill the background, draw its glows and images, and measure the title and subtitle. Place the device: by default fitted into what the text leaves (full width minus `padding`, pinned to the edge opposite the text with `gap` between them); with `bleed`, sized to that width and allowed to run off the far edge; with `devices`, wherever each one says, after which the text tilts, scales and moves to sit `gap` from them. Draw the devices with their shadow (a window's own, if `shadow` isn't set), callout outlines and cards, then the text at `position`. A panorama does all of this on one canvas `pages` wide and then cuts it into pages.
6. **Write** PNG (RGBA) or JPEG (flattened), one file per page.

---

## Devices

Detection is by exact pixel size. `framer list-devices` prints the full table. `--device` accepts the name or any alias, case-insensitive.

| Screenshot size | Detected as | Other devices at this size (aliases and lower-priority frames) |
|---|---|---|
| 1320×2868 | iPhone 17 Pro Max | iPhone 16 Pro Max |
| 1206×2622 | iPhone 17 Pro | iPhone 17, iPhone 16 Pro |
| 1290×2796 | iPhone 16 Plus | iPhone 15 Plus, 15 Pro Max, 14 Pro Max |
| 1179×2556 | iPhone 16 | iPhone 15, 15 Pro, 14 Pro |
| 1170×2532 | iPhone 14 | iPhone 16e, 17e, 13, 13 Pro, 12, 12 Pro |
| 1284×2778 | iPhone 14 Plus | iPhone 13 Pro Max, 12 Pro Max |
| 1080×2340 | iPhone 13 Mini | iPhone 12 Mini |
| 1260×2736 | iPhone Air | — |
| 1242×2688 | iPhone 11 Pro Max | iPhone XS Max |
| 1125×2436 | iPhone 11 Pro | iPhone XS, X |
| 828×1792 | iPhone 11 | iPhone XR |
| 1242×2208 | iPhone 8 Plus | iPhone 7 Plus, 6s Plus |
| 750×1334 | iPhone SE | iPhone 8, 7, 6s |
| 640×1136 | iPhone 5s | iPhone 5c |
| 2007×2853 | iPhone Duo Inner | — |
| 1398×2034 | iPhone Duo Outer | iPhone Duo |
| 2064×2752 | iPad Pro 13-inch (M4) | iPad Air 13-inch |
| 2048×2732 | iPad Pro (12.9-inch) (4th generation) | iPad Pro |
| 1668×2420 | iPad Pro 11-inch (M4) | — |
| 1668×2388 | iPad Pro (11-inch) | — |
| 1640×2360 | iPad Air (2020) | iPad Air 4/5, Air 11-inch, iPad 10th gen, iPad (A16) |
| 1620×2160 | iPad 10.2 | iPad 7th–9th gen |
| 1536×2048 | iPad Mini (2019) | iPad Air 2 |
| 3072×1920 | MacBook Pro 16 | — |
| 2880×1800 | MacBook Pro 15 | — |
| 2560×1600 | MacBook Air | MacBook Pro 13 |
| 1440×900 | MacBook Air (13-inch, 2017) | — |
| 1280×800 | MacBook Pro (13-inch, 2012) | — |

Mac sizes are landscape, as the frames are drawn, and are only detected that way round. The four 16:10 sizes the Mac App Store takes are all detected, so a full-screen capture at any of them goes straight into a MacBook.

The iPhone Duo is the folding iPhone. Its two screens are separate devices (`Night Sky` and `Star White` frames). The outer screen's corners differ, 8 pt at the hinge on the left and 59 pt on the right, so the screenshot is clipped with each corner's own radius.

When several devices share a size, the newest is detected by default; pass `--device` to pick another (e.g. `--device "iPhone 16 Pro"` for the titanium frames on a 1206×2622 screenshot).

**Borrowed frames.** Some current devices have no frame in frameit-frames. They use the closest one and the screenshot is aspect-filled into it; the small overflow disappears under the bezel.

| Screenshot | Frame used | Crop |
|---|---|---|
| iPhone 15 / 15 Pro / 16e / 17e | same-size older frame (exact) | none |
| iPhone Air (1260×2736) | iPhone 17 | ~1 px |
| iPad Pro 13" M4, iPad Air 13" (2064×2752) | iPad Pro 12.9" (4th gen) | ~0.7 % |
| iPad Pro 11" M4 (1668×2420) | iPad Pro 11" | 16 px top/bottom |
| MacBook Pro 15" (2880×1800) | MacBook Pro 16" | none (same 16:10) |
| MacBook Air 13" 2017 (1440×900) | MacBook Air | none (same 16:10) |
| MacBook Pro 13" 2012 (1280×800) | MacBook Pro 13" | none (same 16:10) |

iPad mini 6/7 (1488×2266) is deliberately unsupported: the nearest frame would crop 3 %. Force it with `--device "iPad Air (2020)"` if you accept that. The notched MacBooks (14", 15" and 16" since 2021) have no frame in frameit-frames and aren't 16:10, so their screenshots go in as windows or, cropped or resized to 16:10, in a MacBook.

### Mac

The Mac App Store takes screenshots at 1280×800, 1440×900, 2560×1600 or 2880×1800, from any Mac. So for Mac screenshots, windows and MacBooks alike, the canvas defaults to 2880×1800, a single `width` or `height` keeps 16:10, and nothing goes above 2880×1800, whatever the capture's own size.

There are two ways to show a Mac app:

- **In a MacBook** (`"frame": "device"`, the default): a full-screen capture, detected by its size like an iPhone's.
- **As a window** (`"frame": "window"`): a capture of the app's window at any size, drawn with rounded corners and a hairline (see [`window`](#window)), casting the default [`shadow`](#shadow) in inset mode. This is the usual Mac App Store look. Capture at 2× (a Retina display), without the window's own shadow (`screencapture -o -l <window>`, or ScreenCaptureKit's `ignoreShadowsSingleWindow`), so the framer's shadow is the only one.

Everything in [Layouts](#layouts) works on the landscape canvas: placed devices and windows, callouts, panoramas, text fitted to them. Sizes given as a share of the page (the default `padding`, shadow and callout corners) are taken from its shorter side, so they look the same as on a portrait page.

```jsonc
// A window under the title, and a Settings window over it.
{
  "mode": "inset",
  "frame": "window",
  "output": { "width": 2880, "height": 1800 },
  "screenshots": [{
    "title": "Every code. Every secret.",
    "devices": [
      { "path": "raw/main.png", "x": 0.44, "y": 0.64, "width": 0.72 },
      { "path": "raw/settings.png", "x": 0.82, "y": 0.6, "width": 0.25 }
    ]
  }]
}
```

---

## Frames cache

Frames come from the `gh-pages` branch of [fastlane/frameit-frames](https://github.com/fastlane/frameit-frames) (`latest/`). The upstream repo is community-maintained and updates infrequently (roughly yearly; iPhone 16/17 frames arrived in 2026), which is why the borrowed-frame aliases above exist.

```
~/Library/Caches/device-screenshot-framer/frames/
  current-version                 # e.g. 1772014847
  1772014847/
    files.json                    # upstream file list
    offsets.json                  # screen cutout position per frame
    Apple iPhone 17 Pro Silver.png
    ...
```

- The manifest (`files.json`, `offsets.json`) is fetched once and reused; it is only re-checked when a needed frame is missing or with `download-frames --force`.
- Each frame PNG (~0.5 MB) is downloaded the first time that device + colour is used.
- If the network is unreachable, the cached version is used with a warning.
- Override the location with `--cache-dir` or `FRAMER_CACHE_DIR`.

---

## Using FramerCore as a library

The package exports a `FramerCore` library; the CLI is a thin wrapper over it.

```swift
// Package.swift
.package(url: "https://github.com/badbundle/device-screenshot-framer.git", branch: "main")
// target dependency:
.product(name: "FramerCore", package: "device-screenshot-framer")
```

High level — one call per screenshot:

```swift
import FramerCore

let store = FrameStore()                       // default cache + upstream URL
let renderer = Renderer(store: store)

let job = RenderJob(
    input: URL(fileURLWithPath: "shot.png"),
    outputBase: URL(fileURLWithPath: "out/shot"),   // extension added from `format`
    format: .png,
    mode: .inset,
    frameColor: "Deep Blue",
    requestedWidth: 1206,
    background: GradientSpec(colors: [try RGBAColor(hex: "#0F172A"), try RGBAColor(hex: "#7C3AED")], angleDegrees: 160),
    inset: RenderJob.InsetSettings(
        title: "Toggles. So many toggles.",
        subtitle: "Flip them. Flip them back.",
        titleStyle: TextStyle(font: FontSpec(size: 92, weight: .bold), color: .white),
        subtitleStyle: TextStyle(font: FontSpec(size: 52), color: .white),
        position: .top, spacing: 20, padding: 90, gap: 56, deviceScale: 1
    )
)

let (outcomes, failures) = await renderer.run([job])
```

For layouts, `RenderJob.InsetSettings` also takes `bleed`, `shadow: ShadowSpec?`, `textScale: ClosedRange<Double>`, `maxTextRotation`, `devices: [RenderJob.PlacedDevice]` (each with its own `input` and a `DevicePlacement`), `callouts: [CalloutSpec]` and `pages: [RenderJob.Page]`, and for style `accent`, `accentColor`, `textAnchor: TextAnchor`, `glows: [GlowSpec]` and `backgroundImages: [BackgroundImageSpec]`, mirroring the config keys. `RenderJob` takes `clampsSize` and `opaque` for `output.clamp` and `output.opaque`. `RenderJob.outputURLs` lists the files a job writes.

`Renderer.run` never throws; it returns per-job outcomes and errors. `Outcome.outputs` has one URL per page and `Outcome.screens` one entry per device. For finer control, `Renderer.prepare(_:manifest:)` (async: detect device, fetch frame) and `Renderer.render(_:)` (synchronous: all CoreGraphics work) can be called separately. Loading a config file: `ConfigLoader.load(url)` → `ConfigLoader.jobs(from:baseDirectory:)`.

`RenderJob` and `RenderJob.PlacedDevice` take `frameStyle: FrameStyle` (`.device` or `.window`), and `RenderJob` the `window: WindowStyle` its windows are drawn with. A window's `Renderer.Screen` has no `device` or `frame`, so `Screen.device`, `Screen.frame`, `Outcome.device` and `Outcome.frameColor` are optional, and `Renderer.prepare` takes a `nil` manifest when every screenshot is a window.

Lower-level pieces, all public:

| Type | Role |
|---|---|
| `DeviceCatalog` / `Device` | The device table: `detect(PixelSize)`, `named(String)`, `macAppStoreSizes`, `macCanvas`. `Device.cornerRadii` (`CornerRadii`) holds each screen corner's radius; `cornerRadius` is the largest. `Device.frameOrientation` says how its frame is drawn, and `canRotate` whether it turns for the other orientation. |
| `FrameStore` / `FrameManifest` / `FrameResolver` | Download, cache and resolve frames and their screen offsets. `FrameStore.fetch` is injectable for tests. |
| `FrameGeometry` / `OrientedGeometry` | Cutout rect, aspect-fill/fit maths, landscape transforms. |
| `FrameCompositor` | Screenshot + frame → framed `CGImage` at native size. |
| `FrameStyle` / `WindowStyle` / `WindowCompositor` | Device frame or Mac window; how a window looks; screenshot → window `CGImage`. |
| `SimpleRenderer` / `InsetRenderer` / `InsetLayout` | The two output modes; `InsetLayout.compute` is pure layout maths. `InsetRenderer.render(layers:callouts:canvas:background:backdrop:pages:style:)` draws several devices and pages. |
| `DevicePlacement` / `PlacedRect` | Device positions in page units, and the resolved (rotated) rect on the canvas. |
| `CalloutSpec` / `CalloutShadow` / `CalloutLayout` / `CalloutRenderer` | Zoom callouts: settings, each card's shadow, pure layout maths, drawing. |
| `GlowSpec` / `BackgroundImageSpec` / `InsetRenderer.Backdrop` | Glows and pictures over the background gradient; `InsetRenderer.render(…backdrop:…)` draws them. |
| `ShadowSpec` | Drop shadow under devices and callout cards. |
| `TextRenderer` / `TextStyle` / `TextAccent` / `TextAnchor` / `FontSpec` / `FontWeight` | CoreText measuring and drawing, the accented part of a title, where fitted text sits. |
| `GradientSpec` / `RGBAColor` | Backgrounds and colours. |
| `ImageLoader` / `ImageWriter` / `OutputFormat` | ImageIO in and out. |
| `FramerConfig` and friends | `Codable` config schema. |
| `FramerError` | Every error the library throws, with a human-readable `description`. |

`CGImage` / `CGContext` are never held across `await`; `FrameStore` returns only URLs and value types, so the library is safe under Swift 6 strict concurrency.

---

## Reproducing the example images

The images at the top were made from iOS Simulator screenshots of the Settings app. Configs live in [`docs/examples/`](docs/examples/); they expect the raw screenshots in `docs/examples/raw/`.

```sh
# Capture (any booted iPhone / iPad simulator; Settings for variety)
xcrun simctl launch booted com.apple.Preferences
xcrun simctl io booted screenshot docs/examples/raw/settings-light.png
xcrun simctl ui booted appearance dark
xcrun simctl io booted screenshot docs/examples/raw/settings-dark.png

# Simple mode
framer frame docs/examples/raw/settings-light.png -o out --color "Cosmic Orange"
framer frame docs/examples/raw/settings-dark.png  -o out --width 900 --color "Deep Blue" --background "#E2E8F0,#CBD5E1"

# Inset mode
framer render --config docs/examples/inset.json          # text on top; iPhone + iPad
framer render --config docs/examples/inset-bottom.json   # text at bottom, Avenir Next
framer render --config docs/examples/inset-solid.json    # solid background, deviceScale 0.9

# Layouts (iPhone 17 Pro simulator; also needs raw/photos.png, raw/maps.png and raw/maps-dark.png
# captured from Photos and Maps the same way)
framer render --config docs/examples/layouts.json        # bleed, hero crop, two devices, callout
framer render --config docs/examples/panorama.json       # three-page panorama

# Mac (raw/mac-window.png: a Mac app's main window, and raw/mac-settings-dark.png: its Settings window in dark,
# each captured at 2x without its shadow)
framer render --config docs/examples/mac-desktop.json    # a 2560x1600 "desktop" from the window, for the MacBook
framer render --config docs/examples/mac.json            # window, two windows with a callout, MacBook
```

The committed PNGs are downscaled to 640 px for the README (the Mac ones to 900 px); the tool's output is full resolution.

---

## Development

```sh
swift build
swift test          # 172 tests; synthetic frames, no network
```

- `Sources/FramerCore` — the library (device table, frame store, geometry, rendering, config, pipeline).
- `Sources/framer` — the CLI (swift-argument-parser).
- `Tests/FramerCoreTests` — swift-testing suites. Frames and screenshots are generated in-process; the frame store is tested with an injected in-memory fetcher.
- CI runs `swift build`, `swift test` and a release-build smoke test on `macos-15` (Xcode 16.4) and `macos-26`.

Everything renders through CoreGraphics in top-left pixel coordinates; the only y-flips are `CGRect.flipped(in:)` and, for rotated drawing, `CGAffineTransform.flipY(height:)`.
