import Foundation

/// Guarda a última home válida para o app abrir mesmo sem internet.
public protocol HomeCaching: Sendable {
    func load() -> Data?
    func save(_ data: Data)
}

/// Cache simples em arquivo, na pasta de caches do sistema.
public struct FileHomeCache: HomeCaching {
    private let fileURL: URL

    public init(fileName: String = "home-cache.json", directory: URL? = nil) {
        let base = directory ?? FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        self.fileURL = base.appendingPathComponent(fileName)
    }

    public func load() -> Data? {
        try? Data(contentsOf: fileURL)
    }

    public func save(_ data: Data) {
        try? data.write(to: fileURL, options: .atomic)
    }
}
