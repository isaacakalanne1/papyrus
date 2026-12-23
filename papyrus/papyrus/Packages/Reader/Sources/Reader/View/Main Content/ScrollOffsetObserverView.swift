//
//  ScrollOffsetObserverView.swift
//  Reader
//

import SwiftUI
import UIKit

/// Observes the enclosing UIScrollView's contentOffset via KVO and restores
/// a saved offset when the story changes. Uses UIKit directly because:
/// - SwiftUI's onPreferenceChange stops firing during scroll in iOS 17+
/// - SwiftUI's scrollTo anchor API uses a different coordinate system than
///   UIScrollView.contentOffset, causing safe-area mismatches on restoration
struct ScrollOffsetObserverView: UIViewRepresentable {
    let onOffsetChange: (CGFloat) -> Void
    let restoreOffset: CGFloat
    let storyId: UUID

    func makeCoordinator() -> Coordinator { Coordinator(onOffsetChange: onOffsetChange) }

    func makeUIView(context _: Context) -> UIView {
        let view = UIView()
        view.isHidden = true
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        let coordinator = context.coordinator

        if coordinator.observedScrollView == nil {
            DispatchQueue.main.async {
                var candidate = uiView.superview
                while let current = candidate {
                    if let scrollView = current as? UIScrollView {
                        coordinator.observe(scrollView)
                        break
                    }
                    candidate = current.superview
                }
            }
        }

        // Restore only when a story is first shown, so saving the offset mid-scroll never moves the page.
        if coordinator.restoredStoryId != storyId {
            coordinator.restoredStoryId = storyId
            guard restoreOffset > 0 else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                coordinator.observedScrollView?.setContentOffset(
                    CGPoint(x: 0, y: restoreOffset), animated: false
                )
            }
        }
    }

    final class Coordinator: NSObject {
        weak var observedScrollView: UIScrollView?
        var restoredStoryId: UUID?
        let onOffsetChange: (CGFloat) -> Void

        init(onOffsetChange: @escaping (CGFloat) -> Void) {
            self.onOffsetChange = onOffsetChange
        }

        func observe(_ scrollView: UIScrollView) {
            observedScrollView = scrollView
            scrollView.addObserver(self, forKeyPath: "contentOffset", options: [.new], context: nil)
        }

        override func observeValue(forKeyPath keyPath: String?, of _: Any?, change: [NSKeyValueChangeKey: Any]?, context _: UnsafeMutableRawPointer?) {
            guard keyPath == "contentOffset",
                  let point = change?[.newKey] as? CGPoint else { return }
            onOffsetChange(point.y)
        }

        deinit { observedScrollView?.removeObserver(self, forKeyPath: "contentOffset") }
    }
}
