//
//  CropGestureLayer.swift
//  Settings
//
//  Created by Isaac Akalanne on 23/12/2026.
//

import SwiftUI
import UIKit

struct CropGestureLayer: UIViewRepresentable {
    var onChanged: (CGFloat, CGSize) -> Void
    var onEnded: (CGFloat, CGSize) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onChanged: onChanged, onEnded: onEnded)
    }

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .clear

        let pinch = UIPinchGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handlePinch(_:))
        )
        pinch.delegate = context.coordinator

        let pan = UIPanGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handlePan(_:))
        )
        pan.minimumNumberOfTouches = 1
        pan.maximumNumberOfTouches = 2
        pan.delegate = context.coordinator

        view.addGestureRecognizer(pinch)
        view.addGestureRecognizer(pan)
        return view
    }

    func updateUIView(_: UIView, context: Context) {
        context.coordinator.onChanged = onChanged
        context.coordinator.onEnded = onEnded
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var onChanged: (CGFloat, CGSize) -> Void
        var onEnded: (CGFloat, CGSize) -> Void

        private var pinchActive = false
        private var panActive = false

        private var currentScale: CGFloat = 1.0
        private var currentOffset: CGSize = .zero

        init(onChanged: @escaping (CGFloat, CGSize) -> Void,
             onEnded: @escaping (CGFloat, CGSize) -> Void)
        {
            self.onChanged = onChanged
            self.onEnded = onEnded
        }

        func gestureRecognizer(
            _: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith _: UIGestureRecognizer
        ) -> Bool { true }

        @objc func handlePinch(_ r: UIPinchGestureRecognizer) {
            switch r.state {
            case .began:
                pinchActive = true
            case .changed:
                currentScale = r.scale
                onChanged(currentScale, currentOffset)
            case .ended, .cancelled, .failed:
                pinchActive = false
                if !panActive { commitAndReset() }
            default: break
            }
        }

        @objc func handlePan(_ r: UIPanGestureRecognizer) {
            let t = r.translation(in: r.view)
            switch r.state {
            case .began:
                panActive = true
            case .changed:
                currentOffset = CGSize(width: t.x, height: t.y)
                onChanged(currentScale, currentOffset)
            case .ended, .cancelled, .failed:
                panActive = false
                if !pinchActive { commitAndReset() }
            default: break
            }
        }

        private func commitAndReset() {
            onEnded(currentScale, currentOffset)
            currentScale = 1.0
            currentOffset = .zero
        }
    }
}
