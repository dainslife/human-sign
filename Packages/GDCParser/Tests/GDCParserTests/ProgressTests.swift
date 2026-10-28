import XCTest
@testable import GDCParser

final class ProgressTests: XCTestCase {
    func testStandardBand() {
        let p = progress(total: 400_000, target: 1_300_000)
        XCTAssertEqual(p.ratio, 0.3077, accuracy: 0.001)
        XCTAssertEqual(p.fractionText, "0.31")
    }

    func testFull() {
        XCTAssertEqual(progress(total: 1_300_000, target: 1_300_000).fractionText, "1")
        XCTAssertEqual(progress(total: 2_000_000, target: 1_300_000).ratio, 1.0)
    }

    func testGuards() {
        XCTAssertEqual(progress(total: 0, target: 1_300_000).ratio, 0)
        XCTAssertEqual(progress(total: 0, target: 1_300_000).fractionText, "0")
        XCTAssertEqual(progress(total: 100, target: 0).ratio, 0)
    }
}
