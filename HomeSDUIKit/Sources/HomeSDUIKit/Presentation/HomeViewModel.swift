import Combine
import Foundation

@MainActor
public final class HomeViewModel: ObservableObject {
    public enum State: Equatable {
        case loading
        case loaded([Component], source: HomeSource)
        case failed(message: String)
    }

    @Published public private(set) var state: State = .loading
    /// Esconde o saldo. A preferência é salva com Combine sempre que muda.
    @Published public var isBalanceHidden: Bool

    private let useCase: LoadHomeUseCase
    private weak var coordinator: HomeCoordinating?
    private var cancellables = Set<AnyCancellable>()

    static let balanceHiddenKey = "home.isBalanceHidden"

    public init(
        useCase: LoadHomeUseCase,
        coordinator: HomeCoordinating?,
        defaults: UserDefaults = .standard
    ) {
        self.useCase = useCase
        self.coordinator = coordinator
        self.isBalanceHidden = defaults.bool(forKey: Self.balanceHiddenKey)

        $isBalanceHidden
            .dropFirst()
            .removeDuplicates()
            .sink { defaults.set($0, forKey: Self.balanceHiddenKey) }
            .store(in: &cancellables)
    }

    public func load() async {
        if case .loaded = state {} else { state = .loading }
        do {
            let home = try await useCase.execute()
            state = .loaded(home.components, source: home.source)
        } catch {
            state = .failed(message: "Não foi possível carregar sua home. Verifique a conexão e tente de novo.")
        }
    }

    public func toggleBalanceVisibility() {
        isBalanceHidden.toggle()
    }

    public func didTap(deeplink: String) {
        coordinator?.open(deeplink: deeplink)
    }
}
