//
//  GalleryUITests.swift
//  CoffeeBeansAnimationAppUITests
//

import XCTest

final class GalleryUITests: XCTestCase {

    /// The gallery titles, in order. They mirror `AnimationDemo`, which a UI
    /// test cannot import.
    private let titles = [
        "Coffee Shop",
        "Floating Beans",
        "Coffee Art Background",
        "Rising Steam",
        "Reveal Cup",
        "Doughnut Card",
    ]

    @MainActor
    override func setUp() async throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
    }

    /// Every card opens a screen titled after its demo, and Back returns to
    /// the gallery.
    @MainActor
    func testEveryCardOpensItsDemo() throws {
        let app = XCUIApplication()
        app.launch()

        let gallery = app.navigationBars["Animations"]
        XCTAssertTrue(gallery.waitForExistence(timeout: 10))

        for title in titles {
            let card = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", title + ".")).firstMatch
            XCTAssertTrue(card.waitForExistence(timeout: 5), "No card for \(title)")
            card.tap()

            let demo = app.navigationBars[title]
            XCTAssertTrue(demo.waitForExistence(timeout: 5), "\(title) did not open")

            demo.buttons.firstMatch.tap()
            XCTAssertTrue(gallery.waitForExistence(timeout: 5), "Back from \(title) did not return to the gallery")
        }
    }

    /// Floating Beans: the demo exposes a "Scatter the beans" button, and
    /// activating it keeps the demo on screen.
    @MainActor
    func testFloatingBeansExposesOneScatterButton() throws {
        let app = XCUIApplication()
        app.launch()

        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Floating Beans.")).firstMatch.tap()

        let scatter = app.buttons["Scatter the beans"]
        XCTAssertTrue(scatter.waitForExistence(timeout: 5))
        scatter.tap()

        XCTAssertTrue(scatter.exists)
        XCTAssertTrue(app.navigationBars["Floating Beans"].exists)
    }

    /// Coffee Shop: each card exposes one element that carries its name and
    /// description together.
    @MainActor
    func testCoffeeShopCardsAreSingleElements() throws {
        let app = XCUIApplication()
        app.launch()

        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Coffee Shop.")).firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Coffee Shop"].waitForExistence(timeout: 5))

        for name in ["Robusta beans", "Arabica beans"] {
            let card = app.descendants(matching: .any).matching(
                NSPredicate(format: "label BEGINSWITH %@ AND label CONTAINS %@", name, "flavor")
            )
            XCTAssertEqual(card.count, 1, "\(name) should be one element")
        }
    }

    /// Reveal Cup: the button shows the cup, then hides it.
    @MainActor
    func testRevealCupShowsAndHidesTheCup() throws {
        let app = XCUIApplication()
        app.launch()

        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Reveal Cup.")).firstMatch.tap()

        let show = app.buttons["Show Coffee"]
        XCTAssertTrue(show.waitForExistence(timeout: 5))
        show.tap()

        let hide = app.buttons["Hide Coffee"]
        XCTAssertTrue(hide.waitForExistence(timeout: 5))
        hide.tap()

        XCTAssertTrue(show.waitForExistence(timeout: 5))
    }

    /// VoiceOver describes each looping animation once, and skips the backdrop
    /// where it is only decoration.
    @MainActor
    func testEachLoopingAnimationIsDescribedOnce() throws {
        let expected = [
            ("Coffee Art Background", "blurred circles", 1),
            ("Rising Steam", "white steam", 1),
            ("Doughnut Card", "chocolate doughnut with colored sprinkles", 1),
            ("Coffee Shop", "blurred circles", 0),
            ("Floating Beans", "blurred circles", 0),
        ]
        for (title, words, count) in expected {
            let app = XCUIApplication()
            app.launch()
            app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", title + ".")).firstMatch.tap()
            XCTAssertTrue(app.navigationBars[title].waitForExistence(timeout: 5))

            let descriptions = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] %@", words))
            XCTAssertEqual(descriptions.count, count, "\(title): \(words)")
        }
    }
}
