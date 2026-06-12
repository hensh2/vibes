//
//  VibeButton.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import SwiftUI

struct VibeButton: View {
    let vibe: Vibe
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack {
                IconImage(name: vibe.imageName)
                Text(vibe.title)
                    .font(.system(.headline, design: .rounded, weight: .medium))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(RoundedRectangle(cornerRadius: 20).fill(.white.opacity(0.1)))
        }
        .buttonStyle(PressableButtonStyle())
    }
}

#Preview {
    ZStack {
        Color(.tapp).ignoresSafeArea()
        HStack {
            VibeButton(vibe: .joy, action: {})
            VibeButton(vibe: .angry, action: {})
        }
        .padding()
    }
}
