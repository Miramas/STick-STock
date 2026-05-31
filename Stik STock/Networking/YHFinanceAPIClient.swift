import Foundation

final class YHFinanceAPIClient {
    nonisolated static var apiKey: String {
        Bundle.main.infoDictionary?["RapidAPIKey"] as? String ?? ""
    }

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchMarketSummary() async throws -> [Stock] {
        let response: MarketSummaryResponse = try await fetch(.marketSummary())
        return response.marketSummaryAndSparkResponse.result.compactMap(Stock.init)
    }

    func fetchStockDetail(for stock: Stock) async throws -> StockDetail {
        let response: StockRecommendationsResponse = try await fetch(.stockRecommendations(symbol: stock.symbol))
        return StockDetail(from: response, stock: stock)
    }

    private func fetch<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        guard let url = endpoint.url else { throw APIError.invalidURL }

        var request = URLRequest(url: url)
        request.setValue(Self.apiKey, forHTTPHeaderField: "x-rapidapi-key")
        request.setValue(APIEndpoint.host, forHTTPHeaderField: "x-rapidapi-host")

        let data: Data
        do {
            let (responseData, response) = try await session.data(for: request)
            if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                throw APIError.serverError(http.statusCode)
            }
            data = responseData
        } catch let e as APIError {
            throw e
        } catch {
            throw APIError.networkError(error)
        }

        guard !data.isEmpty else {
            throw APIError.emptyResponse
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch let e as DecodingError {
            throw APIError.decodingError(e)
        }
    }
}
