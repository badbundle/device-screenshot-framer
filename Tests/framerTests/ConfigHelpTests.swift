import ArgumentParser
import FramerCore
import Testing
@testable import framer

@Suite struct ConfigHelpTests {
    private static let documented: [(topic: any ParsableCommand.Type, schema: any Sendable)] = [
        (ConfigCommand.self, FramerConfig(screenshots: [])),
        (ConfigCommand.Output.self, OutputConfig()),
        (ConfigCommand.Screenshots.self, ScreenshotEntry()),
        (ConfigCommand.Text.self, TextConfig()),
        (ConfigCommand.Text.self, FontConfig(size: 1)),
        (ConfigCommand.Background.self, BackgroundConfig(colors: [])),
        (ConfigCommand.Background.self, GlowConfig(color: .white)),
        (ConfigCommand.Background.self, BackgroundImageConfig(path: "")),
        (ConfigCommand.Shadow.self, ShadowConfig()),
        (ConfigCommand.Window.self, WindowConfig()),
        (ConfigCommand.Devices.self, DeviceEntry()),
        (ConfigCommand.Callouts.self, CalloutEntry(region: RegionConfig(x: 0, y: 0, width: 1, height: 1))),
        (ConfigCommand.Pages.self, PageEntry()),
    ]

    @Test func everyConfigKeyIsInItsHelpTopic() {
        for (topic, schema) in Self.documented {
            let rows = topic.configuration.discussion.split(separator: "\n").compactMap { line in
                line.hasPrefix("  ") ? line.split(separator: " ").first.map(String.init) : nil
            }
            for key in Mirror(reflecting: schema).children.compactMap(\.label) {
                #expect(rows.contains(key), "'\(key)' is missing from the help of \(topic)")
            }
        }
    }

    @Test func helpFitsEightyColumns() {
        let topics: [any ParsableCommand.Type] = [ConfigCommand.self] + ConfigCommand.topics
        for topic in topics {
            for line in topic.configuration.discussion.split(separator: "\n") {
                #expect(line.count < 80, "\(topic): \(line)")
            }
        }
    }
}
