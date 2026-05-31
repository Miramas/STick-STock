import Testing
import Foundation
@testable import STik_STock

@Suite("StockListViewModel — filteredStocks")
@MainActor
struct StockListViewModelFilterTests {
    private func vm(with stocks: [Stock]) async -> StockListViewModel {
        let repo = MockStockRepository()
        repo.stocksResult = .success(stocks)
        let v = StockListViewModel(repository: repo)
        await v.loadStocks()
        return v
    }

    @Test func emptyQueryReturnsAll() async {
        let v = await vm(with: [.stub(symbol: "AAPL"), .stub(symbol: "MSFT")])
        v.searchText = ""
        #expect(v.filteredStocks.count == 2)
    }

    @Test func whitespaceQueryReturnsAll() async {
        let v = await vm(with: [.stub(symbol: "AAPL"), .stub(symbol: "MSFT")])
        v.searchText = "   "
        #expect(v.filteredStocks.count == 2)
    }

    @Test func matchesBySymbolCaseInsensitive() async {
        let v = await vm(with: [.stub(symbol: "AAPL"), .stub(symbol: "MSFT")])
        v.searchText = "aap"
        #expect(v.filteredStocks.map(\.symbol) == ["AAPL"])
    }

    @Test func matchesByName() async {
        let v = await vm(with: [
            .stub(symbol: "AAPL", shortName: "Apple Inc."),
            .stub(symbol: "MSFT", shortName: "Microsoft Corp."),
        ])
        v.searchText = "micro"
        #expect(v.filteredStocks.map(\.symbol) == ["MSFT"])
    }

    @Test func nameCaseInsensitive() async {
        let v = await vm(with: [.stub(symbol: "AAPL", shortName: "Apple Inc.")])
        v.searchText = "APPLE"
        #expect(v.filteredStocks.count == 1)
    }

    @Test func noMatchReturnsEmpty() async {
        let v = await vm(with: [.stub(symbol: "AAPL"), .stub(symbol: "MSFT")])
        v.searchText = "xyz"
        #expect(v.filteredStocks.isEmpty)
    }
}

@Suite("StockListViewModel — loading")
@MainActor
struct StockListViewModelLoadTests {
    @Test func loadStocksPopulatesStocks() async {
        let repo = MockStockRepository()
        repo.stocksResult = .success([.stub(symbol: "AAPL"), .stub(symbol: "MSFT")])
        let v = StockListViewModel(repository: repo)
        await v.loadStocks()
        #expect(v.stocks.count == 2)
        #expect(v.stocks[0].symbol == "AAPL")
        #expect(v.stocks[1].symbol == "MSFT")
    }

    @Test func loadStocksClearsErrorOnSuccess() async {
        let repo = MockStockRepository()
        repo.stocksResult = .success([.stub()])
        let v = StockListViewModel(repository: repo)
        await v.loadStocks()
        #expect(v.errorMessage == nil)
    }

    @Test func loadStocksSetsErrorOnFailure() async {
        let repo = MockStockRepository()
        repo.stocksResult = .failure(URLError(.notConnectedToInternet))
        let v = StockListViewModel(repository: repo)
        await v.loadStocks()
        #expect(v.errorMessage != nil)
    }

    @Test func loadStocksPreservesExistingDataOnFailure() async {
        let repo = MockStockRepository()
        repo.stocksResult = .success([.stub(symbol: "AAPL")])
        let v = StockListViewModel(repository: repo)
        await v.loadStocks()
        repo.stocksResult = .failure(URLError(.notConnectedToInternet))
        await v.loadStocks()
        #expect(v.stocks.count == 1)
    }

    @Test func isLoadingFalseAfterSuccess() async {
        let repo = MockStockRepository()
        repo.stocksResult = .success([])
        let v = StockListViewModel(repository: repo)
        await v.loadStocks()
        #expect(v.isLoading == false)
    }

    @Test func isLoadingFalseAfterFailure() async {
        let repo = MockStockRepository()
        repo.stocksResult = .failure(URLError(.badURL))
        let v = StockListViewModel(repository: repo)
        await v.loadStocks()
        #expect(v.isLoading == false)
    }
}
