import Foundation
import HomeSDUIKit

/// Monta as dependências do app conforme os argumentos de inicialização.
/// Os testes de UI usam `-useBundledHome` para não depender da internet.
enum AppEnvironment {
    /// JSON servido direto do repositório: editar `Server/home.json` no GitHub muda a home do app.
    static let homeURL = URL(string: "https://raw.githubusercontent.com/lucasalves08/home-sdui-ios/main/Server/home.json")!

    static var homeService: HomeServicing {
        if ProcessInfo.processInfo.arguments.contains("-useBundledHome") {
            return BundledHomeService()
        }
        return RemoteHomeService(url: homeURL)
    }

    static var remoteConfig: RemoteConfigProviding {
        // Exemplo: rodar com `-disable promo-cashback` esconde o banner sem mudar o servidor.
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "-disable"), args.indices.contains(index + 1) else {
            return StaticRemoteConfig()
        }
        let ids = args[index + 1].split(separator: ",").map(String.init)
        return StaticRemoteConfig(disabledComponentIDs: Set(ids))
    }
}
