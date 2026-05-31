import Testing
import Foundation
@testable import STik_STock

@Suite("StockRepositoryImpl", .serialized)
struct StockRepositoryImplTests {
    private let session = MockURLProtocol.makeSession()
    private var repo: StockRepositoryImpl {
        StockRepositoryImpl(apiClient: YHFinanceAPIClient(session: session))
    }

    @Test func fetchStocksReturnsMappedStocks() async throws {
        MockURLProtocol.stub(data: marketSummaryData)
        let stocks = try await repo.fetchStocks()
        #expect(!stocks.isEmpty)
        #expect(stocks[0].symbol == "AAPL")
    }

    @Test func fetchStockDetailReturnsMappedDetail() async throws {
        MockURLProtocol.stub(data: stockRecommendationsData)
        let stock = Stock.stub(symbol: "AAPL", price: 213.55)
        let detail = try await repo.fetchStockDetail(for: stock)
        #expect(detail.symbol == "AAPL")
        #expect(detail.recommendations.count == 2)
    }
}

private let marketSummaryData = Data("""
{
    "marketSummaryAndSparkResponse": {
        "result": [{
            "symbol": "AAPL",
            "shortName": "Apple Inc.",
            "regularMarketPrice": {"raw": 213.55},
            "spark": {
                "previousClose": 211.10,
                "close": [211.50, 212.80, 213.55]
            }
        }]
    }
}
""".utf8)

private let stockRecommendationsData = Data("""
{
    "finance": {
        "result": [{
            "count": 2,
            "quotes": [
                {"symbol": "^IXIC", "shortName": "NASDAQ Composite", "regularMarketPrice": 26972.62, "regularMarketChange": 55.15, "regularMarketChangePercent": 0.20},
                {"symbol": "^DJI",  "shortName": "Dow Jones",        "regularMarketPrice": 42123.45, "regularMarketChange": -12.3, "regularMarketChangePercent": -0.03}
            ]
        }],
        "error": null
    }
}
""".utf8)
