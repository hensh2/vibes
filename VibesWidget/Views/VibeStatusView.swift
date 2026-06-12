//
//  VibeStatusView.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import SwiftUI
import WidgetKit

struct VibeStatusView: View {
    let vibe: Vibe
    let pickCount: Int

    var body: some View {
        VStack(spacing: 5) {
            IconImage(name: vibe.imageName)
            Text(vibe.title)
                .font(.system(.headline, design: .rounded, weight: .heavy))
                .foregroundStyle(vibe.color)
            StreakStars(streak: VibeStore.streak(for: pickCount))
            Text("You've picked ^[\(pickCount) vibe](inflect: true).")
                .font(.system(.caption2, design: .rounded, weight: .medium))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
        }
    }
}
