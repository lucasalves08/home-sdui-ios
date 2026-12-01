import Foundation

/// A home inteira, como o servidor a descreve.
public struct HomeScreen: Decodable, Equatable, Sendable {
    public let version: Int
    public let components: [Component]

    public init(version: Int, components: [Component]) {
        self.version = version
        self.components = components
    }

    public static func decode(from data: Data) throws -> HomeScreen {
        try JSONDecoder().decode(HomeScreen.self, from: data)
    }
}
