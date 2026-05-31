import Testing
import Foundation
@testable import STik_STock

@Suite("APIError")
struct APIErrorTests {
    @Test func invalidURLDescription() {
        #expect(APIError.invalidURL.localizedDescription == "Invalid URL")
    }

    @Test func serverErrorDescription() {
        #expect(APIError.serverError(404).localizedDescription == "Server error 404")
    }

    @Test func emptyResponseDescription() {
        #expect(APIError.emptyResponse.localizedDescription == "No detail available for this symbol")
    }

    @Test func decodingErrorDescription() {
        let underlying = NSError(domain: "test", code: 0, userInfo: [NSLocalizedDescriptionKey: "bad data"])
        let desc = APIError.decodingError(underlying).localizedDescription
        #expect(desc.contains("Decoding failed") == true)
    }
}
