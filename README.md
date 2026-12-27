# device-screenshot-framer

`framer` is a macOS command-line tool that turns iPhone, iPad and Mac screenshots into App Store images. It puts each one in an Apple device frame, or shows it as a Mac window, and can add a title, a subtitle and a background.

<table>
  <tr>
    <td align="center"><img src="docs/examples/simple.png" width="180" alt="Settings in a Cosmic Orange iPhone 17 Pro frame"></td>
    <td align="center"><img src="docs/examples/inset-top.png" width="180" alt="A framed iPhone under the title Toggles. So many toggles."></td>
    <td align="center"><img src="docs/examples/two-devices.png" width="180" alt="Light and dark Settings in two overlapping, tilted frames"></td>
    <td align="center"><img src="docs/examples/mac-window.png" width="280" alt="A Mac app's window with a shadow under a title"></td>
  </tr>
</table>

[More examples](docs/examples/), with the configs that made them.

- Detects the device from the screenshot's size, in portrait or landscape.
- Renders one image from the command line, or a whole set from a JSON config.
- Lays out titles, gradients, tilted and overlapping devices, zoom callouts and panoramas.
- Needs no Ruby, ImageMagick or Node. Frames are downloaded from [fastlane/frameit-frames](https://github.com/fastlane/frameit-frames) when first used, then cached.

## Install

Requires macOS 14 or later, and Xcode 16 or later to build.

```sh
git clone https://github.com/badbundle/device-screenshot-framer.git
cd device-screenshot-framer
swift build -c release
cp .build/release/framer /usr/local/bin/   # or anywhere on your PATH
```

## Use

```sh
# Frame screenshots
framer frame shots/*.png -o framed/ --color "Deep Blue"

# Add titles and backgrounds from a config
framer init      # writes a sample framer.json
framer render    # renders every entry in it
```

The full reference is in the tool:

```sh
framer --help                # every command
framer help frame            # a command's options
framer help config           # the config file, and a topic for each part of it
framer help config devices   # one of those topics
framer list-devices          # devices, screenshot sizes and frame colours
```

## Use it from Swift

The package also exports the `FramerCore` library, which the CLI is a thin wrapper over. Its types are documented in the source; start with `Renderer` and `RenderJob`.

```swift
import FramerCore

let job = RenderJob(
    input: URL(fileURLWithPath: "shot.png"),
    outputBase: URL(fileURLWithPath: "framed/shot"),   // the format adds the extension
    frameColor: "Deep Blue"
)
let (outcomes, failures) = await Renderer(store: FrameStore()).run([job])
```

## Develop

`swift build` and `swift test`. The tests need no network. [`AGENTS.md`](AGENTS.md) has the conventions.
