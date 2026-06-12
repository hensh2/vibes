//
//  VibeProvider.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import WidgetKit

struct VibeProvider: TimelineProvider {
    func placeholder(in context: Context) -> VibeEntry {
        VibeEntry(date: .now, vibe: .joy, pickCount: 2)
    }

    func getSnapshot(in context: Context, completion: @escaping (VibeEntry) -> Void) {
        completion(VibeEntry(date: .now,
                             vibe: VibeStore.currentVibe,
                             pickCount: VibeStore.pickCount))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<VibeEntry>) -> Void) {
        let vibe = VibeStore.currentVibe
        let count = VibeStore.pickCount

        var entries: [VibeEntry] = []
        // The party window comes from the store, NOT Date.now: every
        // Animate tap reloads this timeline, and a fresh clock here would
        // restart the party on each tap. The provider only renders the
        // window; the store owns the lifecycle.
        if let ends = VibeStore.activePartyEnds {
            // Two frames only: the party (animated exclusively by button
            // taps reloading with a higher animation count) and its expiry.
            entries.append(VibeEntry(date: .now, vibe: vibe, pickCount: count,
                                     celebration: .init(ends: ends),
                                     animationCount: VibeStore.animationCount))
            entries.append(VibeEntry(date: ends, vibe: vibe, pickCount: count))
        } else {
            entries.append(VibeEntry(date: .now, vibe: vibe, pickCount: count))
        }
        completion(Timeline(entries: entries, policy: .never))
    }
}
