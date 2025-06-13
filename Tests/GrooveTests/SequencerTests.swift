import XCTest
@testable import Groove

final class SequencerTests: XCTestCase {
    func test_вuration_сomputation() {
        let layer = CALayer()
        let expr = Expression(layer: layer)
        expr.fade(to: .zero, duration: 0.4)
        expr.wait(0.2)
        expr.then()
        expr.moveY(by: 30, duration: 0.3).autoreverse()
        let seq = Sequencer(layer: layer, groups: expr.solve().steps, properties: [])

        let expected = 0.4 + 0.2 + 0.3 * 2
        let grp = animationGroup(layer: layer, using: seq)
        XCTAssertNotNil(grp)
        XCTAssertEqual(grp!.duration, expected, accuracy: 0.001)
    }

    func test_loop_infinity() {
        let layer = CALayer()
        let expression = Expression(layer: layer)
        expression.scale(to: 1.1, duration: 0.3).loop()
        let sequencer = Sequencer(layer: layer, groups: expression.solve().steps, properties: [])
        let group = animationGroup(layer: layer, using: sequencer)
        XCTAssertNotNil(group)
        XCTAssertEqual(group!.duration, .greatestFiniteMagnitude)
    }

    func test_stop_and_snap() {
        let layer = CALayer()
        layer.opacity = 1
        let expr = Expression(layer: layer)
        expr.fade(to: .zero, duration: 0.1)
        let seq = Sequencer(layer: layer, groups: expr.solve().steps, properties: [.opacity])
        seq.start()
        layer.speed = .zero
        layer.timeOffset = 0.05
        let snapped = seq.stopAndSnap()
        XCTAssertTrue(snapped.contains(.opacity))
        XCTAssertEqual(layer.opacity, 1.0)
        XCTAssertEqual(layer.animationKeys()?.count ?? .zero, .zero)
    }
}

// MARK: - Helpers

private extension SequencerTests {
    func animationGroup(layer: CALayer, using sequencer: Sequencer) -> CAAnimationGroup? {
        sequencer.start()
        guard
            let key = layer.animationKeys()?.first,
            let group = layer.animation(forKey: key) as? CAAnimationGroup
        else { return nil }

        return group
    }
}
