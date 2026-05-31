import Foundation

struct StockDetail: Identifiable, Codable {
    let id: String
    let symbol: String
    let shortName: String
    let price: Double
    let change: Double
    let changePercent: Double
    let recommendations: [Stock]
}
