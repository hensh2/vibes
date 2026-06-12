//
//  DeepLinkTests.swift
//  VibesTests
//
//  Created by Hen Shabat on 11/06/2026.
//

import Testing
import Foundation
@testable import Vibes

@MainActor
struct DeepLinkTests {

    @Test("Widget-built URLs round-trip for every vibe", arguments: Vibe.allCases)
    func widgetURLRoundTrips(vibe: Vibe) throws {
        let url = try #require(DeepLink.widgetURL(for: vibe))
        let link = try #require(DeepLink(url: url))
        #expect(link.vibe == vibe)
        #expect(link.source == .widget)
    }

    @Test("Untagged URLs parse as external")
    func untaggedURLIsExternal() throws {
        let link = try #require(DeepLink(url: URL(string: "vibes://vibe/chill")!))
        #expect(link.vibe == .chill)
        #expect(link.source == .external)
    }

    @Test("An unknown source tag is demoted to external, not trusted")
    func unknownSourceTagIsExternal() throws {
        let link = try #require(DeepLink(url: URL(string: "vibes://vibe/joy?source=hacker")!))
        #expect(link.source == .external)
    }

    @Test("Malformed URLs are rejected", arguments: [
        "vibes://vibe/Joy",        // raw values are lowercase by design
        "vibes://vibe/banana",     // not a vibe
        "vibes://vibe",            // no path
        "vibes://party/joy",       // unknown host
        "other://vibe/joy",        // wrong scheme
    ])
    func malformedURLsAreRejected(raw: String) throws {
        let url = try #require(URL(string: raw))
        #expect(DeepLink(url: url) == nil)
    }
}
