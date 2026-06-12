//
//  DeepLink.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import Foundation

// Single source of truth for the vibes:// URL grammar: the widget BUILDS
// links from the same constants the app PARSES, so the two sides cannot
// drift. (The scheme is also registered in the app target's URL Types -
// keep that in sync if it ever changes.) Pure value type, no UI, no side
// effects - testable in isolation.
struct DeepLink {

    static let scheme = "vibes"
    private static let vibeHost = "vibe"
    private static let sourceKey = "source"

    enum Source: String {
        case widget
        case external
    }

    let vibe: Vibe
    let source: Source

    init?(url: URL) {
        guard url.scheme == Self.scheme,
              url.host() == Self.vibeHost,
              let raw = url.pathComponents.last,
              let vibe = Vibe(rawValue: raw) else { return nil }
        self.vibe = vibe

        // The widget tags its links with ?source=widget; anything without
        // the tag is an external link (Safari, another app, simctl).
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let tag = components?.queryItems?.first(where: { $0.name == Self.sourceKey })?.value
        source = tag.flatMap(Source.init(rawValue:)) ?? .external
    }

    // The widget's tap target - built from the same vocabulary the parser
    // reads above.
    static func widgetURL(for vibe: Vibe) -> URL? {
        URL(string: "\(scheme)://\(vibeHost)/\(vibe.rawValue)?\(sourceKey)=\(Source.widget.rawValue)")
    }
}
