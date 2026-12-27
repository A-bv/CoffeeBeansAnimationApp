//
//  RevealCupView.swift
//  CoffeeBeansAnimationApp
//
//  Created by Alexandre Bevilacqua on 11.01.2025.
//

import SwiftUI

/// Simple showcase: a button that reveals a coffee cup with a scale transition.
struct RevealCupView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showCoffee = false

    var body: some View {
        VStack {
            Button {
                withAnimation {
                    showCoffee.toggle()
                }
            } label: {
                Text(showCoffee ? "Hide Coffee" : "Show Coffee")
                    .font(.headline)
                    .padding()
                    .foregroundStyle(.white)
                    .background(Color("Chocolat"))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }

            // The cup's place is always kept, so the button never moves: the frame
            // that keyboard users see around it would stay behind.
            ZStack {
                if showCoffee {
                    Image(systemName: "cup.and.saucer.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .foregroundStyle(.brown)
                        .accessibilityLabel("Cup of coffee")
                        .padding()
                        // With Reduce Motion the cup fades instead of scaling.
                        .transition(reduceMotion ? .opacity : .scale)
                }
            }
            .frame(height: 132)
        }
        .padding()
    }
}

#Preview {
    RevealCupView()
}
