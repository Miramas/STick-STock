import SwiftUI

struct StockListView: View {
    @StateObject private var viewModel: StockListViewModel

    private let makeDetailViewModel: (Stock) -> StockDetailViewModel

    init(viewModel: StockListViewModel, makeDetailViewModel: @escaping (Stock) -> StockDetailViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.makeDetailViewModel = makeDetailViewModel
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.stocks.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = viewModel.errorMessage {
                    ContentUnavailableView(
                        "Failed to Load",
                        systemImage: "exclamationmark.triangle",
                        description: Text(error)
                    )
                } else {
                    List(viewModel.filteredStocks) { stock in
                        NavigationLink {
                            StockDetailView(viewModel: makeDetailViewModel(stock))
                        } label: {
                            StockRowView(stock: stock)
                        }
                    }
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "Symbol or name")
            .navigationTitle("Stocks")
            .task {
                await viewModel.autoRefresh()
            }
        }
    }
}
