//
//  ImageCropView.swift
//  Settings
//
//  Created by Isaac Akalanne on 23/12/2026.
//

import SwiftUI
import UIKit

struct ImageCropView: View {
    let image: UIImage
    @Binding var isPresented: Bool
    let onConfirm: (Data) -> Void

    @State private var scale: CGFloat = 1.0
    @State private var offset: CGSize = .zero

    @State private var gestureScale: CGFloat = 1.0
    @State private var gestureOffset: CGSize = .zero

    @State private var viewSize: CGSize = .zero

    private var geometry: ImageCropGeometry {
        let screenBounds = UIScreen.main.bounds
        return ImageCropGeometry(
            imageSize: image.size,
            screenAspectRatio: screenBounds.width / screenBounds.height
        )
    }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                let size = proxy.size
                let crop = geometry.cropSize(in: size)
                let dimX = (size.width - crop.width) / 2
                let dimY = (size.height - crop.height) / 2

                let displayScale = scale * gestureScale
                let displayOffset = geometry.clampedOffset(
                    CGSize(
                        width: offset.width + gestureOffset.width,
                        height: offset.height + gestureOffset.height
                    ),
                    scale: displayScale,
                    in: size
                )

                ZStack {
                    Color.black.ignoresSafeArea()

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .scaleEffect(displayScale)
                        .offset(x: displayOffset.width, y: displayOffset.height)
                        .allowsHitTesting(false)

                    if dimX > 0 {
                        HStack(spacing: 0) {
                            Color.black.opacity(0.55).frame(width: dimX)
                            Color.clear.frame(width: crop.width)
                            Color.black.opacity(0.55).frame(width: dimX)
                        }
                        .allowsHitTesting(false)
                    }
                    if dimY > 0 {
                        VStack(spacing: 0) {
                            Color.black.opacity(0.55).frame(height: dimY)
                            Color.clear.frame(height: crop.height)
                            Color.black.opacity(0.55).frame(height: dimY)
                        }
                        .allowsHitTesting(false)
                    }

                    Rectangle()
                        .stroke(Color.white.opacity(0.8), lineWidth: 1.5)
                        .frame(width: crop.width, height: crop.height)
                        .allowsHitTesting(false)

                    CropGestureLayer(
                        onChanged: { scaleDelta, offsetDelta in
                            gestureScale = scaleDelta
                            gestureOffset = offsetDelta
                        },
                        onEnded: { finalScale, finalOffset in
                            let newScale = max(geometry.minimumScale(in: size), scale * finalScale)
                            let newOffset = geometry.clampedOffset(
                                CGSize(
                                    width: offset.width + finalOffset.width,
                                    height: offset.height + finalOffset.height
                                ),
                                scale: newScale,
                                in: size
                            )
                            scale = newScale
                            offset = newOffset
                            gestureScale = 1.0
                            gestureOffset = .zero
                        }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .onAppear {
                    viewSize = size
                    scale = geometry.minimumScale(in: size)
                    offset = .zero
                }
                .onChange(of: proxy.size) { _, newSize in
                    viewSize = newSize
                    scale = max(geometry.minimumScale(in: newSize), scale)
                    offset = geometry.clampedOffset(offset, scale: scale, in: newSize)
                }
            }
            .navigationTitle("Crop Image")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                        .foregroundColor(.white)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        if let data = cropToDeviceAspectRatio() { onConfirm(data) }
                        isPresented = false
                    }
                    .foregroundColor(.white)
                }
            }
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }

    private func cropToDeviceAspectRatio() -> Data? {
        guard viewSize != .zero else { return image.jpegData(compressionQuality: 0.8) }

        let transform = geometry.pixelCropTransform(
            scale: scale,
            offset: offset,
            in: viewSize,
            outputScale: UIScreen.main.scale
        )

        let renderer = UIGraphicsImageRenderer(size: transform.outputSize)
        let cropped = renderer.image { _ in
            image.draw(in: transform.drawRect)
        }
        return cropped.jpegData(compressionQuality: 0.8)
    }
}
