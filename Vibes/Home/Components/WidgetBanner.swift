//
//  WidgetBanner.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import SwiftUI

struct WidgetBanner: View {
    var body: some View {
        Label("Opened from your widget", systemImage: "widget.small")
            .font(.system(.headline, design: .rounded, weight: .semibold))
            .foregroundStyle(.white)
            .padding()
            .background(Capsule().fill(.white.opacity(0.1)))
    }
}

#Preview {
    ZStack {
        Color(.tapp).ignoresSafeArea()
        WidgetBanner()
    }
}
