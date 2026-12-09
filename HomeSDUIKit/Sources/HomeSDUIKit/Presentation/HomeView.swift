import SwiftUI

public struct HomeView: View {
    @ObservedObject private var viewModel: HomeViewModel

    public init(viewModel: HomeViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        content
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("home.loading")

        case let .failed(message):
            VStack(spacing: 16) {
                Image(systemName: "wifi.exclamationmark").font(.largeTitle)
                Text(message).multilineTextAlignment(.center)
                Button("Tentar novamente") { Task { await viewModel.load() } }
                    .buttonStyle(.borderedProminent)
            }
            .padding(32)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .accessibilityIdentifier("home.error")

        case let .loaded(components, source):
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if source == .cache {
                        OfflineNotice()
                    }
                    ForEach(components) { component in
                        ComponentView(component: component, viewModel: viewModel)
                    }
                }
                .padding(HomeLayout.margin)
            }
            .refreshable { await viewModel.load() }
            .accessibilityIdentifier("home.list")
        }
    }
}

private struct OfflineNotice: View {
    var body: some View {
        Label("Você está offline. Mostrando a última versão salva.", systemImage: "icloud.slash")
            .font(.footnote)
            .foregroundStyle(.secondary)
            .accessibilityIdentifier("home.offline")
    }
}
