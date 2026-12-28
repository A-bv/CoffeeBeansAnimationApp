//
//  AnimationDemo.swift
//  CoffeeBeansAnimationApp
//
//  Created by Alexandre Bevilacqua on 29.06.2026.
//

import SwiftUI

/// Each case is one demo of the gallery. To add a demo, add a case here with a
/// `subtitle`, a `symbol` and a `destination`: the gallery then lists it by
/// itself, via `CaseIterable`.
enum AnimationDemo: String, CaseIterable, Identifiable {
    case coffeeShop = "Coffee Shop"
    case floatingBeans = "Floating Beans"
    case coffeeArt = "Coffee Art Background"
    case risingSteam = "Rising Steam"
    case revealCup = "Reveal Cup"
    case doughnutCard = "Doughnut Card"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .coffeeShop:      return "Animated storefront with glass cards"
        case .floatingBeans:   return "Tap to scatter 50 beans"
        case .coffeeArt:       return "Pulsing blurred gradient backdrop"
        case .risingSteam:     return "Steam wisps rising from a cup"
        case .revealCup:       return "Button-triggered scale transition"
        case .doughnutCard:    return "Spinning doughnut on a product card"
        }
    }

    var symbol: String {
        switch self {
        case .coffeeShop:      return "storefront.fill"
        case .floatingBeans:   return "sparkles"
        case .coffeeArt:       return "circle.hexagongrid.fill"
        case .risingSteam:     return "smoke.fill"
        case .revealCup:       return "cup.and.saucer.fill"
        case .doughnutCard:    return "circle.dashed"
        }
    }

    @MainActor @ViewBuilder
    var destination: some View {
        switch self {
        case .coffeeShop:
            CoffeeShopView()
        case .floatingBeans:
            ZStack {
                CoffeeArtBackgroundView()
                FloatingBeansView()
            }
        case .coffeeArt:
            CoffeeArtBackgroundView(isDescribed: true)
        case .risingSteam:
            RisingSteamView()
        case .revealCup:
            RevealCupView()
        case .doughnutCard:
            DoughnutView()
                .padding()
        }
    }
}
