//  Term.swift

import QuartzCore

// MARK: - Basic animation wrapper

/// Simple wrapper around a `CABasicAnimation` plus its associated ``Property``.
///
/// This type is **internal** because end-users interact only with
/// high-level builders (``Expression``).
public struct Term {
    let property: Property
    let animation: CABasicAnimation

    // MARK: - ctor

    init(
        property: Property,
        from: Any? = nil,
        to: Any?,
        duration: TimeInterval,
        curve: TimingFunction
    ) {
        self.property = property
        let animation = CABasicAnimation(keyPath: property.rawValue)
        animation.fromValue = from
        animation.toValue = to
        animation.duration = duration
        animation.timingFunction = curve.timingFunction
        self.animation = animation
    }
}
