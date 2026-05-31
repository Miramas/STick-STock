import Testing
@testable import STik_STock

@Suite("StockDetailViewModel")
@MainActor
struct StockDetailViewModelTests {
    @Test func initialStateIsLoading() {
        let v = StockDetailViewModel(stock: .stub(), repository: MockStockRepository())
        #expect(v.isLoading == true)
        #expect(v.detail == nil)
        #expect(v.errorMessage == nil)
    }

    @Test func loadDetailSetsDetail() async {
        let repo = MockStockRepository()
        repo.detailResult = .success(.stub(symbol: "AAPL"))
        let v = StockDetailViewModel(stock: .stub(), repository: repo)
        await v.loadDetail()
        #expect(v.detail?.symbol == "AAPL")
        #expect(v.detail?.price == 200.0)
    }

    @Test func loadDetailPassesFullStockToRepository() async {
        let repo = MockStockRepository()
        repo.detailResult = .success(.stub(symbol: "TSLA"))
        let stock = Stock.stub(symbol: "TSLA")
        let v = StockDetailViewModel(stock: stock, repository: repo)
        await v.loadDetail()
        #expect(repo.lastDetailStock?.symbol == "TSLA")
    }

    @Test func loadDetailFallsBackToStockOnError() async {
        let repo = MockStockRepository()
        repo.detailResult = .failure(APIError.emptyResponse)
        let v = StockDetailViewModel(
            stock: .stub(symbol: "AAPL", price: 200.0, changePercent: 1.0),
            repository: repo
        )
        await v.loadDetail()
        #expect(v.detail?.symbol == "AAPL")
        #expect(v.detail?.price == 200.0)
        #expect(v.detail?.recommendations.isEmpty == true)
        #expect(v.errorMessage == nil)
    }

    @Test func isLoadingFalseAfterLoad() async {
        let repo = MockStockRepository()
        repo.detailResult = .success(.stub())
        let v = StockDetailViewModel(stock: .stub(), repository: repo)
        await v.loadDetail()
        #expect(v.isLoading == false)
    }

    @Test func isLoadingFalseAfterFallback() async {
        let repo = MockStockRepository()
        repo.detailResult = .failure(APIError.emptyResponse)
        let v = StockDetailViewModel(stock: .stub(), repository: repo)
        await v.loadDetail()
        #expect(v.isLoading == false)
    }
}
