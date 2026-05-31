import Foundation

struct Stock: Identifiable, Codable, Hashable {
    let id: String
    let shortName: String
    let symbol: String
    let price: Double
    let change: Double
    let changePercent: Double
}
