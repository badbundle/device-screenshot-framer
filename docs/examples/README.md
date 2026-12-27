# Example images

<table>
  <tr>
    <td align="center"><img src="simple.png" width="200" alt="Settings in a Cosmic Orange iPhone 17 Pro frame"><br><sub>simple mode, native size</sub></td>
    <td align="center"><img src="simple-width-bg.png" width="200" alt="Dark-mode Settings in a Deep Blue frame on a grey gradient"><br><sub>simple mode, <code>--width 900</code>, gradient</sub></td>
    <td align="center"><img src="inset-top.png" width="200" alt="Inset mode with the title Toggles. So many toggles."><br><sub>inset mode, text on top</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="inset-bottom.png" width="200" alt="Inset mode with text at the bottom in Avenir Next"><br><sub>inset mode, text at bottom, Avenir Next</sub></td>
    <td align="center"><img src="inset-solid.png" width="200" alt="Inset mode with a solid blue background and a smaller device"><br><sub>solid background, <code>deviceScale 0.9</code></sub></td>
    <td align="center"><img src="ipad.png" width="200" alt="iPad Settings in an iPad Pro frame on a green gradient"><br><sub>iPad Pro 13" via a borrowed frame</sub></td>
  </tr>
</table>

<table>
  <tr>
    <td align="center"><img src="bleed.png" width="200" alt="Settings in a Cosmic Orange frame running off the bottom of an orange gradient"><br><sub><code>bleed</code></sub></td>
    <td align="center"><img src="hero.png" width="200" alt="An oversized, tilted Maps screenshot cropped by the canvas"><br><sub>hero crop: one large, rotated device</sub></td>
    <td align="center"><img src="two-devices.png" width="200" alt="Light and dark Settings in two overlapping, tilted frames"><br><sub>two devices</sub></td>
    <td align="center"><img src="callout.png" width="200" alt="Photos library with one photo enlarged in a card beside the device"><br><sub>zoom callout</sub></td>
  </tr>
</table>

<table>
  <tr>
    <td align="center"><img src="panorama-1.png" width="200" alt="Panorama page 1"></td>
    <td align="center"><img src="panorama-2.png" width="200" alt="Panorama page 2, with a tilted Maps device crossing into page 3"></td>
    <td align="center"><img src="panorama-3.png" width="200" alt="Panorama page 3"></td>
  </tr>
  <tr><td colspan="3" align="center"><sub>panorama: one canvas cut into three App Store images</sub></td></tr>
</table>

<table>
  <tr>
    <td align="center"><img src="mac-window.png" width="280" alt="A Mac app's window, frameless, with a shadow under a title"><br><sub><code>"frame": "window"</code></sub></td>
    <td align="center"><img src="mac-two-windows.png" width="280" alt="A light main window and a dark Settings window, with one row called out"><br><sub>two windows and a callout</sub></td>
    <td align="center"><img src="mac-macbook.png" width="280" alt="A full-screen Mac capture in a MacBook Air frame"><br><sub>MacBook Air</sub></td>
  </tr>
  <tr><td colspan="3" align="center"><sub>Mac App Store, 2880×1800</sub></td></tr>
</table>

## Reproducing them

The iPhone and iPad images were made from iOS Simulator screenshots of the Settings, Photos and Maps apps. The configs are in this folder and expect the raw screenshots in `docs/examples/raw/`, which is not committed. Run everything from the root of the repository.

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

The committed PNGs are downscaled to 640 px (the Mac ones to 900 px); the tool's output is full resolution.
