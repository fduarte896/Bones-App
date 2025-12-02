import SwiftUI

struct ImageCropperView: View {
    let image: UIImage
    var onCancel: () -> Void
    var onCropped: (Data) -> Void

    // Gesture state
    @State private var scale: CGFloat = 1.0            // extra scale over baseScale
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero          // pan offset in points (crop-space)
    @State private var lastOffset: CGSize = .zero

    // Geometry
    @State private var cropSide: CGFloat = 0           // crop square side in points
    @State private var baseScale: CGFloat = 1.0        // scale that makes the image cover the crop

    // Limits
    private let minExtraScale: CGFloat = 1.0
    private let maxExtraScale: CGFloat = 6.0

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let side = min(geo.size.width, geo.size.height)
                ZStack {
                    Color.black.ignoresSafeArea()

                    // Centered square crop area container
                    VStack { Spacer() }
                        .frame(width: side, height: side)
                        .background(Color.black)

                    // Image layer with gestures, clipped to square
                    cropLayer(in: side)
                        .frame(width: side, height: side)
                        .clipped()
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.9), lineWidth: 1)
                        )
                        .mask(
                            // Show only circular area
                            Circle().frame(width: side, height: side)
                        )

                    // Dim outside of circular crop (ignores hit testing)
                    Color.black.opacity(0.55)
                        .mask(
                            Rectangle()
                                .overlay(
                                    Circle()
                                        .frame(width: side, height: side)
                                        .blendMode(.destinationOut)
                                )
                        )
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                }
                .onAppear {
                    cropSide = side
                    computeBaseScale(for: side)
                    // Reset pan/scale to defaults for new session
                    scale = 1.0
                    lastScale = 1.0
                    offset = .zero
                    lastOffset = .zero
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar", action: onCancel)
                        .tint(.white)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Usar") { confirmCrop() }
                        .tint(.white)
                        .bold()
                }
            }
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarBackground(Color.black, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
            .preferredColorScheme(.dark)
        }
    }

    @ViewBuilder
    private func cropLayer(in side: CGFloat) -> some View {
        let imgSize = image.size
        let totalScale = baseScale * scale
        let drawnWidth = imgSize.width * totalScale
        let drawnHeight = imgSize.height * totalScale

        // Clamp offset so the image always covers the circle (no gaps)
        let maxX = max(0, (drawnWidth - side) / 2)
        let maxY = max(0, (drawnHeight - side) / 2)
        let clampedOffset = CGSize(
            width: clamp(offset.width, min: -maxX, max: maxX),
            height: clamp(offset.height, min: -maxY, max: maxY)
        )

        Image(uiImage: image)
            .resizable()
            .frame(width: drawnWidth, height: drawnHeight)
            .offset(clampedOffset)
            .contentShape(Rectangle())
            .gesture(
                SimultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let tentative = CGSize(width: lastOffset.width + value.translation.width,
                                                    height: lastOffset.height + value.translation.height)
                            let w = image.size.width * baseScale * scale
                            let h = image.size.height * baseScale * scale
                            let limX = max(0, (w - side) / 2)
                            let limY = max(0, (h - side) / 2)
                            offset = CGSize(
                                width: clamp(tentative.width, min: -limX, max: limX),
                                height: clamp(tentative.height, min: -limY, max: limY)
                            )
                        }
                        .onEnded { _ in
                            lastOffset = offset
                        },
                    MagnificationGesture()
                        .onChanged { value in
                            let newScale = lastScale * value
                            let limited = min(max(newScale, minExtraScale), maxExtraScale)
                            scale = limited
                            // After scaling, also clamp current offset to keep coverage
                            let w = image.size.width * baseScale * scale
                            let h = image.size.height * baseScale * scale
                            let limX = max(0, (w - side) / 2)
                            let limY = max(0, (h - side) / 2)
                            offset = CGSize(
                                width: clamp(offset.width, min: -limX, max: limX),
                                height: clamp(offset.height, min: -limY, max: limY)
                            )
                        }
                        .onEnded { _ in
                            lastScale = scale
                        }
                )
            )
    }

    private func computeBaseScale(for side: CGFloat) {
        let imgSize = image.size
        // Scale so that the image fully covers the square crop
        let s = max(side / imgSize.width, side / imgSize.height)
        baseScale = s
    }

    private func confirmCrop() {
        guard cropSide > 0 else { return }
        let sidePoints = cropSide
        let imgSize = image.size
        let totalScale = baseScale * scale

        // Render size (square) and mask to circle with transparency
        let outputSide: CGFloat = 1024
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: outputSide, height: outputSide))
        let data = renderer.pngData { ctx in
            let cg = ctx.cgContext
            cg.setFillColor(UIColor.clear.cgColor)
            cg.fill(CGRect(x: 0, y: 0, width: outputSide, height: outputSide))

            // Clip to circle
            let circlePath = UIBezierPath(ovalIn: CGRect(x: 0, y: 0, width: outputSide, height: outputSide))
            cg.addPath(circlePath.cgPath)
            cg.clip()

            // Map from crop-space points to renderer pixels
            let scaleToPixels = outputSide / sidePoints
            cg.scaleBy(x: scaleToPixels, y: scaleToPixels)

            // Compute top-left where the image should be drawn within the crop square
            let drawnW = imgSize.width * totalScale
            let drawnH = imgSize.height * totalScale
            let centerX = (sidePoints - drawnW) / 2.0
            let centerY = (sidePoints - drawnH) / 2.0
            let originX = centerX + offset.width
            let originY = centerY + offset.height

            // Draw the image with the final transform
            cg.translateBy(x: originX, y: originY)
            cg.scaleBy(x: totalScale, y: totalScale)
            image.draw(in: CGRect(origin: .zero, size: imgSize))
        }
        onCropped(data)
    }

    private func clamp(_ value: CGFloat, min: CGFloat, max: CGFloat) -> CGFloat {
        return Swift.max(min, Swift.min(max, value))
    }
}

#Preview {
    let img = UIImage(systemName: "pawprint.fill")!.withTintColor(.white, renderingMode: .alwaysOriginal)
    return ImageCropperView(image: img, onCancel: {}, onCropped: { _ in })
}
