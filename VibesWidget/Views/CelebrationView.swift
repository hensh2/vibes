//
//  CelebrationView.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import SwiftUI
import WidgetKit
import AppIntents

struct CelebrationView: View {
    let vibe: Vibe
    let pickCount: Int
    let celebration: VibeEntry.Celebration
    let animationCount: Int

    // Advances ONLY on button taps (the AppIntent bumps the counter and
    // WidgetKit reloads). Cumulative, so every diff animates forward.
    private var turn: Double { Double(animationCount) * 360 }

    var body: some View {
        VStack(spacing: 5) {
            spinner
            headline
            countdown
                .multilineTextAlignment(.center)
            animateButton
        }
    }

    // MARK: - Pieces

    private var spinner: some View {
        ZStack {
            // Middle layer: five-color vibe ring, one turn right per tap.
            VibeRing()
                .frame(width: 80, height: 80)
                .rotationEffect(.degrees(turn))

            // Bottom disc: the angular gradient is what makes rotation
            // visible - a flat-filled circle is radially symmetric and
            // would look static while "spinning".
            Circle()
                .fill(AngularGradient(
                    colors: [vibe.color.opacity(0.8), vibe.color.opacity(0.2), vibe.color.opacity(0.8)],
                    center: .center))
                .frame(width: 68, height: 68)
                .rotationEffect(.degrees(-turn))

            // Top: the vibe itself, one turn right per tap.
            IconImage(name: vibe.imageName)
                .rotationEffect(.degrees(turn))
        }
        .animation(.spring(response: 1.1, dampingFraction: 0.7), value: animationCount)
    }

    private var headline: some View {
        Text("^[\(pickCount) vibe](inflect: true)!")
            .font(.system(.caption, design: .rounded, weight: .heavy))
            .foregroundStyle(.white)
    }

    private var countdown: some View {
        Text("Party ends in \(Text(celebration.ends, style: .timer))")
            .font(.system(.caption2, design: .rounded).monospacedDigit())
            .foregroundStyle(.white.opacity(0.75))
    }

    private var animateButton: some View {
        Button(intent: AnimateVibeIntent()) {
            Label("Animate!", systemImage: "arrow.clockwise")
                .font(.system(.caption2, design: .rounded, weight: .bold))
        }
        .buttonStyle(.bordered)
        .tint(.white)
    }
}

// Five equal arc segments, one per vibe, drawn with trim - the seam
// starts at the top so the ring reads like a mini wheel.
private struct VibeRing: View {
    private let vibes = Vibe.allCases

    var body: some View {
        ZStack {
            ForEach(Array(vibes.enumerated()), id: \.offset) { index, vibe in
                Circle()
                    .trim(from: CGFloat(index) / CGFloat(vibes.count),
                          to: CGFloat(index + 1) / CGFloat(vibes.count))
                    .stroke(vibe.color, lineWidth: 5)
            }
        }
        .rotationEffect(.degrees(-90))
    }
}
