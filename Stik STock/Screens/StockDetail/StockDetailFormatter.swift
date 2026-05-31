import Foundation

enum StockDetailFormatter {
    static func formatChange(_ change: Double, percent: Double) -> String {
        String(format: "%+.2f (%+.2f%%)", change, percent)
    }
}
