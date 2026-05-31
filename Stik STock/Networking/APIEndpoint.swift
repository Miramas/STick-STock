import Foundation

enum APIEndpoint {
    static let host = "yh-finance.p.rapidapi.com"

    case marketSummary(region: String = "US")
    case stockRecommendations(symbol: String)

    var url: URL? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = Self.host
        switch self {
        case .marketSummary(let region):
            components.path = "/market/v2/get-summary"
            components.queryItems = [URLQueryItem(name: "region", value: region)]
        case .stockRecommendations(let symbol):
            components.path = "/stock/v2/get-recommendations"
            components.queryItems = [URLQueryItem(name: "symbol", value: symbol)]
        }
        return components.url
    }
}
