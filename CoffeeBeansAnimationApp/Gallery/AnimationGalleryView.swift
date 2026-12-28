//
//  AnimationGalleryView.swift
//  CoffeeBeansAnimationApp
//
//  Created by Alexandre Bevilacqua on 29.06.2026.
//

import SwiftUI

/// Root of the app: a scrollable portfolio of animation showcases. Each card
/// pushes its demo full-screen via the navigation stack.
struct AnimationGalleryView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(AnimationDemo.allCases) { demo in
                        NavigationLink {
                            demo.destination
                                .navigationTitle(demo.rawValue)
                                .navigationBarTitleDisplayMode(.inline)
                        } label: {
                            GalleryCard(demo: demo)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .navigationTitle("Animations")
            .background(EnglishNavigationTitle())
            .background(Color(UIColor.systemGroupedBackground))
        }
    }
}

/// A single row in the gallery list.
private struct GalleryCard: View {
    let demo: AnimationDemo

    @Environment(\.colorScheme) private var colorScheme

    // The system's secondary gray is too pale on the white card.
    private var subtitleColor: Color { colorScheme == .dark ? .secondary : Color(white: 0.45) }

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: demo.symbol)
                .font(.system(size: 26))
                .foregroundStyle(.brown)
                .frame(width: 52, height: 52)
                .background(Color.brown.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(demo.rawValue)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(demo.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(subtitleColor)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(demo.rawValue). \(demo.subtitle)")
        .accessibilityAddTraits(.isButton)
    }
}

#Preview {
    AnimationGalleryView()
}
