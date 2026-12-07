import Testing
@testable import FramerCore

@Suite struct DeviceCatalogTests {
    @Test(arguments: [
        (PixelSize(1320, 2868), "iPhone 17 Pro Max"),
        (PixelSize(1206, 2622), "iPhone 17 Pro"),
        (PixelSize(1290, 2796), "iPhone 16 Plus"),
        (PixelSize(1179, 2556), "iPhone 16"),
        (PixelSize(1170, 2532), "iPhone 14"),
        (PixelSize(1284, 2778), "iPhone 14 Plus"),
        (PixelSize(1080, 2340), "iPhone 13 Mini"),
        (PixelSize(1242, 2688), "iPhone 11 Pro Max"),
        (PixelSize(1125, 2436), "iPhone 11 Pro"),
        (PixelSize(828, 1792), "iPhone 11"),
        (PixelSize(750, 1334), "iPhone SE"),
        (PixelSize(1260, 2736), "iPhone Air"),
        (PixelSize(1398, 2034), "iPhone Duo Outer"),
        (PixelSize(2007, 2853), "iPhone Duo Inner"),
        (PixelSize(2048, 2732), "iPad Pro (12.9-inch) (4th generation)"),
        (PixelSize(2064, 2752), "iPad Pro 13-inch (M4)"),
        (PixelSize(1668, 2388), "iPad Pro (11-inch)"),
        (PixelSize(1668, 2420), "iPad Pro 11-inch (M4)"),
        (PixelSize(1640, 2360), "iPad Air (2020)"),
        (PixelSize(1536, 2048), "iPad Mini (2019)"),
    ])
    func detectsPortrait(_ size: PixelSize, _ expected: String) {
        let result = DeviceCatalog.detect(size)
        #expect(result?.device.name == expected)
        #expect(result?.orientation == .portrait)
    }

    @Test func detectsLandscape() {
        let result = DeviceCatalog.detect(PixelSize(2622, 1206))
        #expect(result?.device.name == "iPhone 17 Pro")
        #expect(result?.orientation == .landscape)
    }

    @Test(arguments: [
        (PixelSize(3072, 1920), "MacBook Pro 16"),
        (PixelSize(2880, 1800), "MacBook Pro 15"),
        (PixelSize(2560, 1600), "MacBook Air"),
        (PixelSize(1440, 900), "MacBook Air (13-inch, 2017)"),
        (PixelSize(1280, 800), "MacBook Pro (13-inch, 2012)"),
    ])
    func detectsMacs(_ size: PixelSize, _ expected: String) {
        let result = DeviceCatalog.detect(size)
        #expect(result?.device.name == expected)
        #expect(result?.orientation == .landscape)
        #expect(result?.device.canRotate == false)
    }

    @Test func everyMacAppStoreSizeIsDetected() {
        for size in DeviceCatalog.macAppStoreSizes {
            #expect(DeviceCatalog.detect(size)?.device.isMac == true, "\(size)")
            #expect(size.width * 10 == size.height * 16, "\(size) is 16:10")
        }
    }

    @Test func macsDontTurn() {
        #expect(DeviceCatalog.detect(PixelSize(1600, 2560)) == nil)
        #expect(DeviceCatalog.detect(PixelSize(1800, 2880)) == nil)
    }

    @Test func unknownSizeIsNil() {
        #expect(DeviceCatalog.detect(PixelSize(1000, 1000)) == nil)
        #expect(DeviceCatalog.detect(PixelSize(1488, 2266)) == nil) // iPad mini 6/7: deliberately unsupported
    }

    @Test func namedLookupIsCaseInsensitiveAndSupportsAliases() {
        #expect(DeviceCatalog.named("iphone 16 pro")?.name == "iPhone 16 Pro")
        #expect(DeviceCatalog.named("iPhone 15 Pro")?.name == "iPhone 16")
        #expect(DeviceCatalog.named("iPad Pro 13")?.name == "iPad Pro 13-inch (M4)")
        #expect(DeviceCatalog.named("macbook pro (16-inch)")?.name == "MacBook Pro 16")
        #expect(DeviceCatalog.named("iPhone Duo")?.name == "iPhone Duo Outer")
        #expect(DeviceCatalog.named("Nokia") == nil)
    }

    @Test func duoOuterScreenHasUnequalCorners() {
        let outer = DeviceCatalog.named("iPhone Duo Outer")!
        #expect(outer.cornerRadii == CornerRadii(topLeft: 24, topRight: 177, bottomRight: 177, bottomLeft: 24))
        #expect(outer.cornerRadius == 177)
        #expect(DeviceCatalog.named("iPhone 17 Pro")!.cornerRadii == CornerRadii(186))
    }

    @Test func turnedRadiiFollowTheFrame() {
        let radii = CornerRadii(topLeft: 1, topRight: 2, bottomRight: 3, bottomLeft: 4)
        #expect(radii.turned(to: .left) == CornerRadii(topLeft: 2, topRight: 3, bottomRight: 4, bottomLeft: 1))
        #expect(radii.turned(to: .right) == CornerRadii(topLeft: 4, topRight: 1, bottomRight: 2, bottomLeft: 3))
    }

    @Test func tableIsConsistent() {
        var seen: Set<String> = []
        for device in DeviceCatalog.all {
            #expect(device.colors.contains(device.defaultColor), "\(device.name) default colour not in colours")
            #expect(!seen.contains(device.name), "duplicate device \(device.name)")
            seen.insert(device.name)
            #expect(device.screenSize.isLandscape == (device.frameOrientation == .landscape), "\(device.name) screen size must match its frame's orientation")
            #expect(device.isMac == (device.frameOrientation == .landscape), "\(device.name): only Macs are drawn landscape")
            if let frameScreen = device.frameScreenSize {
                // Borrowed frames must be close in aspect so aspect-fill crops little.
                let ratio = device.screenSize.aspect / frameScreen.aspect
                #expect(abs(ratio - 1) < 0.02, "\(device.name) borrowed frame aspect differs by \(ratio)")
            }
        }

        // Priorities must be unique within a size group so detection is deterministic.
        let groups = Dictionary(grouping: DeviceCatalog.all, by: \.screenSize)
        for (size, devices) in groups {
            let priorities = devices.map(\.priority)
            #expect(Set(priorities).count == priorities.count, "duplicate priority in \(size) group")
        }
    }

    @Test func frameFilename() {
        let air = DeviceCatalog.named("iPad Air (2020)")!
        #expect(air.frameFilename(color: "Sky Blue") == "Apple iPad Air (2019) 2020 Sky Blue Portrait.png")
        let pro = DeviceCatalog.named("iPhone 17 Pro")!
        #expect(pro.frameFilename(color: "Deep Blue") == "Apple iPhone 17 Pro Deep Blue.png")
        let duo = DeviceCatalog.named("iPhone Duo Outer")!
        #expect(duo.frameFilename(color: "Star White") == "Apple iPhone Duo Outer Star White.png")
        let mac = DeviceCatalog.named("MacBook Air")!
        #expect(mac.frameFilename(color: "Space Gray") == "Apple MacBook Air Space Gray.png")
    }
}
