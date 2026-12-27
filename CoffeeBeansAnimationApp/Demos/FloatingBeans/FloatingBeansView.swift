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
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { scatter() }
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
        respawn = Task {
            try? await Task.sleep(for: .seconds(duration))
            guard !Task.isCancelled else { return }
            batch = BeanBatch()
        }
    }
}

#Preview {
    ZStack {
        CoffeeArtBackgroundView()
        FloatingBeansView()
    }
}
