import Fretboard
import PlaygroundSupport
import SwiftUI

struct ContentView: View {
    @State var playedFrets: [Int?] = [nil, 5, 7, 7, 5, nil]
    @State var bends: [Double] = [0, 0, 0.5, 0, 0, 0]

    var body: some View {
        VStack {
            Text("Fretboard").font(.title)
            Fretboard(
                playedFrets: playedFrets,
                bends: bends,
                displayedFretRange: 0...12
            )
            .frame(height: 150)

            Text("Bass Mode").font(.title)
            Fretboard(
                playedFrets: [nil, nil, 3, 5, 3, nil],
                bassMode: true
            )
            .frame(height: 150)
        }
        .padding()
        .frame(width: 800, height: 400)
    }
}

PlaygroundPage.current.setLiveView(ContentView())
