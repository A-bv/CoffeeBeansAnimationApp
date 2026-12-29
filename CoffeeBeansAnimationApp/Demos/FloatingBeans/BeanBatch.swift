//
//  BeanBatch.swift
//  CoffeeBeansAnimationApp
//

import SwiftUI

/// The 50 beans on screen, and what a tap does to them. It has no view and no
/// timer, so the unit tests can check it.
struct BeanBatch: Identifiable {
    let id = UUID()
    private(set) var beans: [CoffeeBean] = (0..<50).map { _ in
        CoffeeBean(
            // Positions are stored as fractions (0...1) of the container so
            // the layout is resolution-independent and works on any device.
            // `CGFloat.random` is spelled out: with integer literals,
            // `.random(in: 0...1)` picks `CGPoint(x: Int, y: Int)` and
            // only returns 0 or 1, which puts every bean in a corner.
            position: CGPoint(x: CGFloat.random(in: 0...1), y: CGFloat.random(in: 0...1)),
            speed: .random(in: 0.5...2.0),
            rotation: .degrees(.random(in: 0...360))
        )
    }
    private var isScattered = false

    /// Pushes every bean outward (intentionally past the edges) and fades it
    /// out. With Reduce Motion the beans only fade.
    ///
    /// Returns how long the slowest bean takes, or `nil` when the batch is
    /// already scattered: a second tap is ignored.
    mutating func scatter(reduceMotion: Bool) -> Double? {
        guard !isScattered else { return nil }
        isScattered = true
        for index in beans.indices {
            if !reduceMotion {
                beans[index].position.x += .random(in: -0.6...0.6)
                beans[index].position.y += .random(in: -0.6...0.6)
            }
            beans[index].opacity = 0
        }
        return beans.map(\.speed).max()
    }
}

struct CoffeeBean: Identifiable {
    let id = UUID()
    var position: CGPoint
    var speed: Double
    var opacity: Double = 1.0
    var rotation: Angle
}
