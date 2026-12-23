//
//  Bundle+Package.swift
//  SDIconsKit
//
//  Created by Isaac Akalanne on 04/10/2025.
//

import SwiftUI

private class CurrentBundleFinder {}

extension Bundle {
    static func packageBundle(_ name: String) -> Bundle {
        let candidates = [
            Bundle.main.resourceURL,

            Bundle(for: CurrentBundleFinder.self).resourceURL,

            Bundle.main.bundleURL,

            Bundle(for: CurrentBundleFinder.self)
                .resourceURL?
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .deletingLastPathComponent(),

            Bundle(for: CurrentBundleFinder.self)
                .resourceURL?
                .deletingLastPathComponent()
                .deletingLastPathComponent(),
        ]

        for candidate in candidates {
            let bundlePath = candidate?.appendingPathComponent(name + ".bundle")
            if let bundle = bundlePath.flatMap(Bundle.init(url:)) {
                return bundle
            }
        }

        fatalError("unable to find bundle named \(name)")
    }
}
