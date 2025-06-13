// Groove.swift

import QuartzCore

// MARK: - CALayer entry point

/// Starts a *Groove* DSL chain for this layer.
    ///
    /// - Parameter build: Closure where you call methods on ``Expression``.
    /// - Returns: A ``Sequencer`` you can `.start()`, `.pause()`, `.resume()`
    ///   or `.stopAndSnap()`.
    ///
    /// ```swift
    /// layer.groove {
    ///     $0.fade(to: 0.0)
    ///       .moveY(by: -30, duration: 0.4)
    /// }.onComplete {
    ///     print("🎉 finished!")
    /// }.start()
    /// ```
public extension CALayer {
    @discardableResult
    func groove(_ build: (Expression) -> Void) -> Sequencer {
        let expression = Expression(layer: self)
        build(expression)
        let (groups, properties) = expression.solve()
        return Sequencer(layer: self, groups: groups, properties: properties)
    }
}
