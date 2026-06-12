//
//  VibeEntry.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import WidgetKit

struct VibeEntry: TimelineEntry {
    let date: Date
    let vibe: Vibe?
    let pickCount: Int
    var celebration: Celebration? = nil
    var animationCount: Int = 0

    struct Celebration {
        let ends: Date
    }
}
