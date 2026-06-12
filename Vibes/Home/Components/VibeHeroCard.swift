//
//  VibeHeroCard.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import SwiftUI

struct VibeHeroCard: View {
    let vibe: Vibe
    @State private var borderDrawn = false

    var body: some View {
        HStack {
            IconImage(name: vibe.imageName)
            VStack(alignment: .leading) {
                Text("Your vibe today:")
                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                    .foregroundStyle(.white)
                Text("\(vibe.title)!")
                    .font(.system(.largeTitle, design: .rounded, weight: .heavy))
                    .foregroundStyle(vibe.color)
            }
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 20).fill(vibe.color.opacity(0.1)))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .trim(from: 0, to: borderDrawn ? 1 : 0)
                .stroke(
                    AngularGradient(
                        colors: [vibe.color, vibe.color.opacity(0.5), vibe.color],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 2, lineCap: .round)
                )
                .animation(.easeOut(duration: 0.5), value: borderDrawn)
        )
        .onAppear {
            borderDrawn = true
        }
    }
}

#Preview {
    ZStack {
        Color(.tapp).ignoresSafeArea()
        VibeHeroCard(vibe: .joy)
            .padding()
    }
}
