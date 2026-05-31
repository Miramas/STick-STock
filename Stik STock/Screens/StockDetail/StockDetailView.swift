import SwiftUI

struct StockDetailView: View {
    @StateObject private var viewModel: StockDetailViewModel

    init(viewModel: StockDetailViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let detail = viewModel.detail {
                detailContent(detail)
            } else if let error = viewModel.errorMessage {
                ContentUnavailableView(
                    "Failed to Load",
                    systemImage: "exclamationmark.triangle",
                    description: Text(error)
                )
            }
        }
        .navigationTitle(viewModel.stock.symbol)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadDetail()
        }
    }

    @ViewBuilder
    private func detailContent(_ detail: StockDetail) -> some View {
        List {
            Section {
                priceCard(detail)
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)

            if detail.recommendations.isEmpty {
                Section("Related Stocks") {
                    Text("No recommendations available")
                        .foregroundStyle(.secondary)
                }
            } else {
                Section("Related Stocks") {
                    ForEach(detail.recommendations) { stock in
                        StockRowView(stock: stock)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    @ViewBuilder
    private func priceCard(_ detail: StockDetail) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(detail.shortName)
                .font(.headline)
                .foregroundStyle(.secondary)
            Text(detail.price, format: .currency(code: "USD"))
                .font(.largeTitle)
                .fontWeight(.bold)
            Text(StockDetailFormatter.formatChange(detail.change, percent: detail.changePercent))
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(detail.changePercent >= 0 ? Color.green : Color.red)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
    }

}
