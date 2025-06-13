//  Expression.swift

import QuartzCore

// MARK: - Expression

/// A builder that records animation “steps” for a specific `CALayer`.
///
/// You never create `Expression` directly.
///
/// ```swift
/// layer.groove {
///     $0.fade(to: 0.0, duration: 0.3)
///       .then()
///       .moveY(by: -40, duration: 0.5)
///       .loop()
/// }
/// ```
///
/// Each mutating call (`fade`, `moveX`, `scale`, …) returns the same instance,
/// enabling fluent chaining. When you finish configuring the chain,
/// `Sequencer` will turn it into one or more `CAAnimationGroup`s.

public final class Expression {
    /// Target layer. Declared as `weak` to avoid retain cycles.
    private weak var layer: CALayer?

    /// Terms collected for the *current* parallel group.
    private var current: [Term] = []

    /// The full sequence of groups (parallel blocks + delays).
    private var groups: [Group] = []

    /// Set of properties affected across the whole sequence.
    /// Needed for ``Sequencer/stopAndSnap()``.
    private var properties = Set<Property>()

    // MARK: - ctor

    /// Designated initializer (internal: end-users should call `layer.groove`).
    /// - Parameter layer: Layer that will receive the animation.
    init(layer: CALayer) {
        self.layer = layer
    }


    // MARK: - Internal helpers

    /// Finishes the current parallel block if it’s not empty.
    private func commit() {
        guard !current.isEmpty else { return }
        groups.append(.parallel(current))
        current.removeAll()
    }

    /// Returns the recorded groups and affected properties,
    /// then resets internal state so the builder can be reused.
    func solve() -> (steps: [Group], properties: Set<Property>) {
        commit()
        return (groups, properties)
    }

    /// Adds a term to the current block and tracks its property.
    private func add(_ animation: Term) {
        current.append(animation)
        properties.insert(animation.property)
    }

    // MARK: - Effect builders

    /// Fades the layer’s `opacity`.
    /// - Parameters:
    ///   - from:   Optional start value (defaults to the *current* opacity).
    ///   - to:     Target opacity.
    ///   - duration: Animation duration, in seconds.
    ///   - curve:  Timing function (default: ``TimingFunction/easeInOut``).
    /// - Returns: Self, so calls can be chained.
    @discardableResult
    public func fade(from: Float? = nil, to: Float, duration: TimeInterval, curve: TimingFunction = .easeInOut) -> Self {
        guard let layer else { return self }

        let keyPath = Property.opacity.rawValue
        let start = from ?? current(for: keyPath, default: layer.opacity)
        let animation = Term(
            property: .opacity,
            from: start,
            to: to,
            duration: duration,
            curve: curve
        )

        add(animation)

        return self
    }

    /// Moves the layer along the **X-axis**.
    @discardableResult
    public func moveX(by dx: CGFloat, duration: TimeInterval, curve: TimingFunction = .easeInOut) -> Self {
        guard let layer else { return self }

        let keyPath = Property.positionX.rawValue
        let start = current(for: keyPath, default: layer.position.x)

        let animation = Term(
            property: .positionX,
            from: start,
            to: start + dx,
            duration: duration,
            curve: curve
        )

        add(animation)

        return self
    }

    /// Moves the layer along the **Y-axis**.
    @discardableResult
    public func moveY(by dy: CGFloat, duration: TimeInterval, curve: TimingFunction = .easeInOut) -> Self {
        guard let layer else { return self }

        let keyPath = Property.positionY.rawValue
        let start = current(for: keyPath, default: layer.position.y)
        let animation = Term(
            property: .positionY,
            from: start,
            to: start + dy,
            duration: duration,
            curve: curve
        )

        add(animation)

        return self
    }

    /// Rotates the layer (Z-axis, radians).
    @discardableResult
    public func rotate(by radians: CGFloat, duration: TimeInterval, curve: TimingFunction = .easeInOut) -> Self {
        guard let layer else { return self }

        let keyPath = Property.rotationZ.rawValue
        let start = current(for: keyPath, default: layer.value(forKeyPath: keyPath) as? CGFloat ?? .zero)
        let animation = Term(
            property: .rotationZ,
            from: start,
            to: start + radians,
            duration: duration,
            curve: curve
        )

        add(animation)

        return self
    }

    /// Rotates the layer by **degrees**.
    ///
    /// ```swift
    /// layer.groove {
    ///     $0.rotate(degrees: 45, duration: 0.6)
    /// }
    /// ```
    @discardableResult
    public func rotate(degrees: CGFloat, duration: TimeInterval, curve: TimingFunction = .easeInOut) -> Self {
        rotate(by: degrees * .pi / 180, duration: duration, curve: curve)
    }

    /// Scales the layer from its current scale to `factor`.
    @discardableResult
    public func scale(to factor: CGFloat, duration: TimeInterval, curve: TimingFunction = .easeInOut) -> Self {
        guard let layer else { return self }

        let keyPath = Property.scale.rawValue
        let start = current(for: keyPath, default: layer.value(forKeyPath: keyPath) as? CGFloat ?? 1)
        let animation = Term(
            property: .scale,
            from: start,
            to: factor,
            duration: duration,
            curve: curve
        )

        add(animation)

        return self
    }

    /// Animates `backgroundColor`.
    @discardableResult
    public func color(to color: CGColor, duration: TimeInterval, curve: TimingFunction = .easeInOut) -> Self {
        guard let layer else { return self }

        let keyPath = Property.color.rawValue
        let start = current(for: keyPath, default: layer.presentation()?.backgroundColor ?? layer.backgroundColor)
        let animation = Term(
            property: .color,
            from: start as Any,
            to: color,
            duration: duration,
            curve: curve
        )

        add(animation)

        return self
    }

    /// Animates `cornerRadius`.
    @discardableResult
    public func corner(to radius: CGFloat, duration: TimeInterval, curve: TimingFunction = .easeInOut) -> Self {
        guard let layer else { return self }

        let keyPath = Property.cornerRadius.rawValue
        let start = current(for: keyPath, default: layer.presentation()?.cornerRadius ?? layer.cornerRadius)
        let animation = Term(property: .cornerRadius, from: start, to: radius, duration: duration, curve: curve)
        add(animation)
        return self
    }


    // MARK: - Chain modifiers

    /// Ends the current parallel block; subsequent effects will start
    /// **after** it finishes.
    @discardableResult
    public func then() -> Self {
        commit()
        return self
    }

    /// Inserts a *delay* between blocks.
    /// - Parameter timeInterval: Pause duration, in seconds.
    @discardableResult
    public func wait(_ timeInterval: TimeInterval) -> Self {
        commit()
        groups.append(.delay(timeInterval))
        return self
    }

    /// Makes the last block repeat X times.
    /// - Parameter count: count of repeats (default: .zero).
    @discardableResult
    public func loop(with count: Int = .zero) -> Self {
        commit()
        patchLastParallel { _, repeatCount, _ in repeatCount = count }
        return self
    }

    /// Makes the last block repeat forever.
    @discardableResult
    public func loop() -> Self {
        loop(with: .max)
    }

    /// Toggles *auto-reverse* for the last block.
    @discardableResult
    public func autoreverse(_ isEnabled: Bool = true) -> Self {
        commit()
        patchLastParallel { _, _, isAutoreverse in isAutoreverse = isEnabled }
        return self
    }
}

// MARK: - Private helpers

private extension Expression {
    /// Current *live* value of a property or a fallback default.
    func current<T>(for keyPath: String, default value: T) -> T {
        (layer?.presentation()?.value(forKeyPath: keyPath) as? T) ?? value
    }

    /// Mutates the parameters of the last parallel group.
    func patchLastParallel(_ patch: (inout [Term], inout Int, inout Bool) -> Void) {
        guard !groups.isEmpty else { return }

        if case var .parallel(terms, repeatCount, isAutoreverse) = groups[groups.count - 1] {
            patch(&terms, &repeatCount, &isAutoreverse)
            groups[groups.count - 1] = .parallel(terms, repeatCount: repeatCount, isAutoreverse: isAutoreverse)
        }
    }
}
