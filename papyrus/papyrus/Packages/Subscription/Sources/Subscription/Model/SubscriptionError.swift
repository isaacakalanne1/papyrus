//
//  SubscriptionError.swift
//  Subscription
//

import Foundation

public enum SubscriptionError: LocalizedError {
    case productNotFound
    case verificationFailed

    public var errorDescription: String? {
        switch self {
        case .productNotFound: "The subscription isn't available right now. Please try again later."
        case .verificationFailed: "The App Store couldn't verify your purchase. Please try again."
        }
    }
}
