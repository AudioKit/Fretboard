import Foundation
import SwiftUI

enum FretboardInlays {
    case none
    case traditionalDots
    case dotsUnderEs
    case PianoFretboard
    case trapezoids
    case blocks
    case sharkFins
}

enum FretboardInlayMaterial {
    case motherOfPearl
    case plastic
}

/// Background for the fretboard
enum FretboardWood {
    case carbonFiber
    case rosewood
    case maple
    case flatColor(color: Color)
}
