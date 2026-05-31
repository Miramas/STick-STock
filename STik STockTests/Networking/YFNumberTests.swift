import Testing
import Foundation
@testable import STik_STock

@Suite("YFNumber decoding")
struct YFNumberDecodingTests {
    private func decode(_ json: String) throws -> YFNumber {
        try JSONDecoder().decode(YFNumber.self, from: Data(json.utf8))
    }

    @Test func decodesObjectWithRaw() throws {
        let n = try decode(#"{"raw": 213.55, "fmt": "213.55"}"#)
        #expect(n.raw == 213.55)
    }

    @Test func decodesEmptyObjectAsNilRaw() throws {
        let n = try decode("{}")
        #expect(n.raw == nil)
    }

    @Test func decodesObjectWithNullRaw() throws {
        let n = try decode(#"{"raw": null}"#)
        #expect(n.raw == nil)
    }

    @Test func decodesPlainDouble() throws {
        let n = try decode("213.55")
        #expect(n.raw == 213.55)
    }

    @Test func decodesPlainInteger() throws {
        let n = try decode("42")
        #expect(n.raw == 42.0)
    }

    @Test func decodesNonNumericStringAsNilRaw() throws {
        let n = try decode(#""N/A""#)
        #expect(n.raw == nil)
    }
}
