//  Group.swift

import QuartzCore

// MARK: - Group

/// Individual **steps** inside a ``Sequencer`` timeline.
///
/// * `parallel` – multiple ``Term`` objects that run simultaneously.
///                Optional `repeatCount` and `isAutoreverse` mimic
///                `CAAnimationGroup` settings.
/// * `delay`    – a gap of time before the next step.
enum Group {
    case parallel([Term], repeatCount: Int = .zero, isAutoreverse: Bool = false)
    case delay(TimeInterval)
}
