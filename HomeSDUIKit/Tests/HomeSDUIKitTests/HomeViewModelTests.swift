import XCTest
@testable import HomeSDUIKit

@MainActor
final class HomeViewModelTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suiteName = "HomeViewModelTests"

    override func setUp() async throws {
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
    }

    func test_givenUseCaseSucceeds_whenLoading_thenStateIsLoaded() async {
        let components: [Component] = [.header(id: "h", HeaderData(greeting: "Olá", avatarInitials: "LS"))]
        let sut = makeSUT(result: .success(LoadedHome(components: components, source: .network)))

        await sut.load()

        XCTAssertEqual(sut.state, .loaded(components, source: .network))
    }

    func test_givenUseCaseFails_whenLoading_thenStateIsFailed() async {
        let sut = makeSUT(result: .failure(StubError.offline))

        await sut.load()

        guard case .failed = sut.state else { return XCTFail("Esperava estado de erro, veio \(sut.state)") }
    }

    func test_whenTogglingBalance_thenPreferenceIsSaved() {
        let sut = makeSUT(result: .failure(StubError.offline))

        sut.toggleBalanceVisibility()

        XCTAssertTrue(sut.isBalanceHidden)
        XCTAssertTrue(defaults.bool(forKey: HomeViewModel.balanceHiddenKey))
    }

    func test_givenSavedPreference_whenCreated_thenBalanceStartsHidden() {
        defaults.set(true, forKey: HomeViewModel.balanceHiddenKey)

        let sut = makeSUT(result: .failure(StubError.offline))

        XCTAssertTrue(sut.isBalanceHidden)
    }

    func test_whenTappingComponent_thenForwardsDeeplinkToCoordinator() {
        let coordinator = SpyCoordinator()
        let sut = makeSUT(result: .failure(StubError.offline), coordinator: coordinator)

        sut.didTap(deeplink: "app://pix")

        XCTAssertEqual(coordinator.openedDeeplinks, ["app://pix"])
    }

    // MARK: - Helpers

    private func makeSUT(result: Result<LoadedHome, Error>, coordinator: HomeCoordinating? = nil) -> HomeViewModel {
        HomeViewModel(useCase: StubLoadHomeUseCase(result: result), coordinator: coordinator, defaults: defaults)
    }
}
