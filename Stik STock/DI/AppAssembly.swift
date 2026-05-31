import Swinject

final class AppAssembly {
    func assemble(into container: Container) {
        container.register(YHFinanceAPIClient.self) { _ in
            YHFinanceAPIClient()
        }.inObjectScope(.container)

        container.register(StockRepository.self) { r in
            StockRepositoryImpl(apiClient: r.resolve(YHFinanceAPIClient.self)!)
        }.inObjectScope(.container)

        container.register(StockListViewModel.self) { r in
            StockListViewModel(repository: r.resolve(StockRepository.self)!)
        }

        container.register(StockDetailViewModel.self) { (r: Resolver, stock: Stock) in
            StockDetailViewModel(stock: stock, repository: r.resolve(StockRepository.self)!)
        }
    }
}
