import CoreGraphics

/// Puts a screenshot into a device frame at the frame's native pixel size.
public enum FrameCompositor {
    public struct Input {
        public var screenshot: CGImage
        public var frame: CGImage
        public var geometry: OrientedGeometry
        /// Screen corner radius in cutout pixels (before any fill scaling).
        public var cornerRadius: Double
        /// Per-corner radii in the same units, for screens whose corners differ. Overrides `cornerRadius`.
        public var cornerRadii: CornerRadii?

        public init(screenshot: CGImage, frame: CGImage, geometry: OrientedGeometry, cornerRadius: Double, cornerRadii: CornerRadii? = nil) {
            self.screenshot = screenshot
            self.frame = frame
            self.geometry = geometry
            self.cornerRadius = cornerRadius
            self.cornerRadii = cornerRadii
        }
    }

    /// Returns the framed image. Transparent outside the device body.
    public static func composite(_ input: Input) -> CGImage {
        let geometry = input.geometry
        let canvasHeight = Double(geometry.canvasSize.height)
        let ctx = CGContext.makeCanvas(size: geometry.canvasSize)

        // Screenshot: aspect-fill into the cutout, clipped to the rounded screen shape.
        let fill = FrameGeometry.aspectFill(content: input.screenshot.pixelSize, into: geometry.cutout)
        let cutout = geometry.cutout.flipped(in: canvasHeight)
        let radii = input.cornerRadii ?? CornerRadii(input.cornerRadius)
        ctx.saveGState()
        let clip: CGPath
        if radii.isUniform {
            let radius = radii.topLeft * fill.scale
            clip = CGPath(
                roundedRect: cutout,
                cornerWidth: min(radius, cutout.width / 2),
                cornerHeight: min(radius, cutout.height / 2),
                transform: nil
            )
        } else {
            clip = CGPath.roundedRect(cutout, radii: radii.scaled(by: fill.scale))
        }
        ctx.addPath(clip)
        ctx.clip()
        ctx.draw(input.screenshot, in: fill.rect.flipped(in: canvasHeight))
        ctx.restoreGState()

        // Frame on top so the notch / Dynamic Island covers the screenshot.
        ctx.saveGState()
        ctx.concatenate(geometry.frameTransform)
        ctx.draw(input.frame, in: geometry.frameDrawRect)
        ctx.restoreGState()

        return ctx.makeImage()!
    }
}

extension CGPath {
    /// A rectangle with a circular arc of its own radius at each corner, each clamped to half the shorter side.
    static func roundedRect(_ rect: CGRect, radii: CornerRadii) -> CGPath {
        let limit = min(rect.width, rect.height) / 2
        let tl = min(radii.topLeft, limit), tr = min(radii.topRight, limit)
        let br = min(radii.bottomRight, limit), bl = min(radii.bottomLeft, limit)
        // The rect is in CoreGraphics' y-up space, so "top" is maxY.
        let path = CGMutablePath()
        path.move(to: CGPoint(x: rect.minX + bl, y: rect.minY))
        path.addArc(tangent1End: CGPoint(x: rect.maxX, y: rect.minY), tangent2End: CGPoint(x: rect.maxX, y: rect.minY + br), radius: br)
        path.addArc(tangent1End: CGPoint(x: rect.maxX, y: rect.maxY), tangent2End: CGPoint(x: rect.maxX - tr, y: rect.maxY), radius: tr)
        path.addArc(tangent1End: CGPoint(x: rect.minX, y: rect.maxY), tangent2End: CGPoint(x: rect.minX, y: rect.maxY - tl), radius: tl)
        path.addArc(tangent1End: CGPoint(x: rect.minX, y: rect.minY), tangent2End: CGPoint(x: rect.minX + bl, y: rect.minY), radius: bl)
        path.closeSubpath()
        return path
    }
}
