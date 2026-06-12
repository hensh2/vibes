//
//  VibeFloodOverlay.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import SwiftUI

// Full-screen takeover for widget arrivals: a circle of the vibe's color
// grows out of the hero-card area to flood the screen, then drains back.
// Pure decoration - it never intercepts touches.
struct VibeFloodOverlay: View {
    let vibe: Vibe
    let expanded: Bool
    var target: CGPoint?   // hero card center, in global coordinates

    var body: some View {
        GeometryReader { proxy in
            // Aim at the measured hero position; fall back to the
            // upper-middle if nothing has been measured yet.
            let anchor = target.map { proxy.local(fromGlobal: $0) }
                ?? CGPoint(x: proxy.size.width / 2, y: proxy.size.height * 0.24)

            Circle()
                .fill(vibe.color)
                .frame(width: 80, height: 80)
                .scaleEffect(expanded ? max(proxy.size.width, proxy.size.height) / 26 : 0.01)
                .position(anchor)

            // The vibe rides its own flood: full size while the screen is
            // covered, shrinking into the hero card as the color drains.
            IconImage(name: vibe.imageName, size: 150)
                .scaleEffect(expanded ? 1 : 0.01)
                .position(anchor)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

#Preview {
    ZStack {
        Color(.tapp).ignoresSafeArea()
        VibeFloodOverlay(vibe: .joy, expanded: true)
    }
}
