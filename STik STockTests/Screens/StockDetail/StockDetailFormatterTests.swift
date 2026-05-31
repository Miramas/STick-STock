import Testing
@testable import STik_STock

@Suite("StockDetailFormatter — formatChange")
struct StockDetailFormatterTests {
    @Test func formatsPositiveChange() {
        #expect(StockDetailFormatter.formatChange(2.45, percent: 1.16) == "+2.45 (+1.16%)")
    }

    @Test func formatsNegativeChange() {
        #expect(StockDetailFormatter.formatChange(-1.20, percent: -0.28) == "-1.20 (-0.28%)")
    }

    @Test func formatsZeroChange() {
        #expect(StockDetailFormatter.formatChange(0, percent: 0) == "+0.00 (+0.00%)")
    }
}
