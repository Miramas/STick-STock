import Foundation

// Shared wrapper for all Yahoo Finance number fields.
// The API is inconsistent: fields can be {"raw": 213.55, "fmt": "..."}, {}, plain 213.55, or "N/A".
struct YFNumber: Decodable {
    let raw: Double?

    init(raw: Double? = nil) {
        self.raw = raw
    }

    init(from decoder: Decoder) throws {
        if let keyed = try? decoder.container(keyedBy: CodingKeys.self) {
            raw = try keyed.decodeIfPresent(Double.self, forKey: .raw)
        } else {
            let single = try decoder.singleValueContainer()
            if let d = try? single.decode(Double.self) {
                raw = d
            } else if let i = try? single.decode(Int.self) {
                raw = Double(i)
            } else {
                raw = nil
            }
        }
    }

    private enum CodingKeys: String, CodingKey { case raw }
}

// MARK: - market/v2/get-summary

struct MarketSummaryResponse: Decodable {
    let marketSummaryAndSparkResponse: Content

    struct Content: Decodable {
        let result: [MarketItem]
    }

    struct MarketItem: Decodable {
        let symbol: String
        let shortName: String?
        let regularMarketPrice: YFNumber?
        let spark: Spark?
    }

    struct Spark: Decodable {
        let previousClose: Double?
        private let closeValues: [Double?]?

        // Skips any null entries the API may insert for missing data points
        var lastClose: Double? { closeValues?.compactMap { $0 }.last }

        enum CodingKeys: String, CodingKey {
            case previousClose
            case closeValues = "close"
        }
    }
}

extension Stock {
    init?(from item: MarketSummaryResponse.MarketItem) {
        let lastClose = item.spark?.lastClose
        let prevClose = item.spark?.previousClose
        guard let price = lastClose ?? item.regularMarketPrice?.raw else { return nil }

        id = item.symbol
        symbol = item.symbol
        shortName = item.shortName ?? item.symbol
        self.price = price

        if let last = lastClose, let prev = prevClose, prev != 0 {
            change = last - prev
            changePercent = (last - prev) / prev * 100
        } else {
            change = 0
            changePercent = 0
        }
    }
}

// MARK: - stock/v2/get-recommendations

struct StockRecommendationsResponse: Decodable {
    let finance: Finance

    struct Finance: Decodable {
        let result: [Result]?
    }

    struct Result: Decodable {
        let quotes: [Quote]?
    }

    struct Quote: Decodable {
        let symbol: String
        let shortName: String?
        let regularMarketPrice: Double?
        let regularMarketChange: Double?
        let regularMarketChangePercent: Double?
    }
}

extension StockDetail {
    init(from stock: Stock) {
        id = stock.id
        symbol = stock.symbol
        shortName = stock.shortName
        price = stock.price
        change = stock.change
        changePercent = stock.changePercent
        recommendations = []
    }

    init(from response: StockRecommendationsResponse, stock: Stock) {
        id = stock.id
        symbol = stock.symbol
        shortName = stock.shortName
        price = stock.price
        change = stock.change
        changePercent = stock.changePercent
        recommendations = response.finance.result?.first?.quotes?.compactMap { quote in
            guard let price = quote.regularMarketPrice else { return nil }
            let change = quote.regularMarketChange ?? 0
            let changePercent: Double
            if let pct = quote.regularMarketChangePercent, pct != 0 {
                changePercent = pct
            } else {
                let prevPrice = price - change
                changePercent = prevPrice != 0 ? (change / prevPrice) * 100 : 0
            }
            return Stock(
                id: quote.symbol,
                shortName: quote.shortName ?? quote.symbol,
                symbol: quote.symbol,
                price: price,
                change: change,
                changePercent: changePercent
            )
        } ?? []
    }
}
