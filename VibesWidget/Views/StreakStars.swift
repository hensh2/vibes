//
//  StreakStars.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import SwiftUI

struct StreakStars: View {
    let streak: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<VibeStore.streakTarget, id: \.self) { i in
                Image(systemName: i < streak ? "star.fill" : "star")
                    .font(.system(size: 8))
                    .foregroundStyle(i < streak ? Color.yellow : .white.opacity(0.5))
                    .scaleEffect(i == streak - 1 ? 1.3 : 1.0)
            }
        }
    }
}
