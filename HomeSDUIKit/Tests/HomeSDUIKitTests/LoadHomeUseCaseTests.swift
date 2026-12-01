import XCTest
@testable import HomeSDUIKit

/// Cenários escritos no formato Dado / Quando / Então (BDD).
final class LoadHomeUseCaseTests: XCTestCase {

    func test_givenServerResponds_whenLoading_thenShowsNetworkHomeAndUpdatesCache() async throws {
        let data = try Fixture.home()
        let cache = InMemoryHomeCache()
        let sut = makeSUT(service: .success(data), cache: cache)

        let home = try await sut.execute()

        XCTAssertEqual(home.source, .network)
        XCTAssertEqual(cache.saveCount, 1)
        XCTAssertEqual(cache.stored, data)
    }

    func test_givenServerResponds_whenLoading_thenDropsUnsupportedComponents() async throws {
        let sut = makeSUT(service: .success(try Fixture.home()))

        let home = try await sut.execute()

        XCTAssertFalse(home.components.contains { $0.id == "future-widget" })
        XCTAssertEqual(home.components.count, 5)
    }

    func test_givenRemoteConfigDisablesBanner_whenLoading_thenBannerIsHidden() async throws {
        let sut = makeSUT(
            service: .success(try Fixture.home()),
            remoteConfig: StaticRemoteConfig(disabledComponentIDs: ["promo-cashback"])
        )

        let home = try await sut.execute()

        XCTAssertFalse(home.components.contains { $0.id == "promo-cashback" })
    }

    func test_givenOfflineWithCache_whenLoading_thenFallsBackToCache() async throws {
        let cache = InMemoryHomeCache(stored: try Fixture.home())
        let sut = makeSUT(service: .failure(StubError.offline), cache: cache)

        let home = try await sut.execute()

        XCTAssertEqual(home.source, .cache)
        XCTAssertEqual(home.components.first?.id, "header")
        XCTAssertEqual(cache.saveCount, 0)
    }

    func test_givenOfflineWithoutCache_whenLoading_thenThrows() async {
        let sut = makeSUT(service: .failure(StubError.offline))

        do {
            _ = try await sut.execute()
            XCTFail("Deveria lançar erro sem servidor e sem cache")
        } catch {
            XCTAssertEqual(error as? StubError, .offline)
        }
    }

    func test_givenServerSendsInvalidJSON_whenLoading_thenUsesCacheAndKeepsIt() async throws {
        let valid = try Fixture.home()
        let cache = InMemoryHomeCache(stored: valid)
        let sut = makeSUT(service: .success(Data("{".utf8)), cache: cache)

        let home = try await sut.execute()

        XCTAssertEqual(home.source, .cache)
        XCTAssertEqual(cache.stored, valid, "Um JSON inválido nunca deve sobrescrever o cache bom")
    }

    // MARK: - Helpers

    private func makeSUT(
        service: Result<Data, Error>,
        cache: InMemoryHomeCache = InMemoryHomeCache(),
        remoteConfig: RemoteConfigProviding = StaticRemoteConfig()
    ) -> DefaultLoadHomeUseCase {
        DefaultLoadHomeUseCase(service: StubHomeService(result: service), cache: cache, remoteConfig: remoteConfig)
    }
}
