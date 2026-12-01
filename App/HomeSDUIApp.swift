import HomeSDUIKit
import SwiftUI

@main
struct HomeSDUIApp: App {
    @StateObject private var coordinator: AppCoordinator
    @StateObject private var viewModel: HomeViewModel

    init() {
        let coordinator = AppCoordinator()
        let useCase = DefaultLoadHomeUseCase(
            service: AppEnvironment.homeService,
            cache: FileHomeCache(),
            remoteConfig: AppEnvironment.remoteConfig
        )
        _coordinator = StateObject(wrappedValue: coordinator)
        _viewModel = StateObject(wrappedValue: HomeViewModel(useCase: useCase, coordinator: coordinator))
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $coordinator.path) {
                HomeView(viewModel: viewModel)
                    .navigationTitle("Início")
                    .navigationBarTitleDisplayMode(.inline)
                    .navigationDestination(for: Route.self) { RouteDestinationView(route: $0) }
            }
        }
    }
}
