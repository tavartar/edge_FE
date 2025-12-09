// edge_FE/App/AudioLevelMeter.swift
import SwiftUI

struct AudioLevelMeter: View {
    let level: Float

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width * CGFloat(min(max(level, 0), 1))
            Rectangle()
                .fill(Color.green)
                .frame(width: w)
                .animation(.easeOut, value: level)
        }
        .background(Color.gray.opacity(0.2))
        .cornerRadius(4)
    }
}
