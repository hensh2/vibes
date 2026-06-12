//
//  WidgetArrivalEffect.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import SwiftUI

// The whole widget-arrival show in one self-contained modifier: the vibe's
// color floods out of the hero card, drains back in, the card bursts icons
// under gravity - then the caller is told it's banner time. The host view
// only provides the trigger and the hero position; all animation state and
// timing live here.
struct WidgetArrivalEffect: ViewModifier {
    let vibe: Vibe?
    let trigger: Int          // increments per arrival, so repeats re-fire
    let heroCenter: CGPoint?
    let onBannerBeat: () -> Void

    @State private var floodVibe: Vibe?
    @State private var floodExpanded = false
    @State private var burstVibe: Vibe?
    @State private var burstStart = Date.now
    @State private var runTask: Task<Void, Never>?

    func body(content: Content) -> some View {
        content
            .overlay {
                if let vibe = floodVibe {
                    VibeFloodOverlay(vibe: vibe, expanded: floodExpanded,
                                     target: heroCenter)
                }
            }
            .overlay {
                if let vibe = burstVibe {
                    VibeBurstOverlay(vibe: vibe, origin: heroCenter,
                                     startDate: burstStart)
                }
            }
            .onChange(of: trigger) {
                if let vibe {
                    run(vibe)
                }
            }
    }

    private func run(_ vibe: Vibe) {
        // A new arrival replaces any show still in flight; the cancelled
        // task bows out without touching state (the new run owns it now),
        // so rapid double-taps can't make two choreographies fight.
        runTask?.cancel()
        floodVibe = vibe
        floodExpanded = false
        runTask = Task {
            // One tick so the circle exists at its tiny size before the
            // expansion animates - otherwise insert + scale merge into a
            // single frame and nothing visibly grows. (try? sleep returns
            // immediately on cancellation, hence the explicit guards.)
            try? await Task.sleep(for: .milliseconds(60))
            guard !Task.isCancelled else { return }
            withAnimation(.easeIn(duration: 0.45)) {
                floodExpanded = true
            }
            try? await Task.sleep(for: .milliseconds(450))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.45)) {
                floodExpanded = false
            }
            try? await Task.sleep(for: .milliseconds(450))
            guard !Task.isCancelled else { return }
            floodVibe = nil
            // The hero card just swallowed the flood - release the energy:
            // icons burst out of it and rain off the screen, while the
            // caller shows its banner as the closing beat.
            burstStart = .now
            burstVibe = vibe
            onBannerBeat()
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            burstVibe = nil
        }
    }
}

extension View {
    func widgetArrival(_ vibe: Vibe?, trigger: Int, from heroCenter: CGPoint?,
                       onBannerBeat: @escaping () -> Void) -> some View {
        modifier(WidgetArrivalEffect(vibe: vibe, trigger: trigger,
                                     heroCenter: heroCenter,
                                     onBannerBeat: onBannerBeat))
    }
}
