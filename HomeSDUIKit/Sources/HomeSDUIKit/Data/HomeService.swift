import Foundation

/// Busca a descrição da home. Retorna os bytes crus para que a camada de cache
/// guarde exatamente o que veio do servidor.
public protocol HomeServicing: Sendable {
    func fetchHome() async throws -> Data
}

public enum HomeServiceError: Error, Equatable {
    case badStatus(Int)
    case missingResource
}

/// Busca a home via HTTP com async/await.
public struct RemoteHomeService: HomeServicing {
    private let url: URL
    private let session: URLSession

    public init(url: URL, session: URLSession = .shared) {
        self.url = url
        self.session = session
    }

    public func fetchHome() async throws -> Data {
        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.timeoutInterval = 10
        let (data, response) = try await session.data(for: request)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw HomeServiceError.badStatus(http.statusCode)
        }
        return data
    }
}

/// Lê a home de um JSON embutido no pacote. Útil como fallback e em previews.
public struct BundledHomeService: HomeServicing {
    private let resource: String

    public init(resource: String = "home") {
        self.resource = resource
    }

    public func fetchHome() async throws -> Data {
        guard let url = Bundle.module.url(forResource: resource, withExtension: "json") else {
            throw HomeServiceError.missingResource
        }
        return try Data(contentsOf: url)
    }
}
