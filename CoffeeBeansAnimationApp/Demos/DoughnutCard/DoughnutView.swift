//
//  DoughnutView.swift
//  CoffeeBeansAnimationApp
//
//  Created by Alexandre Bevilacqua on 12.01.2025.
//

import SwiftUI

/// A ring with a hole punched out of the centre, drawn with an even-odd fill.
struct DoughnutShape: Shape {
    var holeRatio: CGFloat = 0.42

    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let outer = CGRect(
            x: rect.midX - side / 2, y: rect.midY - side / 2,
            width: side, height: side
        )
        let holeSide = side * holeRatio
        let inner = CGRect(
            x: rect.midX - holeSide / 2, y: rect.midY - holeSide / 2,
            width: holeSide, height: holeSide
        )
        var path = Path()
        path.addEllipse(in: outer)
        path.addEllipse(in: inner)
        return path
    }
}

/// A chocolate-glazed doughnut with sprinkles that slowly spins and gently bobs.
/// Sprinkles are generated once so their layout stays stable across re-renders.
struct AnimatedDoughnut: View {
    private struct Sprinkle: Identifiable {
        let id = UUID()
        let angle: Angle      // position around the ring
        let distance: CGFloat // fraction of the outer radius
        let tilt: Angle       // rotation of the sprinkle itself
        let color: Color
    }

    private static let sprinkleColors: [Color] = [.pink, .yellow, .mint, .white, .orange, .cyan]

    private static func makeSprinkles() -> [Sprinkle] {
        (0..<14).map { _ in
            Sprinkle(
                angle: .degrees(.random(in: 0...360)),
                distance: .random(in: 0.58...0.82),
                tilt: .degrees(.random(in: 0...180)),
                color: sprinkleColors.randomElement() ?? .white
            )
        }
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var sprinkles = AnimatedDoughnut.makeSprinkles()
    @State private var spin = false
    @State private var bob = false

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let radius = side / 2

            ZStack {
                // Dough base
                DoughnutShape()
                    .fill(
                        Color(.sRGB, red: 0.78, green: 0.55, blue: 0.35, opacity: 1.0),
                        style: FillStyle(eoFill: true)
                    )

                // Chocolate glaze, slightly smaller and nudged up
                DoughnutShape()
                    .fill(
                        Color(.sRGB, red: 0.30, green: 0.16, blue: 0.08, opacity: 1.0),
                        style: FillStyle(eoFill: true)
                    )
                    .scaleEffect(0.92)
                    .offset(y: -side * 0.03)

                // Sprinkles riding on the glaze
                ForEach(sprinkles) { sprinkle in
                    Capsule()
                        .fill(sprinkle.color)
                        .frame(width: side * 0.025, height: side * 0.07)
                        .rotationEffect(sprinkle.tilt)
                        .offset(y: -radius * sprinkle.distance)
                        .rotationEffect(sprinkle.angle)
                        .offset(y: -side * 0.03)
                }
            }
            .frame(width: side, height: side)
            .rotationEffect(.degrees(spin && !reduceMotion ? 360 : 0))
            .offset(y: bob && !reduceMotion ? -8 : 8)
            // A new identity discards the running animations, so the doughnut
            // also stops when Reduce Motion is turned on while it is on screen.
            .id(reduceMotion)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onChange(of: reduceMotion, initial: true) {
            // With Reduce Motion the doughnut stays still.
            spin = false
            bob = false
            guard !reduceMotion else { return }
            withAnimation(.linear(duration: 14).repeatForever(autoreverses: false)) {
                spin = true
            }
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                bob = true
            }
        }
    }
}

struct DoughnutView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // The system gray and brown are too pale on the light card.
    private var descriptionColor: Color { colorScheme == .dark ? .gray : Color(white: 0.4) }
    private var priceColor: Color { colorScheme == .dark ? .brown : Color("Chocolat") }

    var body: some View {
        // Scrolls only when the card is taller than the screen: in landscape
        // or with a large text size.
        ViewThatFits(in: .vertical) {
            card
            ScrollView { card }
        }
    }

    private var card: some View {
        VStack(spacing: 28) {
            AnimatedDoughnut()
                .frame(width: 180, height: 180)
                .accessibilityElement(children: .ignore)
                .accessibilityAddTraits(.isStaticText)
                .accessibilityLabel(reduceMotion
                    ? "A chocolate doughnut with colored sprinkles"
                    : "Animation: a chocolate doughnut with colored sprinkles turns slowly and floats up and down")

            VStack(alignment: .leading) {
                Text("Gift of flavor")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, 4)

                HStack {
                    AnimatedDoughnut()
                        .frame(width: 50, height: 50)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading) {
                        Text("Chocolate doughnut")
                            .font(.headline)
                        Text("Decadent doughnut to satisfy your sweet tooth.")
                            .font(.subheadline)
                            .foregroundStyle(descriptionColor)
                        // Whole US dollars, the same in every region: "$5".
                        Text(5.0.formatted(.currency(code: "USD").precision(.fractionLength(0)).locale(Locale(identifier: "en_US"))))
                            .font(.title2)
                            .foregroundStyle(priceColor)
                            // In words: VoiceOver reads "$5" in the iPhone's language.
                            .accessibilityLabel("5 dollars")
                    }
                }
                .padding()
                .background(Color(UIColor.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding()
    }
}

#Preview {
    DoughnutView()
}
