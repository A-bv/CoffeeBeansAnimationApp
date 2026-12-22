//
//  AnimationDemoTests.swift
//  CoffeeBeansAnimationAppTests
//

import Testing
import UIKit
@testable import CoffeeBeansAnimationApp

/// The gallery is built from `AnimationDemo`, so a broken case shows up as a
/// broken card.
struct AnimationDemoTests {

    @Test func listsSixDemosWithUniqueTitles() {
        let titles = AnimationDemo.allCases.map(\.rawValue)
        #expect(titles.count == 6)
        #expect(Set(titles).count == titles.count)
    }

    @Test(arguments: AnimationDemo.allCases)
    func hasASubtitleAndAnExistingSymbol(demo: AnimationDemo) {
        #expect(!demo.subtitle.isEmpty)
        #expect(UIImage(systemName: demo.symbol) != nil, "\(demo.symbol) is not an SF Symbol")
    }
}
