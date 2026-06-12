//
//  IconImage.swift
//  Vibes
//
//  Created by Hen Shabat on 11/06/2026.
//

import SwiftUI

struct IconImage: View {
    let name: String
    var size: CGFloat = 44

    var body: some View {
        Image(name)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
    }
}

#Preview {
    IconImage(name: "tap-icon")
}
