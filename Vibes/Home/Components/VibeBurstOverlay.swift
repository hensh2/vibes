//
//  VibeBurstOverlay.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import SwiftUI

// Clear-background particle burst: vibe icons explode out of the hero card,
// arc under gravity, and fall off the bottom of the screen. Drawn with
// Canvas inside TimelineView(.animation) - one view, 60fps, real physics.
struct VibeBurstOverlay: View {
    let vibe: Vibe
    let origin: CGPoint?   // hero card center, in global coordinates
    let startDate: Date

    private static let gravity: CGFloat = 1400   // points / s^2

    private struct Particle {
        let vx: CGFloat      // launch velocity, points/s
        let vy: CGFloat
        let size: CGFloat
        let spin: CGFloat    // radians/s
    }

    // Launch parameters are constant for a particle's whole life and don't
    // depend on the vibe or the trigger - so they're computed once per
    // process instead of 50 sin-hashes on every frame of every burst.
    private static let particles: [Particle] = (0..<50).map { i in
        let angle = (-90 + (rand(i, 1) * 150 - 75)) * .pi / 180
        let speed = 320 + rand(i, 2) * 380
        return Particle(vx: cos(angle) * speed,
                        vy: sin(angle) * speed,
                        size: 22 + rand(i, 3) * 18,
                        spin: (rand(i, 4) * 4 - 2) * .pi)
    }

    var body: some View {
        GeometryReader { proxy in
            let launch = origin.map { proxy.local(fromGlobal: $0) }
                ?? CGPoint(x: proxy.size.width / 2, y: proxy.size.height * 0.3)
            let image = Image(vibe.imageName)

            TimelineView(.animation) { context in
                Canvas { ctx, canvasSize in
                    let t = CGFloat(context.date.timeIntervalSince(startDate))
                    guard t >= 0 else { return }
                    let resolved = ctx.resolve(image)
                    // Terms shared by every particle this frame.
                    let drop = 0.5 * Self.gravity * t * t
                    let fadeIn = min(1, t / 0.08)

                    for p in Self.particles {
                        // Projectile motion: p = p0 + v*t + 0.5*g*t^2.
                        let x = launch.x + p.vx * t
                        let y = launch.y + p.vy * t + drop

                        // Particles that fell past the bottom are done.
                        guard y - p.size / 2 < canvasSize.height else { continue }

                        var c = ctx
                        c.opacity = fadeIn
                        c.translateBy(x: x, y: y)
                        c.rotate(by: .radians(p.spin * t))
                        c.draw(resolved, in: CGRect(x: -p.size / 2, y: -p.size / 2,
                                                    width: p.size, height: p.size))
                    }
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    // Cheap deterministic pseudo-random in 0...1, stable per (index, salt).
    private static func rand(_ i: Int, _ salt: Int) -> CGFloat {
        abs(sin(CGFloat(i) * 12.9898 + CGFloat(salt) * 78.233) * 43758.5453)
            .truncatingRemainder(dividingBy: 1)
    }
}
