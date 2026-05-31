import Foundation

protocol StockRepository {
    func fetchStocks() async throws -> [Stock]
    func fetchStockDetail(for stock: Stock) async throws -> StockDetail
}
