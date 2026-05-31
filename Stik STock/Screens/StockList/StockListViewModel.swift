import Combine
import Foundation

@MainActor
final class StockListViewModel: ObservableObject {
    @Published private(set) var stocks: [Stock] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published var searchText = ""

    var filteredStocks: [Stock] {
        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else { return stocks }
        return stocks.filter {
            $0.symbol.localizedCaseInsensitiveContains(searchText) ||
            $0.shortName.localizedCaseInsensitiveContains(searchText)
        }
    }

    private let repository: StockRepository

    init(repository: StockRepository) {
        self.repository = repository
    }

    func loadStocks() async {
        isLoading = true
        defer { isLoading = false }
        do {
            stocks = try await repository.fetchStocks()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func autoRefresh() async {
        do {
            while true {
                await loadStocks()
                try await Task.sleep(for: .seconds(8))
            }
        } catch {
            // task cancelled on view disappear
        }
    }
}
