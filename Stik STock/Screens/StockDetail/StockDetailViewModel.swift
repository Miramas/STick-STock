import Combine
import Foundation

@MainActor
final class StockDetailViewModel: ObservableObject {
    @Published private(set) var detail: StockDetail?
    @Published private(set) var isLoading = true
    @Published private(set) var errorMessage: String?

    let stock: Stock
    private let repository: StockRepository

    init(stock: Stock, repository: StockRepository) {
        self.stock = stock
        self.repository = repository
    }

    func loadDetail() async {
        isLoading = true
        defer { isLoading = false }
        do {
            detail = try await repository.fetchStockDetail(for: stock)
        } catch {
            // API returns no data for indices/commodities/forex — fall back to list data
            detail = StockDetail(from: stock)
        }
    }
}
