//
//  ImageCropGeometryTests.swift
//  Settings
//
//  Created by Isaac Akalanne on 23/12/2026.
//

import CoreGraphics
@testable import Settings
import Testing

class ImageCropGeometryTests {
    private func assertEqual(_ lhs: CGFloat, _ rhs: CGFloat, tolerance: CGFloat = 0.0001) {
        #expect(abs(lhs - rhs) < tolerance)
    }

    private func assertEqual(_ lhs: CGSize, _ rhs: CGSize, tolerance: CGFloat = 0.0001) {
        assertEqual(lhs.width, rhs.width, tolerance: tolerance)
        assertEqual(lhs.height, rhs.height, tolerance: tolerance)
    }

    private func assertEqual(_ lhs: CGRect, _ rhs: CGRect, tolerance: CGFloat = 0.0001) {
        assertEqual(lhs.origin.x, rhs.origin.x, tolerance: tolerance)
        assertEqual(lhs.origin.y, rhs.origin.y, tolerance: tolerance)
        assertEqual(lhs.width, rhs.width, tolerance: tolerance)
        assertEqual(lhs.height, rhs.height, tolerance: tolerance)
    }

    @Test
    func cropSize_wideView_isLimitedByHeight() {
        let geometry = ImageCropGeometry(imageSize: CGSize(width: 100, height: 100), screenAspectRatio: 0.5)
        let crop = geometry.cropSize(in: CGSize(width: 1000, height: 200))
        assertEqual(crop, CGSize(width: 100, height: 200))
    }

    @Test
    func cropSize_tallView_isLimitedByWidth() {
        let geometry = ImageCropGeometry(imageSize: CGSize(width: 100, height: 100), screenAspectRatio: 0.5)
        let crop = geometry.cropSize(in: CGSize(width: 200, height: 1000))
        assertEqual(crop, CGSize(width: 200, height: 400))
    }

    @Test
    func minimumScale_isLargerThanOne_whenImageDoesNotCoverCrop() {
        let geometry = ImageCropGeometry(imageSize: CGSize(width: 100, height: 100), screenAspectRatio: 0.5)
        let scale = geometry.minimumScale(in: CGSize(width: 300, height: 400))
        assertEqual(scale, 4.0 / 3.0)
    }

    @Test
    func minimumScale_isOne_whenCropExactlyMatchesFittedImage() {
        let geometry = ImageCropGeometry(imageSize: CGSize(width: 100, height: 200), screenAspectRatio: 0.5)
        let scale = geometry.minimumScale(in: CGSize(width: 200, height: 400))
        assertEqual(scale, 1.0)
    }

    @Test
    func clampedOffset_clampsBeyondMaxBounds() {
        let geometry = ImageCropGeometry(imageSize: CGSize(width: 100, height: 100), screenAspectRatio: 0.5)
        let viewSize = CGSize(width: 300, height: 400)
        let scale = geometry.minimumScale(in: viewSize)
        let clamped = geometry.clampedOffset(CGSize(width: 150, height: 50), scale: scale, in: viewSize)
        assertEqual(clamped, CGSize(width: 100, height: 0))
    }

    @Test
    func clampedOffset_leavesInBoundsOffsetUnchanged() {
        let geometry = ImageCropGeometry(imageSize: CGSize(width: 100, height: 100), screenAspectRatio: 0.5)
        let viewSize = CGSize(width: 300, height: 400)
        let scale = geometry.minimumScale(in: viewSize)
        let clamped = geometry.clampedOffset(CGSize(width: 50, height: 0), scale: scale, in: viewSize)
        assertEqual(clamped, CGSize(width: 50, height: 0))
    }

    @Test
    func pixelCropTransform_matchesHandComputedValues() {
        let geometry = ImageCropGeometry(imageSize: CGSize(width: 200, height: 100), screenAspectRatio: 1.0)
        let transform = geometry.pixelCropTransform(
            scale: 1.5,
            offset: CGSize(width: 10, height: -5),
            in: CGSize(width: 200, height: 200),
            outputScale: 3.0
        )
        assertEqual(transform.outputSize, CGSize(width: 600, height: 600))
        assertEqual(transform.drawRect, CGRect(x: -120, y: 60, width: 900, height: 450))
    }
}
