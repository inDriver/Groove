import XCTest
@testable import Groove

final class ExpressionTests: XCTestCase {
    func test_parallel_recorded() {
        let (_, groups) = make { $0.scale(to: 1.2, duration: 0.3) }

        XCTAssertEqual(groups.count, 1)

        if case let .parallel(terms, repeatCount, isAutoreverse) = groups.first {
            XCTAssertEqual(terms.count, 1)
            XCTAssertEqual(repeatCount, .zero)
            XCTAssertFalse(isAutoreverse)
        } else {
            XCTFail("expected parallel group")
        }
    }

    func test_then_creates_two_groups() {
        let (_, groups) = make {
            $0.moveX(by: 10, duration: 0.3)
                .then()
                .moveY(by: 20, duration: 0.3)
        }

        XCTAssertEqual(groups.count, 2)
    }

    func test_loop_repeat_count() {
        let (_, groups) = make {
            $0.scale(to: 1.5, duration: 0.2)
                .loop(with: 3)
        }

        guard case let .parallel(_, repeatCount, _) = groups.first! else {
            return XCTFail("not parallel")
        }

        XCTAssertEqual(repeatCount, 3)
    }

    func test_autoreverse_flag() {
        let (_, groups) = make {
            $0.rotate(degrees: 45, duration: 0.2)
                .autoreverse()
        }

        guard case let .parallel(_, _, autoreverse) = groups.first! else {
            return XCTFail("not parallel")
        }

        XCTAssertTrue(autoreverse)
    }

    func test_wait_creates_delay() {
        let (_, groups) = make { $0.wait(0.5) }

        XCTAssertEqual(groups.count, 1)

        if case let .delay(value) = groups[.zero] {
            XCTAssertEqual(value, 0.5, accuracy: 0.0001)
        } else {
            XCTFail("expected delay")
        }
    }
}

// MARK: - Helpers

private extension ExpressionTests {
    func make(_ build: (Groove.Expression) -> Void) -> (CALayer, [Group]) {
        let layer = CALayer()
        let expression = Groove.Expression(layer: layer)
        build(expression)
        return (layer, expression.solve().steps)
    }
}
