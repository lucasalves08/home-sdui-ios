import Foundation

/// De onde veio a home exibida.
public enum HomeSource: Equatable, Sendable {
    case network
    case cache
}

public struct LoadedHome: Equatable, Sendable {
    public let components: [Component]
    public let source: HomeSource
}

public protocol LoadHomeUseCase: Sendable {
    func execute() async throws -> LoadedHome
}

/// Regra de negócio da home:
/// 1. tenta o servidor e, se der certo, atualiza o cache;
/// 2. se o servidor falhar, usa o último cache válido;
/// 3. remove componentes desconhecidos e os desligados por Remote Config.
public struct DefaultLoadHomeUseCase: LoadHomeUseCase {
    private let service: HomeServicing
    private let cache: HomeCaching
    private let remoteConfig: RemoteConfigProviding

    public init(service: HomeServicing, cache: HomeCaching, remoteConfig: RemoteConfigProviding) {
        self.service = service
        self.cache = cache
        self.remoteConfig = remoteConfig
    }

    public func execute() async throws -> LoadedHome {
        do {
            let data = try await service.fetchHome()
            let screen = try HomeScreen.decode(from: data)
            cache.save(data)
            return LoadedHome(components: filter(screen.components), source: .network)
        } catch {
            guard let cached = cache.load(), let screen = try? HomeScreen.decode(from: cached) else {
                throw error
            }
            return LoadedHome(components: filter(screen.components), source: .cache)
        }
    }

    private func filter(_ components: [Component]) -> [Component] {
        components.filter { $0.isSupported && !remoteConfig.disabledComponentIDs.contains($0.id) }
    }
}
