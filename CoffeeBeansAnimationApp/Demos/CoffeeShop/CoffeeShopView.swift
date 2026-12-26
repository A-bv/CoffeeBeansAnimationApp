//
//  CoffeeShopView.swift
//  CoffeeBeansAnimationApp
//
//  Created by Alexandre Bevilacqua on 12.01.2025.
//

import SwiftUI

struct CoffeeShopView: View {
    var body: some View {
        ZStack {
            CoffeeArtBackgroundView()
            CoffeeChoiceView()
        }
        // The background is dark brown in light and dark mode, so the title
        // must stay light in both.
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

#Preview {
    CoffeeShopView()
}
