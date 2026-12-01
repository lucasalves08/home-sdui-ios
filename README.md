# Home SDUI · iOS

[![CI](https://github.com/lucasalves08/home-sdui-ios/actions/workflows/ci.yml/badge.svg)](https://github.com/lucasalves08/home-sdui-ios/actions/workflows/ci.yml)

Home de um app de banco digital construída com **Server Driven UI**. O servidor envia um JSON dizendo *quais* blocos aparecem e *em que ordem* (saldo, atalhos, banners, carrosséis), e o app renderiza tudo com componentes nativos em SwiftUI.

Assim, o time de produto pode reorganizar a home, lançar um banner ou desligar uma seção **sem publicar uma nova versão na App Store**.

<p align="center">
  <img src="docs/home.png" width="300" alt="Home do app com saudação, saldo, atalhos, banner de cashback e carrossel de ofertas">
  <br><sub>Screenshot gerado automaticamente pelo CI num simulador iOS.</sub>
</p>

> 🇺🇸 *A digital-banking home screen built with Server Driven UI: the backend describes the layout as JSON and the app renders it natively with SwiftUI, with offline cache, remote feature flags and automated tests.*

## Experimente o SDUI

A home é lida de [`Server/home.json`](Server/home.json), servido direto deste repositório. Mude a ordem dos componentes, o texto do banner ou o saldo, faça commit e puxe para atualizar o app.

```json
{ "id": "promo-cashback", "type": "banner",
  "data": { "title": "Ganhe 5% de cashback", "subtitle": "…", "deeplink": "app://offer/cashback" } }
```

| Tipo | O que mostra |
|---|---|
| `header` | Saudação e avatar |
| `balance` | Saldo, com botão para esconder o valor |
| `shortcuts` | Atalhos (Pix, pagar, transferir, cartão) |
| `banner` | Destaque clicável |
| `carousel` | Lista horizontal de ofertas |

Tipos desconhecidos (ex.: `stories`) são **ignorados com segurança**: versões antigas do app não quebram quando o servidor evolui.

## Arquitetura

MVVM-C com camadas no estilo Clean Architecture, dentro de um Swift Package (`HomeSDUIKit`):

```
App (SwiftUI)              → monta as dependências, NavigationStack
└─ HomeSDUIKit (SPM)
   ├─ Presentation         → HomeView, ComponentViews, HomeViewModel (Combine)
   ├─ Navigation           → AppCoordinator + Route (deeplinks → telas)
   ├─ Domain               → LoadHomeUseCase (regras de rede, cache e flags)
   ├─ Data                 → RemoteHomeService (async/await), FileHomeCache, RemoteConfig
   └─ Models               → Component (enum com decoding polimórfico)
```

**Fluxo de carregamento**

1. Busca a home no servidor (`async/await`).
2. Se der certo, salva no cache. Um JSON inválido nunca sobrescreve um cache bom.
3. Se falhar, mostra a última home salva, com aviso de offline.
4. Remove componentes desconhecidos e os desligados por **Remote Config**.

**Decisões**

- **Navegação fora das views:** a view model só repassa o deeplink; o `AppCoordinator` decide o destino. Isso deixa a navegação testável.
- **Dependências por protocolo** (`HomeServicing`, `HomeCaching`, `RemoteConfigProviding`), trocadas por dublês nos testes.
- **Combine** persiste a preferência de esconder o saldo sempre que ela muda.
- **Acessibilidade:** labels e identifiers em todos os elementos interativos.

## Testes

Os testes seguem o formato **Dado / Quando / Então (BDD)**.

- **Unitários (XCTest):** decoding de cada componente, fallback para cache, Remote Config, view model e coordinator.
- **UI (XCUITest):** abrir o Pix pelo atalho, esconder o saldo e desligar um banner por Remote Config.

O CI roda tudo num simulador iOS a cada push e anexa um screenshot da home ao resultado.

## Como rodar

Requer Xcode 15+ e [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
brew install xcodegen
xcodegen generate
open HomeSDUI.xcodeproj
```

Só os testes do pacote: `cd HomeSDUIKit && swift test`.

Argumentos úteis no scheme: `-useBundledHome` (JSON local, sem internet) e `-disable promo-cashback` (simula uma flag de Remote Config).

## Próximos passos

- [ ] Cache em Core Data com histórico de versões da home
- [ ] Push notifications abrindo deeplinks pelo coordinator
- [ ] Integração com Firebase Remote Config
- [ ] Novos componentes: extrato resumido e cartões
- [ ] Execução dos testes em dispositivos reais via BrowserStack
