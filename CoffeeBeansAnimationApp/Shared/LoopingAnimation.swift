//
//  LoopingAnimation.swift
//  CoffeeBeansAnimationApp
//

import SwiftUI

/// Runs a looping animation, and keeps it still while Reduce Motion is on, also
/// when the setting changes on screen.
///
/// `content` receives `false` at first, then `true` once the view is on screen.
/// Give it the start and end values, with a `repeatForever` animation on them.
struct LoopingAnimation<Content: View>: View {
    @ViewBuilder var content: (_ isMoving: Bool) -> Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasStarted = false

    var body: some View {
        content(hasStarted && !reduceMotion)
            // A repeating animation can't be stopped. A new identity discards it.
            .id(reduceMotion)
            .onChange(of: reduceMotion, initial: true) { hasStarted = !reduceMotion }
    }
}
