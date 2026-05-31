import SwiftUI
import Swinject

@main
struct STik_STockApp: App {
    private let container: Container = {
        let c = Container()
        AppAssembly().assemble(into: c)
        return c
    }()

    var body: some Scene {
        WindowGroup {
            StockListView(
                viewModel: container.resolve(StockListViewModel.self)!,
                makeDetailViewModel: { [container] stock in
                    container.resolve(StockDetailViewModel.self, argument: stock)!
                }
            )
        }
    }
}
