import XCTest
@testable import SessionCore

final class SessionTests: XCTestCase {
    private let t0 = Date(timeIntervalSince1970: 1_000_000)
    private func at(_ minutes: Double) -> Date { t0.addingTimeInterval(minutes * 60) }

    func testCountsWhileOpen() {
        var s = Session()
        s.open(at: at(0))
        XCTAssertEqual(s.elapsed(at: at(5)), 300)
    }

    func testShortBreakContinuesWithoutCountingTheBreak() {
        var s = Session()
        s.open(at: at(0))
        s.close(at: at(5))
        s.open(at: at(14))
        XCTAssertEqual(s.elapsed(at: at(15)), 360)
    }

    func testTenMinuteBreakRestarts() {
        var s = Session()
        s.open(at: at(0))
        s.close(at: at(5))
        s.open(at: at(15))
        XCTAssertEqual(s.elapsed(at: at(16)), 60)
    }

    func testRepeatedOpenKeepsCounting() {
        var s = Session()
        s.open(at: at(0))
        s.open(at: at(3))
        XCTAssertEqual(s.elapsed(at: at(4)), 240)
    }

    func testMissedCloseIsDiscarded() {
        var s = Session()
        s.open(at: at(0))
        s.open(at: at(600))
        XCTAssertEqual(s.elapsed(at: at(601)), 60)
    }

    func testCloseWithoutOpenDoesNothing() {
        var s = Session()
        s.close(at: at(1))
        XCTAssertEqual(s, Session())
    }
}
