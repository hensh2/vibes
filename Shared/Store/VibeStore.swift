//
//  VibeStore.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import Foundation
import WidgetKit

enum VibeStore {

    static let appGroupID = "group.com.hensh.vibes"

    // Every 7th pick completes the streak row and starts a party.
    static let streakTarget = 7

    private static let vibeKey = "selectedVibe"
    private static let countKey = "pickCount"

    // Force-unwrap is deliberate: suiteName only returns nil when the App Group
    // entitlement is missing - a build misconfiguration, not a runtime condition.
    // Crashing immediately beats silently writing to a store the widget can't read.
    // (`var`, not `let`: this is the test seam - tests swap in a scratch suite.)
    static var defaults = UserDefaults(suiteName: appGroupID)!

    // Injectable clock and widget-reload hook, so the stateful paths (party
    // lifecycle, reload-per-pick) are testable with a frozen time and a
    // counting spy. Production keeps the real implementations.
    static var now: () -> Date = { .now }
    static var reloadWidgets: () -> Void = { WidgetCenter.shared.reloadAllTimelines() }

    static var currentVibe: Vibe? {
        defaults.string(forKey: vibeKey).flatMap(Vibe.init(rawValue:))
    }

    static var pickCount: Int {
        defaults.integer(forKey: countKey)
    }

    static func pick(_ vibe: Vibe) {
        defaults.set(vibe.rawValue, forKey: vibeKey)
        let newCount = pickCount + 1
        defaults.set(newCount, forKey: countKey)
        if newCount.isMultiple(of: streakTarget) {
            defaults.set(now(), forKey: partyStartKey)
        } else {
            // Any later pick ends the party early; only widget-side spins
            // (which never call pick) leave the party window untouched.
            defaults.removeObject(forKey: partyStartKey)
        }
        reloadWidgets()
    }

    // Position inside the current streak cycle (1...streakTarget); a full
    // row = party pick. Lives here so the app's streak meter and the
    // widget's can never disagree.
    static func streak(for count: Int) -> Int {
        count == 0 ? 0 : (count - 1) % streakTarget + 1
    }

    // MARK: - Celebration

    static let partyDuration: TimeInterval = 3600

    private static let partyStartKey = "partyStarts"
    private static let animationKey = "celebrationAnimation"

    // Persisted so intent-driven reloads can't restart the party clock.
    static var partyStarts: Date? {
        defaults.object(forKey: partyStartKey) as? Date
    }

    // The full party window: the store owns the lifecycle (start AND
    // duration), consumers only render it. Nil once the hour has passed.
    static var activePartyEnds: Date? {
        guard let ends = partyStarts?.addingTimeInterval(partyDuration),
              now() < ends else { return nil }
        return ends
    }

    static var animationCount: Int {
        defaults.integer(forKey: animationKey)
    }

    // Called from the widget's AppIntent; WidgetKit reloads the widget
    // automatically after the intent finishes - no manual reload needed.
    static func bumpAnimationCount() {
        defaults.set(animationCount + 1, forKey: animationKey)
    }
}
