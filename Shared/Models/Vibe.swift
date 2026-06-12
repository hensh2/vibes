//
//  Vibe.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import SwiftUI

enum Vibe: String, CaseIterable, Identifiable {

    case focus, chill, joy, angry, confused

    var id: String {
        rawValue
    }

    var imageName: String {
        "vibe-\(rawValue)"
    }

    var color: Color {
        switch self {
        case .focus:
            return .blue
        case .chill:
            return .mint
        case .joy:
            return .yellow
        case .angry:
            return .red
        case .confused:
            return .orange
        }
    }

    var title: String {
        switch self {
        case .focus:
            return "Focus"
        case .chill:
            return "Chill"
        case .joy:
            return "Joy"
        case .angry:
            return "Angry"
        case .confused:
            return "Confused"
        }
    }

}
