//
//  FloatingBeansTests.swift
//  CoffeeBeansAnimationAppTests
//

import Testing
import CoreGraphics
@testable import CoffeeBeansAnimationApp

@MainActor
struct FloatingBeansTests {

    @Test func aBatchHasFiftyBeansInsideTheContainer() {
        let beans = FloatingBeansView.makeBeans()
        #expect(beans.count == 50)
        for bean in beans {
            #expect((0...1).contains(bean.position.x))
            #expect((0...1).contains(bean.position.y))
            #expect((0.5...2.0).contains(bean.speed))
            #expect(bean.opacity == 1)
        }
    }

    /// Regression: `.random(in: 0...1)` once resolved to `Int`, so every bean
    /// landed on 0 or 1 and the whole batch sat in the four corners.
    @Test func aBatchIsSpreadOverTheContainer() {
        let beans = FloatingBeansView.makeBeans()
        let corners: Set<CGFloat> = [0, 1]
        let inACorner = beans.filter { corners.contains($0.position.x) && corners.contains($0.position.y) }
        #expect(inACorner.isEmpty)
    }
}
