//
//  CoffeeBeanOption.swift
//  CoffeeBeansAnimationApp
//
//  Created by Alexandre Bevilacqua on 12.01.2025.
//

import SwiftUI

struct CoffeeBeanOption: View {
    var name: String
    var description: String
    var price: Double
    var imageName: String

    // Fixed light grays: the background is dark brown in light and dark mode,
    // so the text must not follow the system appearance.
    private static let primaryText = Color(white: 0.95)
    private static let secondaryText = Color(white: 0.9)

    var body: some View {
        ZStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 0) {
                Text(name)
                    .font(.headline)
                    .foregroundStyle(Self.primaryText)
                    .padding(.top, 50)
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(Self.secondaryText)
                    .padding(.top, 5)
                    // Reserve a consistent block for the description so cards
                    // with shorter/longer copy still end up the same height.
                    .frame(minHeight: 72, alignment: .top)

                // Whole US dollars, the same in every region: "$15".
                Text(price.formatted(.currency(code: "USD").precision(.fractionLength(0)).locale(Locale(identifier: "en_US"))))
                    .foregroundStyle(Self.primaryText)
                    .font(.headline)
                    .padding(.top, 24)
                    // In words: VoiceOver reads "$15" in the iPhone's language.
                    .accessibilityLabel("\(Int(price)) dollars")
            }
            .padding()
            // Flexible width keeps both cards inside the screen (no clipped
            // arrow). Height now hugs the (equalized) content instead of
            // stretching to fill the screen.
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .background(
                ZStack(alignment: .bottomTrailing) {
                    LShape(cornerRadius: 20)
                        .fill(.ultraThinMaterial)
                        .opacity(0.3)
                        .shadow(radius: 5)

                    // Decorative: the card has no destination, so the arrow
                    // is an image, not a button, and VoiceOver skips it.
                    Image(systemName: "arrow.right.circle.fill")
                        .foregroundStyle(Color("Chocolat"))
                        .font(.system(size: 50))
                        .frame(width: 55, height: 55)
                        .clipShape(Circle())
                        .accessibilityHidden(true)
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(10)

            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(height: 100)
                .clipShape(Circle())
                .offset(y: -60)
                .accessibilityHidden(true)
        }
        .padding(.top, 60)
        // VoiceOver reads the card as one element: name, description, price.
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ZStack {
        CoffeeArtBackgroundView()
        HStack(spacing: 0) {
            CoffeeBeanOption(name: "Robusta beans", description: "A strong, bold flavor and high caffeine content.", price: 15, imageName: "beansGlassNoB")
            CoffeeBeanOption(name: "Arabica beans", description: "Experience a smooth, low acidity flavor in your coffee.", price: 12, imageName: "beansGlassNoB")
        }
    }
    .ignoresSafeArea()
}
