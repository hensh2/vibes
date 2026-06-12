//
//  VibeWidgetEntryView.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import SwiftUI
import WidgetKit

struct VibeWidgetEntryView: View {
    var entry: VibeEntry

    // systemSmall is a single tap target - widgetURL is it. (Larger
    // families would use per-element Link views instead.) The URL comes
    // from DeepLink, so builder and parser share one grammar.
    private var deepLink: URL? {
        entry.vibe.flatMap(DeepLink.widgetURL(for:))
    }

    var body: some View {
        Group {
            if let vibe = entry.vibe {
                if let celebration = entry.celebration {
                    CelebrationView(vibe: vibe, pickCount: entry.pickCount,
                                    celebration: celebration,
                                    animationCount: entry.animationCount)
                } else {
                    VibeStatusView(vibe: vibe, pickCount: entry.pickCount)
                }
            } else {
                emptyState
            }
        }
        .containerBackground(for: .widget) {
            Color(.tapp).opacity(entry.celebration != nil ? 1 : 0.8)
        }
        .widgetURL(deepLink)
    }

    private var emptyState: some View {
        VStack(spacing: 6) {
            IconImage(name: "tap-icon")
            Text("No vibe yet - pick one!")
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
        }
    }
}
