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
    @State private var isAnnouncing = false

    /// When a button's name changes, VoiceOver reads only the new name. This says
    /// that it is a button, once the announcement before the name was heard in full.
    private func sayButton(after notification: Notification) {
        guard isAnnouncing else { return }
        isAnnouncing = false
        let wasHeard = notification.userInfo?[UIAccessibility.announcementWasSuccessfulUserInfoKey] as? Bool
        guard wasHeard == true else { return }
        Task {
            // Lets VoiceOver start the new name. "button" then waits for its end.
            try? await Task.sleep(for: .milliseconds(300))
            VoiceOver.announce("button", priority: .low)
        }
    }

    var body: some View {
        VStack {
            Button {
                withAnimation {
                    showCoffee.toggle()
                }
                isAnnouncing = UIAccessibility.isVoiceOverRunning
                VoiceOver.announce(showCoffee ? "The cup of coffee is showing" : "The cup of coffee disappeared")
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
                        .accessibilityRemoveTraits(.isImage)
                        .accessibilityAddTraits(.isStaticText)
                        .padding()
                        // With Reduce Motion the cup fades instead of scaling.
                        .transition(reduceMotion ? .opacity : .scale)
                }
            }
            .frame(height: 132)
        }
        .padding()
        .onReceive(NotificationCenter.default.publisher(for: UIAccessibility.announcementDidFinishNotification)) {
            sayButton(after: $0)
        }
    }
}

#Preview {
    RevealCupView()
}
