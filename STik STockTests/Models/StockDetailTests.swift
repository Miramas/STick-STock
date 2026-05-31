import Testing
@testable import STik_STock

@Suite("StockDetail — init from StockRecommendationsResponse")
struct StockDetailResponseMappingTests {
    private func response(quotes: [(symbol: String, shortName: String, price: Double, change: Double, changePercent: Double)] = [
        ("MSFT", "Microsoft Corp.", 421.0, -1.0, -0.24),
        ("GOOGL", "Alphabet Inc.", 178.0, 3.0, 1.70),
    ]) -> StockRecommendationsResponse {
        StockRecommendationsResponse(
            finance: StockRecommendationsResponse.Finance(
                result: [StockRecommendationsResponse.Result(
                    quotes: quotes.map {
                        StockRecommendationsResponse.Quote(
                            symbol: $0.symbol,
                            shortName: $0.shortName,
                            regularMarketPrice: $0.price,
                            regularMarketChange: $0.change,
                            regularMarketChangePercent: $0.changePercent
                        )
                    }
                )]
            )
        )
    }

    @Test func mapsQuotesAsRecommendations() {
        let stock = Stock.stub(symbol: "AAPL")
        let detail = StockDetail(from: response(), stock: stock)
        #expect(detail.recommendations.count == 2)
        #expect(detail.recommendations[0].symbol == "MSFT")
        #expect(detail.recommendations[0].price == 421.0)
        #expect(detail.recommendations[1].symbol == "GOOGL")
    }

    @Test func carriesPriceFromStock() {
        let stock = Stock.stub(symbol: "AAPL", price: 213.55, change: 2.45, changePercent: 1.16)
        let detail = StockDetail(from: response(), stock: stock)
        #expect(detail.price == 213.55)
        #expect(detail.change == 2.45)
        #expect(detail.changePercent == 1.16)
    }

    @Test func emptyRecommendationsWhenResultNil() {
        let empty = StockRecommendationsResponse(
            finance: StockRecommendationsResponse.Finance(result: nil)
        )
        let detail = StockDetail(from: empty, stock: .stub())
        #expect(detail.recommendations.isEmpty)
    }

    @Test func emptyRecommendationsWhenQuotesNil() {
        let noQuotes = StockRecommendationsResponse(
            finance: StockRecommendationsResponse.Finance(
                result: [StockRecommendationsResponse.Result(quotes: nil)]
            )
        )
        let detail = StockDetail(from: noQuotes, stock: .stub())
        #expect(detail.recommendations.isEmpty)
    }

    @Test func filtersQuotesMissingPrice() {
        let partialResponse = StockRecommendationsResponse(
            finance: StockRecommendationsResponse.Finance(result: [
                StockRecommendationsResponse.Result(quotes: [
                    StockRecommendationsResponse.Quote(symbol: "MSFT", shortName: "Microsoft", regularMarketPrice: nil, regularMarketChange: 0, regularMarketChangePercent: 0),
                    StockRecommendationsResponse.Quote(symbol: "GOOGL", shortName: "Alphabet", regularMarketPrice: 178.0, regularMarketChange: 3.0, regularMarketChangePercent: 1.7)
                ])
            ])
        )
        let detail = StockDetail(from: partialResponse, stock: .stub())
        #expect(detail.recommendations.count == 1)
        #expect(detail.recommendations[0].symbol == "GOOGL")
    }
}

@Suite("StockDetail — init from Stock fallback")
struct StockDetailFallbackTests {
    @Test func copiesStockFields() {
        let stock = Stock.stub(id: "TSLA", symbol: "TSLA", shortName: "Tesla Inc.", price: 248.50, change: 7.80, changePercent: 3.24)
        let d = StockDetail(from: stock)
        #expect(d.id == "TSLA")
        #expect(d.symbol == "TSLA")
        #expect(d.shortName == "Tesla Inc.")
        #expect(d.price == 248.50)
        #expect(d.change == 7.80)
        #expect(d.changePercent == 3.24)
    }

    @Test func recommendationsAreEmpty() {
        let d = StockDetail(from: .stub())
        #expect(d.recommendations.isEmpty)
    }
}
