//
//  AppEnvironment.swift
//  Teela
//
//  Created by Panachai Sulsaksakul on 9/1/26.
//

/// Resolved at compile time from `TEELA_DEV`, set per configuration in apple/Config. The same
/// name tags every third-party SDK's environment field, so Sentry and PostHog filter the same
/// way for the same reason.
enum AppEnvironment {
    case development
    case production

    static let current: AppEnvironment = {
        #if TEELA_DEV
        .development
        #else
        .production
        #endif
    }()

    var name: String {
        switch self {
        case .development: "development"
        case .production: "production"
        }
    }
}
