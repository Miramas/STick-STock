import Testing
import Foundation
@testable import STik_STock

@Suite("APIEndpoint")
struct APIEndpointTests {
    @Test func marketSummaryUsesCorrectHost() {
        #expect(APIEndpoint.marketSummary().url?.host == "yh-finance.p.rapidapi.com")
    }

    @Test func marketSummaryUsesCorrectPath() {
        #expect(APIEndpoint.marketSummary().url?.path == "/market/v2/get-summary")
    }

    @Test func marketSummaryDefaultsToUSRegion() {
        #expect(APIEndpoint.marketSummary().url?.query?.contains("region=US") == true)
    }

    @Test func marketSummaryUsesCustomRegion() {
        #expect(APIEndpoint.marketSummary(region: "GB").url?.query?.contains("region=GB") == true)
    }

    @Test func stockRecommendationsUsesCorrectPath() {
        #expect(APIEndpoint.stockRecommendations(symbol: "AAPL").url?.path == "/stock/v2/get-recommendations")
    }

    @Test func stockRecommendationsIncludesSymbol() {
        #expect(APIEndpoint.stockRecommendations(symbol: "AAPL").url?.query?.contains("symbol=AAPL") == true)
    }

    @Test func stockRecommendationsURLIsNotNil() {
        #expect(APIEndpoint.stockRecommendations(symbol: "^GSPC").url != nil)
    }
}
