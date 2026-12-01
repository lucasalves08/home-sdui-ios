import Foundation

/// Um bloco da home descrito pelo servidor.
///
/// O servidor decide quais componentes aparecem e em que ordem. Tipos que o app
/// ainda não conhece viram `.unsupported` e são ignorados na renderização, assim
/// versões antigas do app continuam funcionando quando o servidor evolui.
public enum Component: Equatable, Identifiable, Sendable {
    case header(id: String, HeaderData)
    case balance(id: String, BalanceData)
    case shortcuts(id: String, ShortcutsData)
    case banner(id: String, BannerData)
    case carousel(id: String, CarouselData)
    case unsupported(id: String, type: String)

    public var id: String {
        switch self {
        case let .header(id, _), let .balance(id, _), let .shortcuts(id, _),
             let .banner(id, _), let .carousel(id, _), let .unsupported(id, _):
            return id
        }
    }

    public var isSupported: Bool {
        if case .unsupported = self { return false }
        return true
    }
}

// MARK: - Payloads

public struct HeaderData: Codable, Equatable, Sendable {
    public let greeting: String
    public let avatarInitials: String
}

public struct BalanceData: Codable, Equatable, Sendable {
    public let title: String
    public let amount: Decimal
    public let currency: String
}

public struct ShortcutsData: Codable, Equatable, Sendable {
    public let items: [Shortcut]

    public struct Shortcut: Codable, Equatable, Identifiable, Sendable {
        public let id: String
        public let title: String
        /// Nome de um SF Symbol.
        public let icon: String
        public let deeplink: String
    }
}

public struct BannerData: Codable, Equatable, Sendable {
    public let title: String
    public let subtitle: String
    public let deeplink: String
}

public struct CarouselData: Codable, Equatable, Sendable {
    public let title: String
    public let items: [Item]

    public struct Item: Codable, Equatable, Identifiable, Sendable {
        public let id: String
        public let title: String
        public let subtitle: String
        public let deeplink: String
    }
}

// MARK: - Decoding

extension Component: Decodable {
    private enum CodingKeys: String, CodingKey { case id, type, data }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let id = try container.decode(String.self, forKey: .id)
        let type = try container.decode(String.self, forKey: .type)

        switch type {
        case "header": self = .header(id: id, try container.decode(HeaderData.self, forKey: .data))
        case "balance": self = .balance(id: id, try container.decode(BalanceData.self, forKey: .data))
        case "shortcuts": self = .shortcuts(id: id, try container.decode(ShortcutsData.self, forKey: .data))
        case "banner": self = .banner(id: id, try container.decode(BannerData.self, forKey: .data))
        case "carousel": self = .carousel(id: id, try container.decode(CarouselData.self, forKey: .data))
        default: self = .unsupported(id: id, type: type)
        }
    }
}
