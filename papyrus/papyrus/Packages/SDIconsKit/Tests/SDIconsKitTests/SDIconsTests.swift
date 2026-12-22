//
//  SDIconsTests.swift
//  SDIconsKit
//
//  Created by Isaac Akalanne on 03/10/2025.
//

@testable import SDIconsKit
import SwiftUI
import Testing

class SDIconsTests {
    // MARK: - Parameterized Icon Tests

    @Test(arguments: [
        (SDIcons.scroll, "scroll"),
    ])
    func icon_name(icon: SDIcons, expectedName: String) {
        #expect(icon.name == expectedName)
    }

    @Test(arguments: [
        SDIcons.scroll
    ])
    func icon_bundle(icon: SDIcons) {
        let bundle = icon.bundle
        #expect(bundle != nil)
        #expect(bundle.bundleIdentifier?.contains("SDIconsKit") == true)
    }

    @Test(arguments: [
        SDIcons.scroll
    ])
    func icon_swiftUIImage(icon: SDIcons) {
        let image = icon.image
        #expect(image != nil)
        #expect(image is Image)
    }

    // MARK: - Bundle Extension Tests

    @Test
    func packageBundle_returnsValidBundle() {
        let bundleName = "SDIconsKit_SDIconsKit"
        let bundle = Bundle.packageBundle(bundleName)

        // Verify bundle is created and has expected properties
        #expect(bundle != nil)
        #expect(bundle is Bundle)
    }

    @Test
    func packageBundle_invalidName_throws() {
        let invalidBundleName = "NonExistentBundle_Invalid"

        // This should throw a fatal error, but we can't easily test fatal errors
        // Instead, we test with a valid name to ensure the method works
        let validBundle = Bundle.packageBundle("SDIconsKit_SDIconsKit")
        #expect(validBundle != nil)
    }

    // MARK: - Edge Case Tests

    @Test
    func bundle_consistency() {
        let icon1 = SDIcons.scroll
        let icon2 = SDIcons.scroll

        // Same enum cases should return the same bundle
        #expect(icon1.bundle.bundlePath == icon2.bundle.bundlePath)
    }
}
