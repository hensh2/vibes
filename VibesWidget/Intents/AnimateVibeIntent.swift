//
//  AnimateVibeIntent.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import AppIntents
import WidgetKit

// Runs in the widget extension's process when the Animate button is tapped -
// the app never launches. WidgetKit reloads the widget automatically after
// perform() returns, and the new animation count animates the rotation.
struct AnimateVibeIntent: AppIntent {
    static let title: LocalizedStringResource = "Animate the vibe"

    func perform() async throws -> some IntentResult {
        VibeStore.bumpAnimationCount()
        return .result()
    }
}
