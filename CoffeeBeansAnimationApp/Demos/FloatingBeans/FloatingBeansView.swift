//
//  FloatingBeansView.swift
//  CoffeeBeansAnimationApp
//
//  Created by Alexandre Bevilacqua on 11.01.2025.
//

import SwiftUI

/// Self-contained showcase: 50 coffee beans sit still at random positions.
/// Tapping scatters them with a fade, then a fresh batch spawns in.
struct FloatingBeansView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var batch = BeanBatch()
    @State private var respawn: Task<Void, Never>?

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.clear
                    .contentShape(Rectangle())

                ForEach(batch.beans) { bean in
                    Image("clearBean")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                        // Rotate before positioning, so the bean turns around
                        // its own center and stays where `position` puts it.
                        .rotationEffect(bean.rotation)
                        .position(
                            x: bean.position.x * geo.size.width,
                            y: bean.position.y * geo.size.height
                        )
                        .opacity(bean.opacity)
                        .animation(.easeInOut(duration: bean.speed), value: bean.position)
                        .animation(.easeInOut(duration: bean.speed), value: bean.opacity)
                        .accessibilityHidden(true)
                }
            }
            .onTapGesture { scatter() }
        }
        .ignoresSafeArea()
        // VoiceOver gets one button instead of 50 unlabeled images.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Scatter the beans")
        .accessibilityHint(reduceMotion
            ? "Plays an animation: 50 coffee beans fade out, then new beans appear."
            : "Plays an animation: 50 coffee beans fly apart and fade out, then new beans appear.")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { scatter() }
        // Not read aloud. It tells the UI test that a new batch is there.
        .accessibilityIdentifier(batch.id.uuidString)
        // Beans near the edges stretch the button past the screen, which hides
        // the frame that keyboard users see around it.
        .contentShape(.accessibility, Rectangle().inset(by: 4))
        .onDisappear {
            respawn?.cancel()
            batch = BeanBatch()
        }
    }

    /// Scatters the beans, then shows a new batch once the slowest one has
    /// finished.
    private func scatter() {
        guard let duration = batch.scatter(reduceMotion: reduceMotion) else { return }
        VoiceOver.announce(reduceMotion
            ? "The coffee beans are fading out"
            : "The coffee beans are flying apart and fading out")
        respawn = Task {
            try? await Task.sleep(for: .seconds(duration))
            guard !Task.isCancelled else { return }
            batch = BeanBatch()
            VoiceOver.announce("New coffee beans are in place", priority: .low)
        }
    }
}

#Preview {
    ZStack {
        CoffeeArtBackgroundView()
        FloatingBeansView()
    }
}
