import SwiftUI

struct StockRowView: View {
    let stock: Stock

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(stock.symbol)
                    .font(.headline)
                Text(stock.shortName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(stock.price, format: .currency(code: "USD"))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(String(format: "%+.2f%%", stock.changePercent))
                    .font(.caption)
                    .foregroundStyle(stock.changePercent >= 0 ? Color.green : Color.red)
            }
        }
        .padding(.vertical, 4)
    }
}
