//
//  RisingSteamView.swift
//  CoffeeBeansAnimationApp
//
//  Created by Alexandre Bevilacqua on 29.06.2026.
//

import SwiftUI

/// Self-contained showcase: wisps of steam rise from a coffee cup, swaying and
/// fading out as they climb, looping forever.
struct RisingSteamView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// One steam wisp. Randomized properties are computed once so the rising
    /// pattern stays stable across re-renders.
    private struct Wisp: Identifiable {
        let id = UUID()
        let xOffset: CGFloat   // horizontal position relative to the cup centre
        let size: CGFloat
        let sway: CGFloat      // horizontal drift while rising
        let duration: Double
        let delay: Double
    }

    private static func makeWisps() -> [Wisp] {
        (0..<7).map { index in
            Wisp(
                xOffset: .random(in: -26...26),
                size: .random(in: 18...32),
                sway: .random(in: 12...26),
                duration: .random(in: 2.5...4.0),
                delay: Double(index) * 0.35
            )
        }
    }

    @State private var wisps = RisingSteamView.makeWisps()
    @State private var animate = false

    /// With Reduce Motion the wisps stay still above the cup.
    private var isRising: Bool { animate && !reduceMotion }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(.sRGB, red: 0.12, green: 0.07, blue: 0.04, opacity: 1.0),
                    Color(.sRGB, red: 0.04, green: 0.02, blue: 0.01, opacity: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ZStack {
                ForEach(wisps) { wisp in
                    Capsule()
                        .fill(.white)
                        .frame(width: wisp.size * 0.5, height: wisp.size)
                        .blur(radius: 7)
                        .opacity(isRising ? 0 : 0.5)
                        .offset(
                            x: wisp.xOffset + (isRising ? wisp.sway : -wisp.sway),
                            y: isRising ? -190 : -55
                        )
                        .animation(
                            .easeOut(duration: wisp.duration)
                                .repeatForever(autoreverses: false)
                                .delay(wisp.delay),
                            value: isRising
                        )
                }

                Image(systemName: "cup.and.saucer.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 140, height: 140)
                    .foregroundStyle(.brown)
                    // The wisps are plain shapes, which VoiceOver skips, so the
                    // cup describes the whole scene.
                    .accessibilityLabel(reduceMotion
                        ? "White steam above a brown cup of coffee"
                        : "Animation: white steam rises from a brown cup of coffee and fades out")
                    .accessibilityRemoveTraits(.isImage)
                    .accessibilityAddTraits(.isStaticText)
            }
            // A new identity discards the running animations, so the steam also
            // stops when Reduce Motion is turned on while it is on screen.
            .id(reduceMotion)
        }
        // The background is dark brown in light and dark mode, so the title
        // must stay light in both.
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onChange(of: reduceMotion, initial: true) { animate = !reduceMotion }
    }
}

#Preview {
    RisingSteamView()
}
