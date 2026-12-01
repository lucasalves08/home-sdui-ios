import XCTest

final class HomeUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-useBundledHome"]
    }

    func test_givenHomeLoaded_whenTappingPix_thenOpensPixScreen() {
        app.launch()

        let pix = app.buttons["shortcut.pix"]
        XCTAssertTrue(pix.waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["banner.promo-cashback"].exists)
        pix.tap()

        XCTAssertTrue(app.navigationBars["Pix"].waitForExistence(timeout: 5))
    }

    func test_givenHomeLoaded_whenTogglingBalance_thenValueIsMasked() {
        app.launch()

        let toggle = app.buttons["balance.toggle"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 10))
        toggle.tap()

        XCTAssertEqual(app.staticTexts["balance.value"].label, "R$ ••••••")
    }

    func test_givenRemoteConfigDisablesBanner_whenLaunching_thenBannerIsNotShown() {
        app.launchArguments += ["-disable", "promo-cashback"]
        app.launch()

        XCTAssertTrue(app.buttons["shortcut.pix"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["banner.promo-cashback"].exists)
    }
}
