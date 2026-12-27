import ArgumentParser
import Foundation
import FramerCore

struct FrameCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "frame",
        abstract: "Put screenshots into device frames, or show them as Mac windows.",
        discussion: """
            The device is detected from the screenshot's pixel size. Each output file is
            named after its input.

            Give both --width and --height for an exact canvas, one to follow the framed
            image's aspect ratio, or neither for the screenshot's native size, which is
            also the limit. Mac screenshots use 2880x1800, the Mac App Store's largest
            size, instead of their native size.
            """
    )

    @Argument(help: "Screenshot files (PNG or JPEG).", completion: .file(extensions: ["png", "jpg", "jpeg"]))
    var inputs: [String]

    @Option(name: [.short, .customLong("output-dir")], help: "Directory for framed images.", completion: .directory)
    var outputDir: String = "framed"

    @Option(name: .long, help: "Canvas width in pixels.")
    var width: Int?

    @Option(name: .long, help: "Canvas height in pixels.")
    var height: Int?

    @Option(name: .long, help: "device: an Apple device frame. window: a frameless Mac window, for any size of screenshot.")
    var frame: FrameStyle = .device

    @Option(name: .long, help: "Force a device by name or alias, e.g. \"iPhone 17 Pro\". See list-devices.")
    var device: String?

    @Option(name: .long, help: "Frame colour, e.g. \"Deep Blue\". See list-devices. An unknown one falls back to the device's default.")
    var color: String?

    @Option(name: .long, help: "Output format. JPEG is flattened onto white if there is no background.")
    var format: OutputFormat = .png

    @Option(name: .long, help: "One hex colour, or several comma-separated for a gradient, e.g. \"#1E3A8A,#9333EA\". (default: transparent)")
    var background: String?

    @Option(name: .long, help: "Gradient direction in degrees, as in CSS: 0 is bottom to top, 90 left to right, 180 top to bottom.")
    var angle: Double = 180

    @Option(name: .long, help: "The side the notch / Dynamic Island is on in landscape iPhone and iPad screenshots.")
    var landscapeSide: LandscapeSide = .left

    @OptionGroup var global: GlobalOptions

    func validate() throws {
        guard !inputs.isEmpty else { throw ValidationError("provide at least one screenshot") }
    }

    mutating func run() async throws {
        let outputDirectory = URL(fileURLWithPath: (outputDir as NSString).expandingTildeInPath, isDirectory: true)
        let gradient = try background.map { try parseBackground($0, angle: angle) }

        let jobs = inputs.map { path -> RenderJob in
            let input = URL(fileURLWithPath: (path as NSString).expandingTildeInPath)
            return RenderJob(
                input: input,
                outputBase: outputDirectory.appendingPathComponent(input.deletingPathExtension().lastPathComponent),
                format: format,
                mode: .simple,
                frameStyle: frame,
                deviceName: device,
                frameColor: color,
                landscapeSide: landscapeSide,
                requestedWidth: width,
                requestedHeight: height,
                background: gradient
            )
        }
        try await runJobs(jobs, options: global)
    }
}

func parseBackground(_ spec: String, angle: Double) throws -> GradientSpec {
    let colors = try spec.split(separator: ",").map { try RGBAColor(hex: String($0)) }
    let gradient = GradientSpec(colors: colors, angleDegrees: angle)
    try gradient.validate()
    return gradient
}
