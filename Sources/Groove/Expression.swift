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

    /// Animates the layer’s **opacity**.
    ///
    /// - Parameters:
    ///   - from: Optional start value. When `nil`, uses the current opacity (alpha).
    ///   - to: Target opacity in the range `0…1`.
    ///   - duration: Animation duration, in seconds.
    ///   - curve: Easing curve. See ``TimingFunction``.
    /// - Returns: `self` so you can continue chaining.
    ///
    /// ### Example
    /// ```swift
    /// layer.groove {
    ///     $0.fade(to: 0, duration: 0.25)      // quick fade-out
    /// }
    /// ```
    @discardableResult
    public func fade(
        from: Float? = nil,
        to: Float,
        duration: TimeInterval,
        curve: TimingFunction = .easeInOut
    ) -> Self {
        guard let layer else { return self }
        let keyPath = Property.opacity.rawValue
        let start = from ?? current(for: keyPath, default: layer.presentation()?.opacity ?? layer.opacity)
        let animation = Term(property: .opacity, from: start, to: to, duration: duration, curve: curve)
        add(animation)
        return self
    }

    /// Translates the layer **horizontally** (X‑axis).
    ///
    /// - Parameters:
    ///   - dx: Offset in points (positive → right, negative → left).
    ///   - from: Optional explicit start *X* coordinate. If `nil` (default) uses current position.
    ///   - duration: Animation duration, in seconds.
    ///   - curve: Easing curve.
    /// - Returns: `self` for chaining.
    ///
    /// ### Example
    /// ```swift
    /// layer.groove {
    ///     $0.moveX(by: 40, duration: 0.3)
    /// }
    /// ```
    @discardableResult
    public func moveX(
        by dx: CGFloat,
        from: CGFloat? = nil,
        duration: TimeInterval,
        curve: TimingFunction = .easeInOut
    ) -> Self {
        guard let layer else { return self }
        let keyPath = Property.positionX.rawValue
        let start = from ?? current(for: keyPath, default: layer.presentation()?.position.x ?? layer.position.x)
        let animation = Term(property: .positionX, from: start, to: start + dx, duration: duration, curve: curve)
        add(animation)
        return self
    }

    /// Moves the layer to an **absolute X‑coordinate**.
    ///
    /// - Parameters:
    ///   - from: Optional explicit start *X* coordinate. If `nil`, uses current position.
    ///   - x: Target *X* coordinate in points.
    ///   - duration: Animation duration, in seconds.
    ///   - curve: Easing curve.
    /// - Returns: `self` for chaining.
    ///
    /// ### Example
    /// ```swift
    /// layer.groove {
    ///     $0.moveX(from: .zero, to: 140, duration: 1)
    /// }
    /// ```
    @discardableResult
    public func moveX(
        from: CGFloat? = nil,
        to x: CGFloat,
        duration: TimeInterval,
        curve: TimingFunction = .easeInOut
    ) -> Self {
        guard let layer else { return self }
        let keyPath = Property.positionX.rawValue
        let start = from ?? current(for: keyPath, default: layer.presentation()?.position.x ?? layer.position.x)
        let animation = Term(property: .positionX, from: start, to: x, duration: duration, curve: curve)
        add(animation)
        return self
    }

    /// Translates the layer **vertically** (Y‑axis).
    ///
    /// - Parameters:
    ///   - dy: Offset in points (positive → down, negative → up).
    ///   - from: Optional explicit start *Y* coordinate. If `nil` (default) uses current position.
    ///   - duration: Animation duration, in seconds.
    ///   - curve: Easing curve.
    /// - Returns: `self` for chaining.
    ///
    /// ### Example
    /// ```swift
    /// layer.groove {
    ///     $0.moveY(by: -20, duration: 0.4)   // lift up 20 pt
    /// }
    /// ```
    @discardableResult
    public func moveY(
        by dy: CGFloat,
        from: CGFloat? = nil,
        duration: TimeInterval,
        curve: TimingFunction = .easeInOut
    ) -> Self {
        guard let layer else { return self }
        let keyPath = Property.positionY.rawValue
        let start = from ?? current(for: keyPath, default: layer.presentation()?.position.y ?? layer.position.y)
        let animation = Term(property: .positionY, from: start, to: start + dy, duration: duration, curve: curve)
        add(animation)
        return self
    }

    /// Moves the layer to an **absolute Y‑coordinate**.
    ///
    /// - Parameters:
    ///   - from: Optional explicit start *Y* coordinate. If `nil`, uses current position.
    ///   - y: Target *Y* coordinate in points.
    ///   - duration: Animation duration, in seconds.
    ///   - curve: Easing curve.
    /// - Returns: `self` for chaining.
    ///
    /// ### Example
    /// ```swift
    /// layer.groove {
    ///     $0.moveY(to: 140, duration: 1)
    /// }
    /// ```
    @discardableResult
    public func moveY(
        from: CGFloat? = nil,
        to y: CGFloat,
        duration: TimeInterval,
        curve: TimingFunction = .easeInOut
    ) -> Self {
        guard let layer else { return self }
        let keyPath = Property.positionY.rawValue
        let start = from ?? current(for: keyPath, default: layer.presentation()?.position.y ?? layer.position.y)
        let animation = Term(property: .positionY, from: start, to: y, duration: duration, curve: curve)
        add(animation)
        return self
    }

    /// Rotates the layer around the **Z‑axis** (in *radians*).
    ///
    /// - Parameters:
    ///   - radians: Positive values rotate **clockwise**; negative – counter‑clockwise.
    ///   - from: Optional start value. When `nil`, uses the current rad., value.
    ///   - duration: Animation duration, in seconds.
    ///   - curve: Easing curve.
    /// - Returns: `self` for chaining.
    ///
    /// ### Example
    /// ```swift
    /// layer.groove {
    ///     $0.rotate(by: .pi, duration: 0.7)   // half‑turn
    /// }
    /// ```
    @discardableResult
    public func rotate(
        by radians: CGFloat,
        from: CGFloat? = nil,
        duration: TimeInterval,
        curve: TimingFunction = .easeInOut
    ) -> Self {
        guard let layer else { return self }
        let keyPath = Property.rotationZ.rawValue
        let start = from ?? current(for: keyPath, default: layer.value(forKeyPath: keyPath) as? CGFloat ?? .zero)
        let animation = Term(property: .rotationZ, from: start, to: start + radians, duration: duration, curve: curve)
        add(animation)
        return self
    }

    /// Convenience wrapper that accepts **degrees** instead of radians.
    ///
    /// - Parameters:
    ///   - degrees: Angle in degrees (clockwise).
    ///   - from: Optional start value. When `nil`, uses the current degrees (clockwise).
    ///   - duration: Animation duration, in seconds.
    ///   - curve: Easing curve.
    /// - Returns: `self` for chaining.
    ///
    /// ### Example
    /// ```swift
    /// layer.groove {
    ///     $0.rotate(degrees: 45, duration: 0.5)
    /// }
    /// ```
    @discardableResult
    public func rotate(
        degrees: CGFloat,
        from: CGFloat? = nil,
        duration: TimeInterval,
        curve: TimingFunction = .easeInOut
    ) -> Self {
        rotate(
            by: degrees * .pi / 180,
            from: from.map { $0 * .pi / 180 },
            duration: duration,
            curve: curve
        )
    }

    /// Uniformly **scales** the layer (zoom in/out).
    ///
    /// - Parameters:
    ///   - from: Optional start value. When `nil`, uses the current scale value.
    ///   - factor: Target scale where `1` is the current size; `0.5` is half‑size; `2` is double.
    ///   - duration: Animation duration, in seconds.
    ///   - curve: Easing curve.
    /// - Returns: `self` for chaining.
    ///
    /// ### Example
    /// ```swift
    /// layer.groove {
    ///     $0.scale(to: 1.2, duration: 0.25)   // gentle pop
    /// }
    /// ```
    @discardableResult
    public func scale(
        from: CGFloat? = nil,
        to factor: CGFloat,
        duration: TimeInterval,
        curve: TimingFunction = .easeInOut
    ) -> Self {
        guard let layer else { return self }
        let keyPath = Property.scale.rawValue
        let start = from ?? current(for: keyPath, default: layer.value(forKeyPath: keyPath) as? CGFloat ?? 1)
        let animation = Term(property: .scale, from: start, to: factor, duration: duration, curve: curve)
        add(animation)
        return self
    }

    /// Animates the layer’s **width** (`bounds.size.width`).
    ///
    /// - Parameters:
    ///   - from: Optional start value. When `nil`, uses the current width.
    ///   - value: Target width in points.
    ///   - duration: Animation duration, in seconds.
    ///   - curve: Easing curve.
    /// - Returns: `self` for chaining.
    ///
    /// ### Example
    /// ```swift
    /// layer.groove {
    ///     $0.width(to: 240, duration: 0.4)
    ///       .height(to: 120, duration: 0.4)   // animate both dimensions in parallel
    /// }
    /// ```
    @discardableResult
    public func width(
        from: CGFloat? = nil,
        to value: CGFloat,
        duration: TimeInterval,
        curve: TimingFunction = .easeInOut
    ) -> Self {
        guard let layer else { return self }
        let keyPath = Property.width.rawValue
        let start = from ?? current(for: keyPath, default: layer.bounds.size.width)
        let animation = Term(property: .width, from: start, to: value, duration: duration, curve: curve)
        add(animation)
        return self
    }

    /// Animates the layer’s **height** (`bounds.size.height`).
    ///
    /// - Parameters:
    ///   - from:     Optional start value. When `nil`, uses the current height.
    ///   - value:    Target height in points.
    ///   - duration: Animation duration, in seconds.
    ///   - curve:    Easing curve.
    /// - Returns:    `self` for chaining.
    ///
    /// ### Example
    /// ```swift
    /// layer.groove {
    ///     $0.height(to: 60, duration: 0.3)
    /// }
    /// ```
    @discardableResult
    public func height(
        from: CGFloat? = nil,
        to value: CGFloat,
        duration: TimeInterval,
        curve: TimingFunction = .easeInOut
    ) -> Self {
        guard let layer else { return self }
        let keyPath = Property.height.rawValue
        let start = from ?? current(for: keyPath, default: layer.bounds.size.height)
        let animation = Term(property: .height, from: start, to: value, duration: duration, curve: curve)
        add(animation)
        return self
    }

    /// Tweens the layer’s **backgroundColor**.
    ///
    /// - Parameters:
    ///   - from: Optional start value. When `nil`, uses the current color.
    ///   - color: Target `CGColor`.
    ///   - duration: Animation duration, in seconds.
    ///   - curve: Easing curve.
    /// - Returns: `self` for chaining.
    ///
    /// ### Example
    /// ```swift
    /// layer.groove {
    ///     $0.color(to: UIColor.systemRed.cgColor, duration: 0.45)
    /// }
    /// ```
    @discardableResult
    public func color(
        from: CGColor? = nil,
        to color: CGColor,
        duration: TimeInterval,
        curve: TimingFunction = .easeInOut
    ) -> Self {
        guard let layer else { return self }
        let keyPath = Property.color.rawValue
        let start = from ?? current(for: keyPath, default: layer.presentation()?.backgroundColor ?? layer.backgroundColor)
        let animation = Term(property: .color, from: start as Any, to: color, duration: duration, curve: curve)
        add(animation)
        return self
    }

    /// Morphs the layer’s **corner radius**.
    ///
    /// - Parameters:
    ///   - from: Optional start value. When `nil`, uses the current corner radius.
    ///   - radius: Target corner radius in points.
    ///   - duration: Animation duration, in seconds.
    ///   - curve: Easing curve.
    /// - Returns: `self` for chaining.
    ///
    /// ### Example
    /// ```swift
    /// layer.groove {
    ///     $0.corner(to: 16, duration: 0.3)
    /// }
    /// ```
    @discardableResult
    public func corner(
        from: CGFloat? = nil,
        to radius: CGFloat,
        duration: TimeInterval,
        curve: TimingFunction = .easeInOut
    ) -> Self {
        guard let layer else { return self }
        let keyPath = Property.cornerRadius.rawValue
        let start = from ?? current(for: keyPath, default: layer.presentation()?.cornerRadius ?? layer.cornerRadius)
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
