import Foundation

/// Destinos que a home pode abrir.
public enum Route: Hashable, Sendable {
    case pix
    case payBill
    case transfer
    case card
    case offer(id: String)

    /// Converte um deeplink vindo do servidor (ex.: `app://offer/cashback`) em rota.
    /// Retorna `nil` para links desconhecidos, que o app ignora com segurança.
    public init?(deeplink: String) {
        guard let url = URL(string: deeplink), url.scheme == "app", let host = url.host else { return nil }
        switch host {
        case "pix": self = .pix
        case "boleto": self = .payBill
        case "transfer": self = .transfer
        case "card": self = .card
        case "offer":
            let id = url.pathComponents.dropFirst().first ?? ""
            guard !id.isEmpty else { return nil }
            self = .offer(id: id)
        default: return nil
        }
    }
}

/// Quem sabe navegar. A view model só avisa a intenção; o coordinator decide o destino.
@MainActor
public protocol HomeCoordinating: AnyObject {
    func open(deeplink: String)
}

/// Coordinator da camada MVVM-C: concentra a navegação fora das views.
@MainActor
public final class AppCoordinator: ObservableObject, HomeCoordinating {
    @Published public var path: [Route] = []

    public init() {}

    public func open(deeplink: String) {
        guard let route = Route(deeplink: deeplink) else { return }
        path.append(route)
    }

    public func popToRoot() {
        path.removeAll()
    }
}
