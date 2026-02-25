# Fretboard

[![Swift](https://img.shields.io/badge/Swift-5.9+-orange.svg)](https://swift.org)
[![Platforms](https://img.shields.io/badge/Platforms-macOS%2012+%20|%20iOS%2015+%20|%20visionOS%201+-blue.svg)](https://developer.apple.com)
[![License](https://img.shields.io/badge/License-MIT-lightgrey.svg)](LICENSE)

A SwiftUI view for guitar and bass fretboard visualization, built on [Tonic](https://github.com/AudioKit/Tonic) for music theory. Part of the [AudioKit](https://audiokit.io) ecosystem.

<img src="Sources/Fretboard/Fretboard.docc/Resources/demo.png" alt="Demo" />

## Installation

Add Fretboard via Swift Package Manager:

```swift
dependencies: [
    .package(url: "https://github.com/AudioKit/Fretboard.git", from: "1.0.0")
]
```

## Quick Start

```swift
import Fretboard
import SwiftUI

struct ContentView: View {
    var body: some View {
        Fretboard(
            playedFrets: [nil, 5, 7, 7, 5, nil],
            displayedFretRange: 0...12
        )
    }
}
```

## Features

- **Canvas-based rendering** — smooth, efficient drawing using SwiftUI Canvas
- **String bending** — visual bend displacement via `bends` array
- **Velocity-based opacity** — note circles reflect MIDI velocity
- **Bass mode** — 4-string layout centered on a 6-string fretboard
- **Note spelling** — configurable sharp/flat preference via `noteKey` parameter
- **Pitch-based coloring** — each pitch class gets a distinct color (Helmholtz palette from Tonic)
- **Accurate fret spacing** — uses real guitar physics for fret positions
- **Fret inlays** — single dots (3, 5, 7, 9) and double dots (12, 24)
- **Pickup visualization** — decorative neck and bridge pickups
- **Equatable** — efficient SwiftUI diffing for state-driven updates

## Demo

Included with the package is a demo project and a playground.

```bash
xcodebuild build -project Demo/FretboardDemo.xcodeproj \
    -scheme FretboardDemo -destination "name=My Mac"
```

## Build & Test

```bash
swift build    # Build the library
swift test     # Run tests
```

## Documentation

The docs are hosted on the [AudioKit.io website](https://www.audiokit.io/Fretboard/)

## License

MIT. See [LICENSE](LICENSE) for details.
