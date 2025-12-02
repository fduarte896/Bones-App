import SwiftUI

struct ImageCropperView: View {
    let image: UIImage
    var onCancel: () -> Void
    var onCropped: (Data) -> Void

    // Gesture state
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero

    // Geometry
    @State private var cropSide: CGFloat = 0

    // Limits
    private let minExtraScale: CGFloat = 1.0   // additional over initial fit
    private let maxExtraScale: CGFloat = 5.0

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let side = min(geo.size.width, geo.size.height)
                ZStack {
                    Color.black.ignoresSafeArea()

                    // Centered square crop area
                    VStack { Spacer() }
                        .frame(width: side, height: side)
                        .background(Color.black)

                    // Image layer with gestures
                    cropLayer(in: side)
                        .frame(width: side, height: side)
                        .clipped()
                        .overlay(
                            // Draw a light grid / border to indicate crop
                            RoundedRectangle(cornerRadius: 0)
                                .stroke(Color.white.opacity(0.8), lineWidth: 1)
                        )

                    // Dim outside of crop
                    Color.black.opacity(0.55)
                        .mask(
                            Rectangle()
                                .overlay(
                                    Rectangle()
                                        .frame(width: side, height: side)
                                        .blendMode(.destinationOut)
                                )
                        )
                        .ignoresSafeArea()
                }
                .onAppear { cropSide = side }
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
        // Compute the scale that fits the image within the square initially
        let imgSize = image.size
        let fitScale = max(side / imgSize.width, side / imgSize.height)
        let totalScale = fitScale * scale

        Image(uiImage: image)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .scaleEffect(totalScale, anchor: .center)
            .offset(offset)
            .gesture(
                SimultaneousGesture(
                    DragGesture()
                        .onChanged { value in
                            offset = CGSize(width: lastOffset.width + value.translation.width,
                                            height: lastOffset.height + value.translation.height)
                        }
                        .onEnded { _ in
                            lastOffset = offset
                        },
                    MagnificationGesture()
                        .onChanged { value in
                            let newScale = lastScale * value
                            scale = min(max(newScale, minExtraScale), maxExtraScale)
                        }
                        .onEnded { _ in
                            lastScale = scale
                        }
                )
            )
    }

    private func confirmCrop() {
        guard cropSide > 0 else { return }
        let imgSize = image.size
        let sidePoints = cropSide
        let fitScale = max(sidePoints / imgSize.width, sidePoints / imgSize.height)
        let totalScale = fitScale * scale

        // Desired output size in pixels
        let outputSide: CGFloat = 1024
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: outputSide, height: outputSide))
        let data = renderer.pngData { ctx in
            // Map renderer pixel space to crop square points
            let scaleToPixels = outputSide / sidePoints
            ctx.cgContext.scaleBy(x: scaleToPixels, y: scaleToPixels)

            // Translate to align the image inside the crop square
            // When totalScale == fitScale and offset == .zero, the image is centered within the square
            let drawnWidth = imgSize.width * totalScale
            let drawnHeight = imgSize.height * totalScale
            let centerX = (sidePoints - drawnWidth) / 2.0
            let centerY = (sidePoints - drawnHeight) / 2.0

            ctx.cgContext.translateBy(x: centerX + offset.width, y: centerY + offset.height)
            ctx.cgContext.scaleBy(x: totalScale, y: totalScale)

            image.draw(in: CGRect(origin: .zero, size: imgSize))
        }
        onCropped(data)
    }
}

#Preview {
    let img = UIImage(systemName: "pawprint.fill")!.withTintColor(.white, renderingMode: .alwaysOriginal)
    return ImageCropperView(image: img, onCancel: {}, onCropped: { _ in })
}
