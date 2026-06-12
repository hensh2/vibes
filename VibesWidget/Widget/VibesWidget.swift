//
//  VibesWidget.swift
//  VibesWidget
//
//  Created by Hen Shabat on 11/06/2026.
//

import WidgetKit
import SwiftUI

struct VibesWidget: Widget {
    private let kind: String = "VibesWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: VibeProvider()) { entry in
            VibeWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Your Vibe")
        .description("Shows your last picked vibe.")
        .supportedFamilies([.systemSmall])
    }
}

#Preview(as: .systemSmall) {
    VibesWidget()
} timeline: {
    VibeEntry(date: .now, vibe: nil, pickCount: 0)
    VibeEntry(date: .now, vibe: .focus, pickCount: 4)
    VibeEntry(date: .now, vibe: .joy, pickCount: 7,
              celebration: .init(ends: .now.addingTimeInterval(VibeStore.partyDuration)))
}
