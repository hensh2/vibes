//
//  StreakMeter.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import SwiftUI

struct StreakMeter: View {
    let pickCount: Int

    // Derived here (like the widget's VibeStatusView does) so callers
    // can't pass an inconsistent streak/count pair.
    private var streak: Int {
        VibeStore.streak(for: pickCount)
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                ForEach(0..<VibeStore.streakTarget, id: \.self) { i in
                    Image(systemName: i < streak ? "star.fill" : "star")
                        .foregroundStyle(i < streak ? Color.yellow : .white.opacity(0.5))
                        .scaleEffect(i == streak - 1 ? 1.3 : 1.0)
                }
            }
            Text("You've picked ^[\(pickCount) vibe](inflect: true).")
                .font(.system(.subheadline, design: .rounded, weight: .medium))
                .foregroundStyle(.white)
        }
        .padding(.vertical)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 20).fill(.white.opacity(0.1)))
    }
}

#Preview {
    ZStack {
        Color(.tapp).ignoresSafeArea()
        StreakMeter(pickCount: 11)
            .padding()
    }
}
