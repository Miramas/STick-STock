import Testing
import Foundation
@testable import STik_STock

@Suite("YHFinanceAPIClient", .serialized)
struct YHFinanceAPIClientTests {
    private let session = MockURLProtocol.makeSession()
    private var client: YHFinanceAPIClient { YHFinanceAPIClient(session: session) }

    // MARK: - fetchMarketSummary

    @Test func fetchMarketSummaryReturnsMappedStocks() async throws {
        MockURLProtocol.stub(data: marketSummaryData)
        let stocks = try await client.fetchMarketSummary()
        #expect(stocks.count == 1)
        #expect(stocks[0].symbol == "AAPL")
        #expect(stocks[0].price == 213.55)          // close.last
        #expect(abs(stocks[0].changePercent - 1.16) < 0.01) // (213.55-211.10)/211.10*100
    }

    @Test func fetchMarketSummaryFiltersItemsMissingPrice() async throws {
        MockURLProtocol.stub(data: marketSummaryMissingPriceData)
        let stocks = try await client.fetchMarketSummary()
        #expect(stocks.isEmpty)
    }

    @Test func fetchMarketSummarySetsCorrectHeaders() async throws {
        var captured: URLRequest?
        MockURLProtocol.requestHandler = { req in
            captured = req
            return (HTTPURLResponse(url: req.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!, marketSummaryData)
        }
        _ = try await client.fetchMarketSummary()
        #expect(captured?.value(forHTTPHeaderField: "x-rapidapi-key") == YHFinanceAPIClient.apiKey)
        #expect(captured?.value(forHTTPHeaderField: "x-rapidapi-host") == APIEndpoint.host)
    }

    // MARK: - fetchStockDetail

    @Test func fetchStockDetailReturnsMappedRecommendations() async throws {
        MockURLProtocol.stub(data: stockRecommendationsData)
        let stock = Stock.stub(symbol: "^GSPC", price: 7563.63, change: 16.43, changePercent: 0.22)
        let detail = try await client.fetchStockDetail(for: stock)
        #expect(detail.symbol == "^GSPC")
        #expect(detail.price == 7563.63)
        #expect(detail.recommendations.count == 2)
        #expect(detail.recommendations[0].symbol == "^IXIC")
    }

    @Test func fetchStockDetailCarriesPriceFromStock() async throws {
        MockURLProtocol.stub(data: stockRecommendationsData)
        let stock = Stock.stub(symbol: "AAPL", price: 213.55, change: 2.45, changePercent: 1.16)
        let detail = try await client.fetchStockDetail(for: stock)
        #expect(detail.price == stock.price)
        #expect(detail.change == stock.change)
        #expect(detail.changePercent == stock.changePercent)
    }

    @Test func fetchStockDetailThrowsEmptyResponseForEmptyBody() async {
        MockURLProtocol.stub(data: Data())
        var caught: APIError?
        do { _ = try await client.fetchStockDetail(for: .stub()) }
        catch let e as APIError { caught = e }
        catch {}
        #expect(caught == .emptyResponse)
    }

    @Test func fetchStockDetailThrowsServerErrorOnNon200() async {
        MockURLProtocol.stub(status: 429, data: Data("rate limited".utf8))
        var caught: APIError?
        do { _ = try await client.fetchStockDetail(for: .stub()) }
        catch let e as APIError { caught = e }
        catch {}
        #expect(caught == .serverError(429))
    }

    @Test func fetchStockDetailThrowsDecodingErrorForInvalidJSON() async {
        MockURLProtocol.stub(data: Data("not json".utf8))
        var caught: APIError?
        do { _ = try await client.fetchStockDetail(for: .stub()) }
        catch let e as APIError { caught = e }
        catch {}
        if case .decodingError = caught { } else { #expect(Bool(false), "expected .decodingError") }
    }

    @Test func fetchStockDetailThrowsNetworkErrorOnConnectionFailure() async {
        MockURLProtocol.requestHandler = { _ in throw URLError(.notConnectedToInternet) }
        var caught: APIError?
        do { _ = try await client.fetchStockDetail(for: .stub()) }
        catch let e as APIError { caught = e }
        catch {}
        if case .networkError = caught { } else { #expect(Bool(false), "expected .networkError") }
    }
}

// MARK: - JSON fixtures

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

private let marketSummaryMissingPriceData = Data("""
{
    "marketSummaryAndSparkResponse": {
        "result": [{
            "symbol": "AAPL",
            "shortName": "Apple Inc.",
            "regularMarketPrice": null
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
