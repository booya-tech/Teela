//
//  CrashReporting.swift
//  Teela
//
//  Created by Panachai Sulsaksakul on 9/1/26.
//

import Sentry

/// One Sentry project, `AppEnvironment.name` as the `environment` tag rather than a second
/// project — see meridian-spec.md's sibling decision for PostHog, which does split by project
/// because mixed traffic corrupts funnel data. Crash issues don't have that problem; filtering
/// by environment after the fact recovers the same view a second project would give.
enum CrashReporting {
    private static let dsn = "https://7588e505cb733614a45dd1006fb33950@o4511500516196352.ingest.us.sentry.io/4512011537678336"

    static func start() {
        SentrySDK.start { options in
            options.dsn = dsn
            options.environment = AppEnvironment.current.name

            // Revisit alongside the privacy manifest (step 4) — off until that decision
            // is made deliberately rather than inherited from the wizard's default.
            options.sendDefaultPii = false

            options.tracesSampleRate = 1.0
            options.configureProfiling = {
                $0.sessionSampleRate = 1.0
                $0.lifecycle = .trace
            }
            options.enableLogs = true
        }
    }
}
