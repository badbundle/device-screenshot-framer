import ArgumentParser

/// The config file reference. Every topic is only a help screen, named after the config key it documents, so
/// `framer help config text` and `framer config text` print the same thing.
///
/// Keep lines under 80 columns: ArgumentParser wraps longer ones without the table's indent.
struct ConfigCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "config",
        abstract: "Explain the JSON config that `framer render` reads.",
        discussion: """
            Only `screenshots` is required. This is a complete config:

              { "screenshots": [{ "path": "a.png" }] }

            `framer init` writes a fuller one to start from.

            KEYS:
              outputDirectory   Where files are written, relative to the config file.
                                --output-dir overrides it. (default: "framed")
              output            Canvas size and file format. See topic `output`.
              mode              simple: frame only. inset: frame, text and background.
                                (default: simple)
              frame             device: an Apple device frame. window: a frameless Mac
                                window, for any size of screenshot. (default: device)
              window            How windows look. See topic `window`.
              device            Device name or alias, as in `framer list-devices`.
                                (default: detected from the screenshot's pixel size)
              frameColor        Frame colour. (default: the device's default)
              landscapeSide     left or right: the side the notch / Dynamic Island is
                                on in landscape iPhone and iPad screenshots.
                                (default: left)
              background        Colour, gradient, glows and pictures. See topic
                                `background`. (default: transparent in simple mode,
                                white in inset mode)
              screenshots       Required. One entry per image or panorama. See topic
                                `screenshots`.

            INSET MODE KEYS:
              text              Title and subtitle styling. See topic `text`.
              padding           Pixels from the canvas edge to the text and the device.
                                (default: 5% of the canvas's shorter side)
              gap               Pixels between the text and the device.
                                (default: same as padding)
              deviceScale       Multiplier on the device's size in the space the text
                                leaves. 1 fills it. With bleed, a multiplier on the
                                device's width. (default: 1)
              bleed             Size the device to the text's width and let it run off
                                the edge opposite the text. (default: false)
              shadow            Drop shadow under devices and callouts. true, or an
                                object: see topic `shadow`. (default: none)

            The device fills the space the text leaves, pinned to the opposite edge. To
            place it yourself, or to show several, see topic `devices`; `deviceScale` and
            `bleed` don't apply then.

            Relative paths resolve against the config file's directory. Colours are
            "#RGB", "#RGBA", "#RRGGBB" or "#RRGGBBAA".
            """,
        subcommands: topics
    )

    static let topics: [any ParsableCommand.Type] = [
        Output.self, Screenshots.self, Text.self, Background.self, Shadow.self, Window.self,
        Devices.self, Callouts.self, Pages.self,
    ]

    struct Output: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "output",
            abstract: "Canvas size and file format.",
            discussion: """
                KEYS:
                  width         Canvas width in pixels.
                  height        Canvas height in pixels.
                  format        png or jpeg. JPEG is flattened onto white where there is
                                no background. (default: png)
                  jpegQuality   0 to 1. (default: 0.9)
                  clamp         Keep the canvas within the screenshot's native size. false
                                allows a larger one, such as the App Store's 3840x1646
                                product page header. (default: true)
                  opaque        PNG only: no alpha channel, flattened onto white, as the
                                App Store's creative assets need. (default: false)

                Give both dimensions for an exact canvas, one to follow the framed image's
                aspect ratio, or neither for the screenshot's native size.

                Mac screenshots, windows and MacBooks alike, use 2880x1800, the Mac App
                Store's largest size, in place of the native size: it is the default, the
                limit, and the aspect ratio one dimension follows.
                """
        )
    }

    struct Screenshots: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "screenshots",
            abstract: "One entry per image or panorama.",
            discussion: """
                KEYS:
                  path            Input image, PNG or JPEG. Required unless every entry in
                                  `devices` has its own.
                  output          Output file name without extension.
                                  (default: the input's name)

                These replace the top-level key of the same name for this entry:
                  frame           device or window.
                  device          Device name or alias.
                  frameColor      Frame colour.
                  landscapeSide   left or right.
                  background      Replaced whole, glows and images included.
                  bleed           true or false. Inset mode.

                INSET MODE KEYS:
                  title           Text above or below the device. A newline starts a new
                  subtitle        line; long lines wrap.
                  accent          Part of the title to draw in `text.accentColor`. Only its
                                  first occurrence is coloured.
                  devices         Place one or more devices yourself. See topic `devices`.
                  callouts        Enlarge parts of a screen. See topic `callouts`.
                  pages           Make a panorama. See topic `pages`.

                EXAMPLE:
                  "screenshots": [
                    { "path": "raw/home.png", "title": "Plan your day",
                      "subtitle": "Everything in one place", "accent": "your day" },
                    { "path": "raw/detail.png", "title": "Dive in", "bleed": true,
                      "frameColor": "Silver", "output": "02-detail" }
                  ]
                """
        )
    }

    struct Text: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "text",
            abstract: "Title and subtitle styling (inset mode).",
            discussion: """
                KEYS:
                  position      top or bottom. The device goes to the opposite edge.
                                (default: top)
                  title         Font object. (default: system, 96, bold, #FFFFFF)
                  subtitle      Font object. (default: system, 56, regular, #FFFFFFCC)
                  spacing       Pixels between title and subtitle.
                                (default: 0.4 x the subtitle's size)
                  accentColor   Colour of each title's `accent`. (default: #0A84FF)

                FONT OBJECT:
                  font          "system", or the PostScript, full or family name of an
                                installed font. An unknown name falls back to the system
                                font with a warning. (default: system)
                  size          Pixels on the output canvas. (default: 64)
                  weight        ultraLight, thin, light, regular, medium, semibold, bold,
                                heavy or black. (default: the font's own)
                  color         (default: #FFFFFF)

                WITH PLACED DEVICES:
                With `devices`, the text fits itself to them: it tilts with the nearest one,
                grows or shrinks to fill the room, and moves until it is `gap` away. Pages of
                a panorama share one size and one line. These keys set the limits:

                  minScale      Smallest size, as a multiple of the given one.
                                (default: 0.75)
                  maxScale      Largest size, as a multiple of the given one. 1 keeps it
                                as given. (default: 1.5)
                  maxRotation   Most it may tilt, in degrees. 0 keeps it level.
                                (default: 4)
                  anchor        devices: move towards the devices. edge: stay `padding`
                                from the canvas edge. (default: devices)
                """
        )
    }

    struct Background: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "background",
            abstract: "Colour, gradient, glows and pictures.",
            discussion: """
                KEYS:
                  colors      Required. One colour for a solid fill, more for a gradient.
                  angle       Gradient direction in degrees, as in CSS: 0 is bottom to top,
                              90 left to right, 180 top to bottom. (default: 180)
                  locations   Colour stops from 0 to 1, one per colour.
                              (default: evenly spaced)
                  glows       Inset mode: soft light over the gradient, drawn in order.
                  images      Inset mode: pictures over the glows, under the devices.

                GLOWS:
                  color       Required. Colour at the centre; its alpha sets the strength.
                  x           Centre, in page widths. (default: 0.5)
                  y           Centre, in page heights. (default: 0.5)
                  radius      Where it fades out, in page widths. (default: 0.5)

                IMAGES:
                  path        Required. PNG or JPEG.
                  x           Centre, in page widths. (default: 0.5)
                  y           Centre, in page heights. (default: 0.5)
                  width       In page widths. Height follows. (default: 0.5)
                  rotation    Degrees clockwise. (default: 0)
                  opacity     0 to 1. (default: 1)

                Topic `devices` explains page units.

                EXAMPLE:
                  "background": {
                    "colors": ["#020409", "#0A1A42"],
                    "glows": [{ "x": 0.6, "y": 0.7, "radius": 0.9, "color": "#0A84FF8C" }],
                    "images": [{ "path": "art/logo.png", "y": 0.12, "width": 1.2,
                                 "opacity": 0.06 }]
                  }
                """
        )
    }

    struct Shadow: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "shadow",
            abstract: "Drop shadow under devices and callouts (inset mode).",
            discussion: """
                Set `shadow` to true for the defaults, or to an object:

                KEYS:
                  color     (default: #00000073)
                  radius    Blur in pixels. (default: 5% of the canvas's shorter side)
                  offsetX   Pixels to the right. (default: 0)
                  offsetY   Pixels down, however the device is rotated.
                            (default: 2% of the canvas's shorter side)

                Windows cast the default shadow even when `shadow` is not set.
                """
        )
    }

    struct Window: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "window",
            abstract: "How Mac windows look (`\"frame\": \"window\"`).",
            discussion: """
                KEYS (in the screenshot's own pixels, so they scale with the window):
                  cornerRadius   Transparent corners in the capture are kept.
                                 (default: 36, about a macOS 26 window at 2x)
                  borderWidth    Hairline just inside the edge. 0 for none. (default: 2)
                  borderColor    (default: #80808059)

                Capture the window at 2x without its own shadow, so the one framer draws is
                the only one: `screencapture -o -l <window id>`.

                EXAMPLE, a main window with a Settings window over it:
                  {
                    "mode": "inset",
                    "frame": "window",
                    "screenshots": [{
                      "title": "Every code. Every secret.",
                      "devices": [
                        { "path": "raw/main.png", "x": 0.44, "y": 0.64, "width": 0.72 },
                        { "path": "raw/settings.png", "x": 0.82, "y": 0.6, "width": 0.25 }
                      ]
                    }]
                  }
                """
        )
    }

    struct Devices: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "devices",
            abstract: "Place one or more devices in an entry (inset mode).",
            discussion: """
                KEYS:
                  path            Screenshot. (default: the entry's path)
                  x               Centre, in page widths. (default: 0.5)
                  y               Centre, in page heights. (default: 0.5)
                  width           Width with its frame, in page widths. (default: 0.8)
                  rotation        Degrees clockwise. (default: 0)

                These replace the entry's key of the same name for this device:
                  frame           device or window, so a window can sit beside a MacBook.
                  device          Device name or alias.
                  frameColor      Frame colour.
                  landscapeSide   left or right.

                PAGE UNITS:
                Positions and sizes are fractions of the page, the output canvas: 0.5, 0.5 is
                its middle, and values below 0 or above 1 put a device partly off it. In a
                panorama x keeps counting, so 1.5 is the middle of the second page.

                Later devices are drawn on top, and text on top of them all. The first device
                sets the default output name and canvas size. A device drawn wider than its
                frame image is upscaled, so it looks slightly soft.

                EXAMPLES:
                  One oversized, tilted device, partly off the canvas:
                    { "title": "Every metric", "devices": [
                      { "path": "raw/dashboard.png",
                        "x": 0.75, "y": 1.0, "width": 1.5, "rotation": -16 }
                    ] }

                  Two overlapping devices:
                    { "title": "Light or dark", "devices": [
                      { "path": "raw/dark.png",
                        "x": 0.66, "y": 0.6, "width": 0.6, "rotation": 9 },
                      { "path": "raw/light.png",
                        "x": 0.35, "y": 0.67, "width": 0.6, "rotation": -6 }
                    ] }
                """
        )
    }

    struct Callouts: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "callouts",
            abstract: "Enlarge parts of a screen into cards (inset mode).",
            discussion: """
                KEYS:
                  region         Required. { "x", "y", "width", "height" } in the
                                 screenshot's pixels, from its top left.
                  device         Index into `devices`. (default: 0)
                  x              Card centre, in page widths. (default: over the region)
                  y              Card centre, in page heights. (default: over the region)
                  offsetX        Moves the card right, in the screenshot's pixels along the
                                 device's axes, so it follows the device. (default: 0)
                  offsetY        The same, down the screen. (default: 0)
                  scale          Size relative to the region on the device. (default: 1.5)
                  rotation       Degrees clockwise. (default: the device's)
                  cornerRadius   Pixels. (default: 3% of the canvas's shorter side)
                  borderWidth    Pixels, 0 for none.
                                 (default: 0.8% of the canvas's shorter side)
                  borderColor    Border and region outline. (default: #FFFFFF)
                  highlight      Outline the region on the device. (default: true)
                  shadow         The card's own: false for none, true for the defaults, or
                                 an object. (default: the top-level `shadow`)

                Topic `devices` explains page units.

                EXAMPLE:
                  { "path": "raw/photos.png", "title": "Zoom in", "callouts": [
                    { "region": { "x": 856, "y": 856, "width": 350, "height": 398 },
                      "x": 0.3, "y": 0.55, "scale": 2.2 }
                  ] }

                For a glow in place of a drop shadow:
                  "shadow": { "color": "#0A84FFB3", "radius": 110, "offsetY": 0 }
                """
        )
    }

    struct Pages: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "pages",
            abstract: "Cut one wide canvas into a panorama (inset mode).",
            discussion: """
                Two or more pages make one canvas that many pages wide, written as
                <output>-1, <output>-2 and so on. The background spans all of them and
                devices can cross the joins, so the images line up side by side in the App
                Store. Needs `devices`, and replaces the entry's title, subtitle and accent.

                KEYS:
                  title      Title for this page.
                  subtitle   Subtitle for this page.
                  accent     Part of this page's title to draw in `text.accentColor`.

                EXAMPLE, with the second device crossing into page 3:
                  { "output": "tour",
                    "pages": [{ "title": "One" }, { "title": "Two" }, { "title": "Three" }],
                    "devices": [
                      { "path": "raw/a.png", "x": 0.5, "y": 0.66, "width": 0.72 },
                      { "path": "raw/b.png", "x": 1.6, "y": 0.68, "rotation": 12 },
                      { "path": "raw/c.png", "x": 2.44, "y": 0.72, "width": 0.72 }
                    ] }
                """
        )
    }
}
