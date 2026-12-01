import SwiftUI

/// Escolhe a view nativa de cada componente vindo do servidor.
struct ComponentView: View {
    let component: Component
    @ObservedObject var viewModel: HomeViewModel

    var body: some View {
        switch component {
        case let .header(_, data):
            HeaderView(data: data)
        case let .balance(_, data):
            BalanceView(data: data, isHidden: viewModel.isBalanceHidden, onToggle: viewModel.toggleBalanceVisibility)
        case let .shortcuts(_, data):
            ShortcutsView(data: data, onTap: viewModel.didTap(deeplink:))
        case let .banner(id, data):
            BannerView(data: data, onTap: viewModel.didTap(deeplink:))
                .accessibilityIdentifier("banner.\(id)")
        case let .carousel(_, data):
            CarouselView(data: data, onTap: viewModel.didTap(deeplink:))
        case .unsupported:
            EmptyView()
        }
    }
}

private extension View {
    func card() -> some View {
        padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.secondary.opacity(0.12)))
    }
}

struct HeaderView: View {
    let data: HeaderData

    var body: some View {
        HStack(spacing: 12) {
            Text(data.avatarInitials)
                .font(.headline)
                .frame(width: 44, height: 44)
                .background(Circle().fill(Color.accentColor.opacity(0.2)))
            Text(data.greeting).font(.title2.bold())
            Spacer()
        }
        .accessibilityElement(children: .combine)
    }
}

struct BalanceView: View {
    let data: BalanceData
    let isHidden: Bool
    let onToggle: @MainActor () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(data.title).font(.subheadline).foregroundStyle(.secondary)
                Spacer()
                Button(action: onToggle) {
                    Image(systemName: isHidden ? "eye.slash" : "eye")
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isHidden ? "Mostrar saldo" : "Esconder saldo")
                .accessibilityIdentifier("balance.toggle")
            }
            Text(isHidden ? "R$ ••••••" : formatted)
                .font(.title.bold())
                .monospacedDigit()
                .accessibilityIdentifier("balance.value")
        }
        .card()
    }

    private var formatted: String {
        data.amount.formatted(.currency(code: data.currency).locale(Locale(identifier: "pt_BR")))
    }
}

struct ShortcutsView: View {
    let data: ShortcutsData
    let onTap: @MainActor (String) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(data.items) { item in
                    Button { onTap(item.deeplink) } label: {
                        VStack(spacing: 8) {
                            Image(systemName: item.icon)
                                .font(.title3)
                                .frame(width: 56, height: 56)
                                .background(Circle().fill(Color.secondary.opacity(0.12)))
                            Text(item.title).font(.caption)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("shortcut.\(item.id)")
                }
            }
        }
    }
}

struct BannerView: View {
    let data: BannerData
    let onTap: @MainActor (String) -> Void

    var body: some View {
        Button { onTap(data.deeplink) } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(data.title).font(.headline)
                Text(data.subtitle).font(.subheadline).foregroundStyle(.secondary)
            }
            .card()
        }
        .buttonStyle(.plain)
    }
}

struct CarouselView: View {
    let data: CarouselData
    let onTap: @MainActor (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(data.title).font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(data.items) { item in
                        Button { onTap(item.deeplink) } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title).font(.subheadline.bold())
                                Text(item.subtitle).font(.caption).foregroundStyle(.secondary)
                            }
                            .frame(width: 180, alignment: .leading)
                            .card()
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

/// Telas de destino simples, só para demonstrar a navegação do coordinator.
public struct RouteDestinationView: View {
    let route: Route

    public init(route: Route) {
        self.route = route
    }

    public var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "hammer").font(.largeTitle)
            Text(title).font(.title2.bold())
            Text("Tela de exemplo aberta pelo coordinator.").foregroundStyle(.secondary)
        }
        .padding()
        .navigationTitle(title)
        .accessibilityIdentifier("route.\(title)")
    }

    private var title: String {
        switch route {
        case .pix: return "Pix"
        case .payBill: return "Pagar boleto"
        case .transfer: return "Transferir"
        case .card: return "Cartão"
        case let .offer(id): return "Oferta \(id)"
        }
    }
}
