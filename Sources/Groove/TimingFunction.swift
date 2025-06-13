// TimingFunction.swift

import QuartzCore

/// Common timing functions plus a custom cubic-Bezier case.
///
/// > Tip: You can preview curves at <https://easings.net>
/// > or <https://cubic-bezier.com>.
public enum TimingFunction {
    case linear, easeIn, easeOut, easeInOut
    case cubicBezier(SIMD4<Float>)

    /// Internal bridge to `CAMediaTimingFunction`.
    var timingFunction: CAMediaTimingFunction {
        switch self {
        case .linear: return CAMediaTimingFunction(name: .linear)
        case .easeIn: return CAMediaTimingFunction(name: .easeIn)
        case .easeOut: return CAMediaTimingFunction(name: .easeOut)
        case .easeInOut: return CAMediaTimingFunction(name: .easeInEaseOut)
        case let .cubicBezier(vector):
            return CAMediaTimingFunction(
                controlPoints: vector.x, vector.y, vector.z, vector.w
            )
        }
    }
}
