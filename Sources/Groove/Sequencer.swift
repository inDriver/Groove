//  Sequencer.swift

import QuartzCore

// MARK: - Sequencer / GPU Provider

/// A runtime controller that attaches the generated animation
/// to the layer and optionally handles playback control.
public final class Sequencer: NSObject, CAAnimationDelegate {
    private weak var layer: CALayer?
    private let properties: Set<Property>
    private let renderTarget: CAAnimationGroup
    private var pausedOffset: CFTimeInterval?
    private var completion: (() -> Void)?

    // MARK: - ctor

    /// Converts a list of ``Group`` objects into a single `CAAnimationGroup`.
    init(layer: CALayer, groups: [Group], properties: Set<Property>) {
        self.layer = layer
        self.properties = properties
        self.renderTarget = CAAnimationGroup()
        super.init()

        var steps: [CAAnimation] = []
        var total: CFTimeInterval = .zero
        var hasInfinite = false

        for group in groups {
            switch group {
            case let .parallel(terms, repeatCount, isAutoreverse):
                let base = terms.map { $0.animation.duration }.max() ?? .zero

                let step = CAAnimationGroup()
                step.animations = terms.map { $0.animation }
                step.duration = base
                step.autoreverses = isAutoreverse
                step.fillMode = .forwards
                step.isRemovedOnCompletion = false
                step.beginTime = total

                if repeatCount == .max {
                    step.repeatCount = .infinity
                    hasInfinite = true
                } else {
                    step.repeatCount = Float(repeatCount)
                    let cycles  = Double(repeatCount + 1)
                    total += base * cycles * Double(isAutoreverse ? 2 : 1)
                }

                steps.append(step)

            case let .delay(delay):
                total += delay
            }
        }

        renderTarget.delegate = self
        renderTarget.animations = steps
        renderTarget.fillMode = .forwards
        renderTarget.isRemovedOnCompletion = false
        renderTarget.duration = hasInfinite ? .greatestFiniteMagnitude : total
    }

    // MARK: - Public control API

    /// Registers a completion handler.
    @discardableResult
    public func onComplete(_ completion: @escaping() -> Void) -> Self {
        self.completion = completion
        return self
    }

    /// Begins playback (adds animation to the layer).
    public func start() {
        layer?.add(renderTarget, forKey: "groove_\(UUID().uuidString)")
    }

    /// Pauses playback, preserving current progress.
    public func pause() {
        guard let layer, pausedOffset == nil, layer.speed != .zero else { return }
        let paused = layer.convertTime(CACurrentMediaTime(), from: nil)
        layer.speed = .zero
        layer.timeOffset = paused
        pausedOffset = paused
    }

    /// Resumes playback after `pause()`.
    public func resume() {
        guard let layer, let paused = pausedOffset else { return }
        pausedOffset = nil
        layer.speed = 1
        layer.timeOffset = .zero
        layer.beginTime = .zero
        let now = layer.convertTime(CACurrentMediaTime(), from: nil)
        let timeSincePause = now - paused
        layer.beginTime = timeSincePause
    }

    /// Replays the whole timeline forever.
    @discardableResult
    public func loop(autoreverse: Bool = false) -> Self {
        renderTarget.repeatCount  = .infinity
        renderTarget.autoreverses = autoreverse
        return self
    }

    /// Stops the animation, snaps layer properties to their *current*
    /// presentation values, and clears all animations.
    ///
    /// - Returns: An array of properties that were snapped.
    @discardableResult
    public func stopAndSnap() -> [Property] {
        guard let layer else { return [] }

        pause() // freeze presentation layer

        defer {
            layer.removeAllAnimations()
            layer.speed = 1
            layer.timeOffset = .zero
            layer.beginTime = .zero
        }

        if let presentation = layer.presentation() {
            for property in properties {
                let keyPath = property.rawValue
                if let value = presentation.value(forKeyPath: keyPath) {
                    layer.setValue(value, forKeyPath: keyPath)
                }
            }
        }

        return Array(properties)
    }

    // MARK: - CAAnimationDelegate

    public func animationDidStop(_ anim: CAAnimation, finished isFinished: Bool) {
        if isFinished { completion?() }
    }
}
