import Foundation
@testable import STik_STock

@MainActor
final class MockStockRepository: StockRepository {
    var stocksResult: Result<[Stock], Error> = .success([])
    var detailResult: Result<StockDetail, Error> = .success(.stub())
    private(set) var lastDetailStock: Stock?

    func fetchStocks() async throws -> [Stock] {
        try stocksResult.get()
    }

    func fetchStockDetail(for stock: Stock) async throws -> StockDetail {
        lastDetailStock = stock
        return try detailResult.get()
    }
}
