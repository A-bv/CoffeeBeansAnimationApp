//
//  EnglishNavigationTitle.swift
//  CoffeeBeansAnimationApp
//

import SwiftUI

/// Makes VoiceOver read the large title of the gallery in English. UIKit draws
/// that title, so it doesn't receive the locale that is set on the root view.
/// Use it as the background of the first page of a `NavigationStack`.
struct EnglishNavigationTitle: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Controller { Controller() }
    func updateUIViewController(_ controller: Controller, context: Context) {}

    final class Controller: UIViewController {
        override func viewIsAppearing(_ animated: Bool) {
            super.viewIsAppearing(animated)
            navigationController?.viewControllers.first?.navigationItem.accessibilityLanguage = "en"
        }
    }
}
