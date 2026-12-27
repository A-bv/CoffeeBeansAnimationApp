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
    @State private var beans: [CoffeeBean] = FloatingBeansView.makeBeans()
    @State private var respawn: Task<Void, Never>?

    /// Internal, not private, so the unit tests can check the batch.
    static func makeBeans() -> [CoffeeBean] {
        (0..<50).map { _ in
            CoffeeBean(
                // Positions are stored as fractions (0...1) of the container so
                // the layout is resolution-independent and works on any device.
                // `CGFloat.random` is spelled out: with integer literals,
                // `.random(in: 0...1)` picks `CGPoint(x: Int, y: Int)` and
                // only returns 0 or 1, which puts every bean in a corner.
                position: CGPoint(x: CGFloat.random(in: 0...1), y: CGFloat.random(in: 0...1)),
                speed: .random(in: 0.5...2.0),
                rotation: .degrees(.random(in: 0...360))
            )
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.clear
                    .contentShape(Rectangle())

                ForEach(beans) { bean in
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
            respawn = nil
        }
    }

    /// Push every bean outward (intentionally past the edges) and fade it out,
    /// then respawn a new batch once the slowest bean has finished. A tap
    /// during a scatter is ignored. With Reduce Motion the beans only fade.
    private func scatter() {
        guard respawn == nil else { return }
        for index in beans.indices {
            if !reduceMotion {
                beans[index].position.x += .random(in: -0.6...0.6)
                beans[index].position.y += .random(in: -0.6...0.6)
            }
            beans[index].opacity = 0
        }
        let slowest = beans.map(\.speed).max() ?? 0
        respawn = Task {
            try? await Task.sleep(for: .seconds(slowest))
            guard !Task.isCancelled else { return }
            beans = Self.makeBeans()
            respawn = nil
        }
    }
}

struct CoffeeBean: Identifiable {
    let id = UUID()
    var position: CGPoint
    var speed: Double
    var opacity: Double = 1.0
    var rotation: Angle
}

#Preview {
    ZStack {
        CoffeeArtBackgroundView()
        FloatingBeansView()
    }
}
