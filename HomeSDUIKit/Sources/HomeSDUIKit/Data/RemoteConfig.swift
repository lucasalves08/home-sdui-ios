import Foundation

/// Flags que permitem ligar e desligar partes da home sem publicar uma nova versão.
///
/// Em produção isto viria de um serviço como o Firebase Remote Config; aqui o
/// protocolo isola essa dependência e facilita os testes.
public protocol RemoteConfigProviding: Sendable {
    /// IDs de componentes que não devem aparecer.
    var disabledComponentIDs: Set<String> { get }
}

public struct StaticRemoteConfig: RemoteConfigProviding {
    public let disabledComponentIDs: Set<String>

    public init(disabledComponentIDs: Set<String> = []) {
        self.disabledComponentIDs = disabledComponentIDs
    }
}
