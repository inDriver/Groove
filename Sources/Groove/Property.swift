//
//  Property.swift

// MARK: - Property (type‑safe keyPath)

/// Type-safe Core Animation key paths used by *Groove*.
public enum Property: String {
    case opacity = "opacity"
    case positionX = "position.x"
    case positionY = "position.y"
    case rotationZ = "transform.rotation.z"
    case scale = "transform.scale"
    case width = "bounds.size.width"
    case height = "bounds.size.height"
    case scaleX = "transform.scale.x"
    case scaleY = "transform.scale.y"
    case color = "backgroundColor"
    case cornerRadius = "cornerRadius"
}
