import XCTest
@testable import HomeSDUIKit

final class ComponentDecodingTests: XCTestCase {

    func test_givenServerHome_whenDecoding_thenKeepsComponentsInServerOrder() throws {
        let screen = try HomeScreen.decode(from: Fixture.home())

        XCTAssertEqual(screen.version, 1)
        XCTAssertEqual(
            screen.components.map(\.id),
            ["header", "balance", "shortcuts", "promo-cashback", "for-you", "future-widget"]
        )
    }

    func test_givenBalanceComponent_whenDecoding_thenReadsAmountAsDecimal() throws {
        let screen = try HomeScreen.decode(from: Fixture.home())

        guard case let .balance(_, data) = screen.components[1] else {
            return XCTFail("O segundo componente deveria ser o saldo")
        }
        XCTAssertEqual(data.amount, Decimal(string: "4821.37"))
        XCTAssertEqual(data.currency, "BRL")
    }

    func test_givenUnknownType_whenDecoding_thenBecomesUnsupportedInsteadOfFailing() throws {
        let json = Data(#"{"version":1,"components":[{"id":"x","type":"stories","data":{}}]}"#.utf8)

        let screen = try HomeScreen.decode(from: json)

        XCTAssertEqual(screen.components, [.unsupported(id: "x", type: "stories")])
        XCTAssertFalse(screen.components[0].isSupported)
    }

    func test_givenKnownTypeWithBrokenData_whenDecoding_thenThrows() {
        let json = Data(#"{"version":1,"components":[{"id":"b","type":"balance","data":{"title":"Saldo"}}]}"#.utf8)

        XCTAssertThrowsError(try HomeScreen.decode(from: json))
    }
}
