import ArgumentParser
import Foundation
import FramerCore

struct ListDevicesCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "list-devices",
        abstract: "List supported devices, their screenshot sizes and frame colours.",
        discussion: """
            A screenshot's exact pixel size picks its device. When several share a size the
            newest wins; force another with --device, or `device` in a config.

            A device with no frame of its own borrows the closest one. The screenshot fills
            it, so a sliver can hide under the bezel: 16 px at the top and bottom of an
            11-inch M4 iPad Pro, about 0.7% of a 13-inch iPad, and at most 1 px elsewhere.

            Not detected:
              iPad mini 6 and 7       The nearest frame crops 3%. To accept that, force
                                      "iPad Air (2020)".
              MacBooks with a notch   No frame exists. Show the capture as a window, or
                                      crop it to 16:10.
            """
    )

    @Flag(name: .long, help: "Output as JSON.")
    var json = false

    func run() throws {
        let devices = DeviceCatalog.all
        if json {
            let rows = devices.map { d in
                DeviceRow(
                    name: d.name,
                    aliases: d.aliases,
                    width: d.screenSize.width,
                    height: d.screenSize.height,
                    frame: d.framePrefix,
                    borrowedFrame: d.usesBorrowedFrame,
                    colors: d.colors,
                    defaultColor: d.defaultColor
                )
            }
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            print(String(decoding: try encoder.encode(rows), as: UTF8.self))
            return
        }

        let nameWidth = devices.map(\.name.count).max() ?? 20
        for d in devices {
            let name = d.name.padding(toLength: nameWidth, withPad: " ", startingAt: 0)
            var line = "\(name)  \(d.screenSize)".padding(toLength: nameWidth + 13, withPad: " ", startingAt: 0)
            line += "  " + d.colors.map { $0 == d.defaultColor ? "\($0)*" : $0 }.joined(separator: ", ")
            if d.usesBorrowedFrame {
                line += "  (uses \(d.framePrefix.replacingOccurrences(of: "Apple ", with: "")) frame)"
            }
            if !d.aliases.isEmpty {
                line += "  aka \(d.aliases.joined(separator: ", "))"
            }
            print(line)
        }
        print("""

            * default colour. Sizes are as each frame is drawn: portrait for iPhone and iPad, whose landscape screenshots
            are detected automatically, and landscape for Mac. Any screenshot can be shown as a Mac window instead
            (--frame window).
            """)
    }

    private struct DeviceRow: Encodable {
        var name: String
        var aliases: [String]
        var width: Int
        var height: Int
        var frame: String
        var borrowedFrame: Bool
        var colors: [String]
        var defaultColor: String
    }
}
