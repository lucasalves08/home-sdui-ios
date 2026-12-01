import XCTest
@testable import HomeSDUIKit

@MainActor
final class AppCoordinatorTests: XCTestCase {

    func test_givenKnownDeeplinks_whenParsing_thenMapsToRoutes() {
        XCTAssertEqual(Route(deeplink: "app://pix"), .pix)
        XCTAssertEqual(Route(deeplink: "app://boleto"), .payBill)
        XCTAssertEqual(Route(deeplink: "app://transfer"), .transfer)
        XCTAssertEqual(Route(deeplink: "app://card"), .card)
        XCTAssertEqual(Route(deeplink: "app://offer/cashback"), .offer(id: "cashback"))
    }

    func test_givenUnknownOrInvalidDeeplink_whenParsing_thenReturnsNil() {
        XCTAssertNil(Route(deeplink: "app://unknown"))
        XCTAssertNil(Route(deeplink: "https://pix"))
        XCTAssertNil(Route(deeplink: "app://offer"))
        XCTAssertNil(Route(deeplink: ""))
    }

    func test_whenOpeningKnownDeeplink_thenPushesRoute() {
        let sut = AppCoordinator()

        sut.open(deeplink: "app://pix")
        sut.open(deeplink: "app://offer/cdb")

        XCTAssertEqual(sut.path, [.pix, .offer(id: "cdb")])
    }

    func test_whenOpeningUnknownDeeplink_thenDoesNotNavigate() {
        let sut = AppCoordinator()

        sut.open(deeplink: "app://unknown")

        XCTAssertTrue(sut.path.isEmpty)
    }

    func test_whenPoppingToRoot_thenClearsPath() {
        let sut = AppCoordinator()
        sut.open(deeplink: "app://pix")

        sut.popToRoot()

        XCTAssertTrue(sut.path.isEmpty)
    }
}
