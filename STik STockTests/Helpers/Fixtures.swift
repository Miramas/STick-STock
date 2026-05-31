import Foundation
@testable import STik_STock

extension Stock {
    static func stub(
        id: String = "AAPL",
        symbol: String = "AAPL",
        shortName: String = "Apple Inc.",
        price: Double = 200.0,
        change: Double = 2.0,
        changePercent: Double = 1.0
    ) -> Stock {
        Stock(id: id, shortName: shortName, symbol: symbol,
              price: price, change: change, changePercent: changePercent)
    }
}

extension StockDetail {
    static func stub(symbol: String = "AAPL") -> StockDetail {
        StockDetail(
            id: symbol, symbol: symbol, shortName: "Apple Inc.",
            price: 200.0, change: 2.0, changePercent: 1.0,
            recommendations: [
                Stock(id: "MSFT", shortName: "Microsoft Corp.", symbol: "MSFT", price: 421.0, change: -1.0, changePercent: -0.24),
                Stock(id: "GOOGL", shortName: "Alphabet Inc.", symbol: "GOOGL", price: 178.0, change: 3.0, changePercent: 1.70),
            ]
        )
    }
}
