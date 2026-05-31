import Testing
import Foundation
@testable import STik_STock

@Suite("Stock — init from MarketItem")
struct StockMarketItemMappingTests {
    private func item(
        symbol: String = "AAPL",
        shortName: String? = "Apple Inc.",
        previousClose: Double? = 210.0,
        closeValues: [Double?] = [212.45]
    ) -> MarketSummaryResponse.MarketItem {
        let closeJSON = closeValues.map { $0.map { "\($0)" } ?? "null" }.joined(separator: ",")
        let sparkJSON = previousClose.map { prev in
            #",\"spark":{"previousClose":\#(prev),"close":[\#(closeJSON)]}"#
        } ?? ""
        let json = """
        {"symbol":"\(symbol)","shortName":\(shortName.map { "\"\($0)\"" } ?? "null")\(sparkJSON)}
        """
        return try! JSONDecoder().decode(MarketSummaryResponse.MarketItem.self, from: Data(json.utf8))
    }

    @Test func usesLastCloseAsPrice() {
        let stock = Stock(from: item(closeValues: [211.0, 212.0, 213.55]))
        #expect(stock?.price == 213.55)
    }

    @Test func skipsNullsInCloseArray() {
        let stock = Stock(from: item(previousClose: 210.0, closeValues: [211.0, nil, 213.55]))
        #expect(stock?.price == 213.55)
    }

    @Test func computesChangeFromSpark() {
        let stock = Stock(from: item(previousClose: 210.0, closeValues: [212.45]))
        #expect(stock?.change == 2.45)
    }

    @Test func computesChangePercentFromSpark() {
        // (212.45 - 210.0) / 210.0 * 100 ≈ 1.1667%
        let stock = Stock(from: item(previousClose: 210.0, closeValues: [212.45]))
        #expect(abs((stock?.changePercent ?? 0) - 1.1667) < 0.001)
    }

    @Test func fallsBackToRegularMarketPriceWhenNoSpark() {
        let noSpark = MarketSummaryResponse.MarketItem(
            symbol: "AAPL", shortName: "Apple Inc.",
            regularMarketPrice: YFNumber(raw: 213.55),
            spark: nil
        )
        let stock = Stock(from: noSpark)
        #expect(stock?.price == 213.55)
        #expect(stock?.change == 0)
        #expect(stock?.changePercent == 0)
    }

    @Test func fallsBackToSymbolWhenNameMissing() {
        let stock = Stock(from: item(shortName: nil))
        #expect(stock?.shortName == "AAPL")
    }

    @Test func returnsNilWhenNoPriceAndNoSpark() {
        let noPrice = MarketSummaryResponse.MarketItem(
            symbol: "AAPL", shortName: nil,
            regularMarketPrice: nil,
            spark: nil
        )
        #expect(Stock(from: noPrice) == nil)
    }
}
