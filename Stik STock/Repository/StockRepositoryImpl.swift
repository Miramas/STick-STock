import Foundation

final class StockRepositoryImpl: StockRepository {
    private let apiClient: YHFinanceAPIClient

    init(apiClient: YHFinanceAPIClient) {
        self.apiClient = apiClient
    }

    func fetchStocks() async throws -> [Stock] {
        try await apiClient.fetchMarketSummary()
    }

    func fetchStockDetail(for stock: Stock) async throws -> StockDetail {
        try await apiClient.fetchStockDetail(for: stock)
    }
}
