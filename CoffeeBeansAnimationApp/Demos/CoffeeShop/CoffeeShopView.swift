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
    }
}

#Preview {
    CoffeeShopView()
}
