//
//  FloatingBeansTests.swift
//  CoffeeBeansAnimationAppTests
//

import Testing
import CoreGraphics
@testable import CoffeeBeansAnimationApp

struct FloatingBeansTests {

    @Test func aBatchHasFiftyBeansInsideTheContainer() {
        let beans = BeanBatch().beans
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
        let beans = BeanBatch().beans
        let corners: Set<CGFloat> = [0, 1]
        let inACorner = beans.filter { corners.contains($0.position.x) && corners.contains($0.position.y) }
        #expect(inACorner.isEmpty)
    }

    @Test func aTapFadesAndMovesEveryBean() {
        var batch = BeanBatch()
        let before = batch.beans
        let duration = batch.scatter(reduceMotion: false)
        #expect(duration == before.map(\.speed).max())
        for (old, new) in zip(before, batch.beans) {
            #expect(new.id == old.id)
            #expect(new.opacity == 0)
            #expect(new.position != old.position)
        }
    }

    @Test func withReduceMotionATapOnlyFadesTheBeans() {
        var batch = BeanBatch()
        let before = batch.beans
        #expect(batch.scatter(reduceMotion: true) != nil)
        #expect(batch.beans.map(\.position) == before.map(\.position))
        #expect(batch.beans.allSatisfy { $0.opacity == 0 })
    }

    @Test func aSecondTapIsIgnored() {
        var batch = BeanBatch()
        _ = batch.scatter(reduceMotion: false)
        let scattered = batch.beans.map(\.position)
        #expect(batch.scatter(reduceMotion: false) == nil)
        #expect(batch.beans.map(\.position) == scattered)
    }

    /// The view replaces a scattered batch with a new one.
    @Test func aNewBatchCanBeScatteredAgain() {
        var batch = BeanBatch()
        let first = Set(batch.beans.map(\.id))
        _ = batch.scatter(reduceMotion: false)
        batch = BeanBatch()
        #expect(first.isDisjoint(with: batch.beans.map(\.id)))
        #expect(batch.scatter(reduceMotion: false) != nil)
    }
}
