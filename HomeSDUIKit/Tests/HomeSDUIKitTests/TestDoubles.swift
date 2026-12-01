import Foundation
@testable import HomeSDUIKit

enum Fixture {
    static func home() throws -> Data {
        let url = try XCTUnwrapURL(Bundle.module.url(forResource: "home_fixture", withExtension: "json"))
        return try Data(contentsOf: url)
    }

    private static func XCTUnwrapURL(_ url: URL?) throws -> URL {
        guard let url else { throw StubError.missingFixture }
        return url
    }
}

enum StubError: Error { case offline, missingFixture }

struct StubHomeService: HomeServicing {
    let result: Result<Data, Error>

    func fetchHome() async throws -> Data {
        try result.get()
    }
}

final class InMemoryHomeCache: HomeCaching, @unchecked Sendable {
    private(set) var stored: Data?
    private(set) var saveCount = 0

    init(stored: Data? = nil) {
        self.stored = stored
    }

    func load() -> Data? { stored }

    func save(_ data: Data) {
        stored = data
        saveCount += 1
    }
}

struct StubLoadHomeUseCase: LoadHomeUseCase {
    let result: Result<LoadedHome, Error>

    func execute() async throws -> LoadedHome {
        try result.get()
    }
}

@MainActor
final class SpyCoordinator: HomeCoordinating {
    private(set) var openedDeeplinks: [String] = []

    func open(deeplink: String) {
        openedDeeplinks.append(deeplink)
    }
}
