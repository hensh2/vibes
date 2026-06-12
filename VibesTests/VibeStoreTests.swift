//
//  VibeStoreTests.swift
//  VibesTests
//
//  Created by Hen Shabat on 11/06/2026.
//

import Testing
import Foundation
@testable import Vibes

// Stateful store tests run against the injected seams: a scratch
// UserDefaults suite, a frozen clock, and a reload-counting spy.
// .serialized because the seams are shared statics - parallel suites
// would stomp each other's swapped-in dependencies.
@Suite(.serialized)
@MainActor
struct VibeStoreStateTests {

    private final class ReloadSpy {
        var count = 0
    }

    private let spy = ReloadSpy()
    private let frozenNow = Date(timeIntervalSince1970: 1_000_000)

    init() {
        let suiteName = "vibes-state-tests"
        let scratch = UserDefaults(suiteName: suiteName)!
        scratch.removePersistentDomain(forName: suiteName)
        VibeStore.defaults = scratch
        VibeStore.now = { [frozenNow] in frozenNow }
        VibeStore.reloadWidgets = { [spy] in spy.count += 1 }
    }

    @Test("A pick stores the vibe, increments the count, reloads the widget once")
    func pickStoresAndReloads() {
        VibeStore.pick(.joy)
        #expect(VibeStore.currentVibe == .joy)
        #expect(VibeStore.pickCount == 1)
        #expect(spy.count == 1)
    }

    @Test("Every pick triggers exactly one widget reload")
    func oneReloadPerPick() {
        VibeStore.pick(.chill)
        VibeStore.pick(.joy)
        VibeStore.pick(.angry)
        #expect(spy.count == 3)
    }

    @Test("The 7th pick starts a party lasting partyDuration")
    func seventhPickStartsParty() {
        for _ in 1...VibeStore.streakTarget { VibeStore.pick(.joy) }
        #expect(VibeStore.partyStarts == frozenNow)
        #expect(VibeStore.activePartyEnds == frozenNow.addingTimeInterval(VibeStore.partyDuration))
    }

    @Test("Any pick after the 7th ends the party early")
    func laterPickEndsPartyEarly() {
        for _ in 1...VibeStore.streakTarget { VibeStore.pick(.joy) }
        VibeStore.pick(.chill)
        #expect(VibeStore.partyStarts == nil)
        #expect(VibeStore.activePartyEnds == nil)
    }

    @Test("The party expires on its own once partyDuration has passed")
    func partyExpires() {
        for _ in 1...VibeStore.streakTarget { VibeStore.pick(.joy) }

        VibeStore.now = { [frozenNow] in frozenNow.addingTimeInterval(VibeStore.partyDuration - 1) }
        #expect(VibeStore.activePartyEnds != nil, "one second before the hour, still partying")

        VibeStore.now = { [frozenNow] in frozenNow.addingTimeInterval(VibeStore.partyDuration) }
        #expect(VibeStore.activePartyEnds == nil, "at the hour, the party is over")
    }
}

@MainActor
struct StreakTests {

    @Test("Zero picks means no streak")
    func zeroPicks() {
        #expect(VibeStore.streak(for: 0) == 0)
    }

    @Test("The first pick starts the cycle at 1")
    func firstPick() {
        #expect(VibeStore.streak(for: 1) == 1)
    }

    @Test("The 7th pick completes the row")
    func seventhPick() {
        #expect(VibeStore.streak(for: VibeStore.streakTarget) == VibeStore.streakTarget)
    }

    @Test("The 8th pick starts a fresh cycle")
    func eighthPick() {
        #expect(VibeStore.streak(for: VibeStore.streakTarget + 1) == 1)
    }

    @Test("The streak never leaves 0...streakTarget")
    func streakStaysInRange() {
        for count in 0...100 {
            let streak = VibeStore.streak(for: count)
            #expect(streak >= 0 && streak <= VibeStore.streakTarget)
        }
    }
}
