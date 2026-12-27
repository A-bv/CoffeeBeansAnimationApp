//
//  CoffeeChoiceView.swift
//  CoffeeBeansAnimationApp
//
//  Created by Alexandre Bevilacqua on 12.01.2025.
//

import SwiftUI

struct CoffeeChoiceView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // Scrolls only when the cards are taller than the screen: in landscape
        // or with a large text size.
        ViewThatFits(in: .vertical) {
            choices
            ScrollView { choices }
        }
    }

    private var choices: some View {
        // One card per row at the largest text sizes, so words are not cut.
        let cards = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 0))
            : AnyLayout(HStackLayout(spacing: 0))

        return VStack(alignment: .leading) {
            Text("Best choice")
                .foregroundStyle(Color.white)
                .font(.system(.title3, design: .rounded, weight: .semibold))
                .accessibilityAddTraits(.isHeader)
                .padding()

            cards {
                CoffeeBeanOption(name: "Robusta beans", description: "A strong, bold flavor and high caffeine content.", price: 15, imageName: "beansGlassNoB")
                CoffeeBeanOption(name: "Arabica beans", description: "Experience a smooth, low acidity flavor in your coffee.", price: 12, imageName: "beansGlassNoB")
            }
        }
        .padding(5)
    }
}

#Preview {
    ZStack {
        CoffeeArtBackgroundView()
        CoffeeChoiceView()
    }
}
