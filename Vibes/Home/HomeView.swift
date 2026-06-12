//
//  HomeView.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import SwiftUI

struct HomeView: View {
    @State private var selectedVibe: Vibe? = VibeStore.currentVibe
    @State private var pickCount = VibeStore.pickCount
    @Namespace private var vibeNS
    @State private var openedFromWidget = false
    @State private var heroCenter: CGPoint?
    @State private var arrivalVibe: Vibe?
    @State private var arrivalCount = 0

    private let columns = [GridItem(.flexible(), spacing: 10),
                           GridItem(.flexible(), spacing: 10)]

    var body: some View {
        ZStack {
            background
            ScrollView {
                VStack(spacing: 20) {
                    if openedFromWidget {
                        WidgetBanner()
                    }
                    
                    header

                    StreakMeter(pickCount: pickCount)

                    if let vibe = selectedVibe {
                        VibeHeroCard(vibe: vibe)
                            .matchedGeometryEffect(id: vibe, in: vibeNS)
                            .id(vibe)
                            // Track the hero card's real position so the
                            // flood drains exactly into it, wherever the
                            // layout puts it (banner shifts it, etc).
                            .onGeometryChange(for: CGPoint.self) { proxy in
                                let frame = proxy.frame(in: .global)
                                return CGPoint(x: frame.midX, y: frame.midY)
                            } action: { heroCenter = $0 }
                    }

                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(Vibe.allCases.filter { $0 != selectedVibe }) { vibe in
                            VibeButton(vibe: vibe) {
                                pick(vibe)
                            }
                            .matchedGeometryEffect(id: vibe, in: vibeNS)
                        }
                    }
                }
                .padding(20)
            }
        }
        .animation(.bouncy, value: selectedVibe)
        .sensoryFeedback(.success, trigger: pickCount)
        .animation(.bouncy, value: openedFromWidget)
        .onOpenURL(perform: handle(url:))
        .widgetArrival(arrivalVibe, trigger: arrivalCount, from: heroCenter) {
            showWidgetBanner()
        }
    }

    private func pick(_ vibe: Vibe) {
        selectedVibe = vibe
        VibeStore.pick(vibe)
        pickCount = VibeStore.pickCount
    }
    
    private func handle(url: URL) {
        guard let link = DeepLink(url: url) else { return }

        switch link.source {
        case .widget:
            // A widget tap just opens the app on the widget's vibe - the
            // widget always shows the stored vibe, so there is nothing to
            // change and nothing to count.
            selectedVibe = link.vibe
            pickCount = VibeStore.pickCount
            arrivalVibe = link.vibe
            arrivalCount += 1
        case .external:
            // External links count as a real pick - but only when they
            // actually change the vibe; re-opening the same vibe is not
            // a new pick.
            if link.vibe != VibeStore.currentVibe {
                pick(link.vibe)
            } else {
                selectedVibe = link.vibe
                pickCount = VibeStore.pickCount
            }
        }
    }

    private func showWidgetBanner() {
        openedFromWidget = true
        Task {
            try? await Task.sleep(for: .seconds(2.5))
            openedFromWidget = false
            // The arrival show is over - clear what handle(url:) set.
            arrivalVibe = nil
        }
    }

    // MARK: - Pieces

    private var background: some View {
        LinearGradient(colors: [Color(.tapp),
                                Color(.tapp).opacity(0.85),
                                Color(.tapp)],
                       startPoint: .topLeading, endPoint: .bottomLeading)
        .ignoresSafeArea()
    }

    private var header: some View {
        VStack {
            Text("Pick Your Vibe")
                .font(.system(.largeTitle, design: .rounded, weight: .heavy))
                .foregroundStyle(.white)
            Text("How are you feeling today?")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(.white)
        }
    }
}

#Preview {
    HomeView()
}
