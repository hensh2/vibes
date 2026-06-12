//
//  GeometryProxy+Global.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import SwiftUI

extension GeometryProxy {
    // Convert a global-space point into this proxy's local space - used by
    // the arrival overlays to aim at the hero card's measured position.
    func local(fromGlobal point: CGPoint) -> CGPoint {
        let origin = frame(in: .global).origin
        return CGPoint(x: point.x - origin.x, y: point.y - origin.y)
    }
}
