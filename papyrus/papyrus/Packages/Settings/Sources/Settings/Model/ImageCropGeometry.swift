//
//  ImageCropGeometry.swift
//  Settings
//
//  Created by Isaac Akalanne on 23/12/2026.
//

import CoreGraphics

struct ImageCropPixelTransform: Equatable {
    let outputSize: CGSize
    let drawRect: CGRect
}

struct ImageCropGeometry: Equatable {
    let imageSize: CGSize
    let screenAspectRatio: CGFloat

    func cropSize(in viewSize: CGSize) -> CGSize {
        guard viewSize != .zero else { return viewSize }
        let heightIfFullWidth = viewSize.width / screenAspectRatio
        if heightIfFullWidth <= viewSize.height {
            return CGSize(width: viewSize.width, height: heightIfFullWidth)
        } else {
            return CGSize(width: viewSize.height * screenAspectRatio, height: viewSize.height)
        }
    }

    func fitScale(in viewSize: CGSize) -> CGFloat {
        min(viewSize.width / imageSize.width, viewSize.height / imageSize.height)
    }

    func minimumScale(in viewSize: CGSize) -> CGFloat {
        guard viewSize != .zero else { return 1.0 }
        let crop = cropSize(in: viewSize)
        let fit = fitScale(in: viewSize)
        let scaleForWidth = crop.width / (imageSize.width * fit)
        let scaleForHeight = crop.height / (imageSize.height * fit)
        return max(scaleForWidth, scaleForHeight, 1.0)
    }

    func clampedOffset(_ proposed: CGSize, scale: CGFloat, in viewSize: CGSize) -> CGSize {
        guard viewSize != .zero else { return proposed }
        let crop = cropSize(in: viewSize)
        let fit = fitScale(in: viewSize)
        let displayedWidth = imageSize.width * fit * scale
        let displayedHeight = imageSize.height * fit * scale
        let maxX = max(0, (displayedWidth - crop.width) / 2)
        let maxY = max(0, (displayedHeight - crop.height) / 2)
        return CGSize(
            width: min(maxX, max(-maxX, proposed.width)),
            height: min(maxY, max(-maxY, proposed.height))
        )
    }

    func pixelCropTransform(
        scale: CGFloat,
        offset: CGSize,
        in viewSize: CGSize,
        outputScale: CGFloat
    ) -> ImageCropPixelTransform {
        let crop = cropSize(in: viewSize)
        let fit = fitScale(in: viewSize)
        let displayScale = fit * scale
        let displayedWidth = imageSize.width * displayScale
        let displayedHeight = imageSize.height * displayScale

        let imageOriginX = (viewSize.width - displayedWidth) / 2 + offset.width
        let imageOriginY = (viewSize.height - displayedHeight) / 2 + offset.height
        let cropOriginX = (viewSize.width - crop.width) / 2
        let cropOriginY = (viewSize.height - crop.height) / 2

        let cropInImageX = (cropOriginX - imageOriginX) / displayScale
        let cropInImageY = (cropOriginY - imageOriginY) / displayScale
        let cropInImageWidth = crop.width / displayScale

        let outputSize = CGSize(
            width: crop.width * outputScale,
            height: crop.height * outputScale
        )
        let drawScale = outputSize.width / cropInImageWidth

        let drawRect = CGRect(
            x: -cropInImageX * drawScale,
            y: -cropInImageY * drawScale,
            width: imageSize.width * drawScale,
            height: imageSize.height * drawScale
        )
        return ImageCropPixelTransform(outputSize: outputSize, drawRect: drawRect)
    }
}
