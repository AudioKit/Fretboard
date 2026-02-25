import SwiftUI
import Tonic

extension GraphicsContext {
    func fill(rect: CGRect, with color: Color) {
        fill(Path(roundedRect: rect, cornerRadius: 0), with: GraphicsContext.Shading.color(color))
    }
}

struct FingerMarker {
    var string: Int
    var fret: Int
    var color: Color
    var label: String
}

extension FingerMarker: Hashable, Identifiable {
    public var id: Self {
        return self
    }
}

extension Array where Element: Comparable {
   var indexOfMax: Index? {
      guard var maxValue = self.first else { return nil }
      var maxIndex = 0

      for (index, value) in self.enumerated() {
         if value > maxValue {
            maxValue = value
            maxIndex = index
         }
     }

     return maxIndex
   }
}


public struct Fretboard: View, Equatable {
    public static func == (lhs: Fretboard, rhs: Fretboard) -> Bool {
        lhs.playedFrets == rhs.playedFrets &&
        lhs.bends == rhs.bends &&
        lhs.highlightedFrets == rhs.highlightedFrets &&
        lhs.stringOpacities == rhs.stringOpacities &&
        lhs.stringGauges == rhs.stringGauges &&
        lhs.openNotes == rhs.openNotes &&
        lhs.displayedFretRange == rhs.displayedFretRange &&
        lhs.displayFretNumbers == rhs.displayFretNumbers &&
        lhs.noteKey == rhs.noteKey &&
        lhs.noteColors == rhs.noteColors
    }

    var openNotes: [Int]
    var stringGauges: [Double]
    var playedFrets: [Int?]
    var velocities: [Int]
    var bends: [Double]
    var highlightedFrets: [[Int]]
    var stringOpacities: [Double]
    var displayedFretRange: ClosedRange<Double>
    var displayFretNumbers: Bool
    var bassMode: Bool
    var noteKey: Key
    var noteColors: [CGColor]

    public init(
        stringCount: Int = 6,
        playedFrets: [Int?] = Array(repeating: nil, count: 6),
        velocities: [Int] = Array(repeating: 0, count: 6),
        bends: [Double] = Array(repeating: 0, count: 6),
        highlightedFrets: [[Int]] = Array(repeating: [], count: 6),
        stringOpacities: [Double] = Array(repeating: 1.0, count: 6),
        stringGauges: [Double] = [0.9, 1.1, 1.5, 2.2, 3.6, 4.5],
        openNotes: [Int] = [64, 59, 55, 50, 45, 40],
        displayedFretRange: ClosedRange<Double> = 0...12,
        displayFretNumbers: Bool = false,
        bassMode: Bool = false,
        noteKey: Key = .C,
        noteColors: [CGColor] = PitchColor.helmholtz
    ) {
        self.stringCount = stringCount
        self.playedFrets = playedFrets
        self.velocities = velocities
        self.bends = bends
        self.highlightedFrets = highlightedFrets
        self.stringOpacities = stringOpacities
        self.stringGauges = stringGauges
        self.openNotes = openNotes
        self.displayedFretRange = displayedFretRange
        self.displayFretNumbers = displayFretNumbers
        self.bassMode = bassMode
        self.noteKey = noteKey
        self.noteColors = noteColors

        // Bass strings
        if bassMode {
            self.stringGauges = [1, 5.0, 7.0, 8.5, 10.5, 1]
        }
    }

    var activeStrings: [Int] {
        if bassMode {
            return [2, 3, 4, 5]
        }
        return [1, 2, 3, 4, 5, 6]
    }

    var firstFret = 0
    var lastFret = 24
    var padding: CGFloat = 15

    var stringCount = 6

    var fretWidth: CGFloat = 4

    func fretPosition(_ fretNumber: Int) -> CGFloat {
        fretPosition(CGFloat(fretNumber))
    }
    func fretPosition(_ fretNumber: Double) -> CGFloat {
        1.0 - 1.0 / CGFloat(powf(2, Float(fretNumber) / 12.0))
    }

    func stringPosition(_ stringNumber: Int) -> CGFloat {
        var s = stringNumber
        if bassMode {
            s = stringNumber - 1
        }
        return (CGFloat(s) - 0.5) / CGFloat(stringCount)
    }

    func stringThickness(_ stringNumber: Int) -> CGFloat {
        CGFloat(stringGauges[stringNumber-1])
    }

    public var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.clear
                fretboard.frame(width: geo.size.width - 2 * padding,
                                height: geo.size.height - 2 * padding)
                ForEach(markers, id: \.self) { marker in
                    let fretboardSize = CGSize(width: geo.size.width - 2 * padding, height: geo.size.height - 2 * padding)
                    let r: CGFloat = 0.45 * fretboardSize.height / CGFloat(stringCount)
                    let x = fretPosition(marker.fret) * fretboardSize.width + padding - r
                    let modifiedStringNumber = bassMode ? marker.string : marker.string - 1

                    let y = stringPosition(marker.string) * fretboardSize.height + padding + bendWidth(modifiedStringNumber) * fretboardSize.height
                    annotate(marker: marker, r: r)
                        .offset(x: x - r, y: y - r)
                        .onTapGesture {
                        print(marker)
                    }
                }
            }
        }
    }
    var markers: [FingerMarker] {
        var m: [FingerMarker] = []
        for (index, f) in playedFrets.enumerated() {
            let stringNumber =  index + 1
            guard activeStrings.contains(stringNumber) else { continue }
            if let fretNumber = f {
                m.append(FingerMarker(string: stringNumber,
                                      fret: fretNumber,
                                      color: noteColor(stringNumber, fretNumber).opacity(Double(velocities[index]) / 127.0),
                                      label: noteName(stringNumber, fretNumber)))
            }
        }
        return m
    }

    func noteName(_ stringNumber: Int, _ fretNumber: Int) -> String {
        var midi = openNotes[stringNumber - 1] + fretNumber
        if bends[stringNumber - 1] > 0.4 {
            midi += 1
        }
        if bends[stringNumber - 1] > 0.8 {
            midi += 1
        }
        let pitch = Pitch(intValue: midi)
        return Note(pitch: pitch).spelling(in: noteKey).description
    }

    func noteColor(_ stringNumber: Int, _ fretNumber: Int) -> Color {
        var midi = openNotes[stringNumber - 1] + fretNumber
        if bends[stringNumber - 1] > 0.4 {
            midi += 1
        }
        if bends[stringNumber - 1] > 0.8 {
            midi += 1
        }
        let pitch = Pitch(intValue: midi)
        return Color(noteColors[Int(pitch.pitchClass)])
    }

    let markersOld: [FingerMarker] = [FingerMarker(string: 1, fret: 1, color: .red, label: "F"),
                                   FingerMarker(string: 6, fret: 6, color: .green, label: "F")]

    func annotate(marker: FingerMarker, r: CGFloat) -> some View {
        Canvas { cx, _ in
            let rect = CGRect(x: 1, y: 1, width: 2 * r - 1, height: 2 * r - 1)
            let dotCircle = Path(ellipseIn: rect)
            cx.fill(dotCircle, with: .color(marker.color))
            cx.fill(dotCircle, with: .color(.black.opacity(0.2)))
            cx.stroke(dotCircle, with: .color(.white), style: .init())
            let resolved = cx.resolve(Text(marker.label).font(.headline).foregroundColor(.black))
            cx.draw(resolved, at: CGPoint(x: 1 + r, y: 1 + r))
            let resolved2 = cx.resolve(Text(marker.label).font(.headline).foregroundColor(.white))
            cx.draw(resolved2, at: CGPoint(x: r, y: r))

        }
    }

    func pickupOutline(x: CGFloat, height: CGFloat, width: CGFloat = 30) -> Path {
        var pickupPath = Path()
        var point: CGPoint = .init(x: x, y: width)
        pickupPath.move(to: point)
        point.y = height - width
        pickupPath.addLine(to: point)
        point.x += width
        point.y = height
        var controlPoint = point
        controlPoint.x -= width
        pickupPath.addQuadCurve(to: point, control:controlPoint)
        point.x += width
        controlPoint = point
        point.y = height - width
        pickupPath.addQuadCurve(to: point, control:controlPoint)
        point.y =  width
        pickupPath.addLine(to: point)
        point.x -= width
        point.y = 0
        controlPoint = point
        controlPoint.x += width
        pickupPath.addQuadCurve(to: point, control:controlPoint)
        point.x -= width
        point.y = width
        controlPoint = point
        controlPoint.y = 0
        pickupPath.addQuadCurve(to: point, control:controlPoint)
        return pickupPath
    }

    var fretboard: some View {
        ZStack {


            Canvas { cx, size in
                cx.fill(rect: CGRect(origin: .zero, size: size), with: .init(cgColor: .init(gray: 0.1, alpha: 1)))

                let fretSize = CGSize(width: fretWidth, height: size.height)
                for fretNumber in firstFret...lastFret {
                    let x = fretPosition(fretNumber) * size.width
                    let fretRect = CGRect(origin: .init(x: x, y: 0), size: fretSize)
                    cx.fill(rect: fretRect, with: Color(red: 0.5, green: 0.7, blue: 0.5))
                }
                
                // Single Dots
                for fretDot in [3,5,7,9,15,17,19,21] {
                    let x = fretPosition(Double(fretDot) - 0.5) * size.width
                    let y = size.height /  2
                    let r: CGFloat = size.height / 20
                    let dotCircle = Path(ellipseIn: CGRect(x: x - r,
                                                           y: y - r,
                                                           width: 2 * r,
                                                           height: 2 * r))
                    cx.fill(dotCircle, with: .style(.gray))
                }
                
                // Double Dots
                for fretDot in [12, 24] {
                    let x = fretPosition(Double(fretDot) - 0.5) * size.width
                    var y = size.height /  3
                    let r: CGFloat = size.height / 20
                    let dotCircle = Path(ellipseIn: CGRect(x: x - r,
                                                           y: y - r,
                                                           width: 2 * r,
                                                           height: 2 * r))
                    cx.fill(dotCircle, with: .style(.gray))
                    y *= 2
                    let dotCircle2 = Path(ellipseIn: CGRect(x: x - r,
                                                            y: y - r,
                                                            width: 2 * r,
                                                            height: 2 * r))
                    cx.fill(dotCircle2, with: .style(.gray))
                }
                
                // Neck Pickup
                var pickupPath = Path()
                var point: CGPoint = .init(x: fretPosition(25) * size.width, y: 30)
                pickupPath.move(to: point)
                point.y = size.height - 30
                pickupPath.addLine(to: point)
                point.x += 30
                point.y = size.height
                var controlPoint = point
                controlPoint.x -= 30
                pickupPath.addQuadCurve(to: point, control:controlPoint)
                point.x += 30
                controlPoint = point
                point.y = size.height - 30
                pickupPath.addQuadCurve(to: point, control:controlPoint)
                point.y =  30
                pickupPath.addLine(to: point)
                point.x -= 30
                point.y = 0
                controlPoint = point
                controlPoint.x += 30
                pickupPath.addQuadCurve(to: point, control:controlPoint)
                point.x -= 30
                point.y = 30
                controlPoint = point
                controlPoint.y = 0
                pickupPath.addQuadCurve(to: point, control:controlPoint)
                
                let p1 = pickupOutline(x: fretPosition(26) * size.width, height: size.height, width: 20)
                for string in activeStrings {

                    let x = fretPosition(26) * size.width + 20
                    var y = stringPosition(string) * size.height
                    let r: CGFloat = 6
                    let dotCircle = Path(ellipseIn: CGRect(x: x - r,
                                                           y: y - r,
                                                           width: 2 * r,
                                                           height: 2 * r))
                    cx.fill(dotCircle, with: .style(.gray))
                }
                cx.stroke(p1, with: .color(.gray), lineWidth: 1)
                let p2 = pickupOutline(x: fretPosition(26) * size.width + 40, height: size.height, width: 20)
                for string in activeStrings {

                    let x = fretPosition(26) * size.width + 60
                    var y = stringPosition(string) * size.height
                    let r: CGFloat = 6
                    let dotCircle = Path(ellipseIn: CGRect(x: x - r,
                                                           y: y - r,
                                                           width: 2 * r,
                                                           height: 2 * r))
                    cx.fill(dotCircle, with: .style(.gray))
                }
                cx.stroke(p2, with: .color(.gray), lineWidth: 1)
                
                let p3 = pickupOutline(x: fretPosition(42) * size.width, height: size.height, width: 20)
                for string in activeStrings {

                    let x = fretPosition(42) * size.width + 20
                    var y = stringPosition(string) * size.height
                    let r: CGFloat = 6
                    let dotCircle = Path(ellipseIn: CGRect(x: x - r,
                                                           y: y - r,
                                                           width: 2 * r,
                                                           height: 2 * r))
                    cx.fill(dotCircle, with: .style(.gray))
                }
                cx.stroke(p3, with: .color(.gray), lineWidth: 1)
                let p4 = pickupOutline(x: fretPosition(42) * size.width + 40, height: size.height, width: 20)
                for string in activeStrings {

                    let x = fretPosition(42) * size.width + 60
                    var y = stringPosition(string) * size.height
                    let r: CGFloat = 6
                    let dotCircle = Path(ellipseIn: CGRect(x: x - r,
                                                           y: y - r,
                                                           width: 2 * r,
                                                           height: 2 * r))
                    cx.fill(dotCircle, with: .style(.gray))
                }
                cx.stroke(p4, with: .color(.gray), lineWidth: 1)
                
            }
            Canvas { cx, size in
                // Strings
                for stringNumber in activeStrings {
//                for (i, f) in playedFrets.enumerated() {
//                    let stringNumber = i + 1
                    let fretNumber = playedFrets[stringNumber - 1] ?? 0

                    let stringSize = CGSize(width: size.width, height: stringThickness(stringNumber))
                    
                    
                    let x = fretPosition(fretNumber) * size.width
                    let y = stringPosition(stringNumber) * size.height

                    let modifiedStringNumber = bassMode ? stringNumber : stringNumber - 1

                    var stringPath = Path()
                    stringPath.move(to: .init(x: 0, y: y))
                    stringPath.addLine(to: .init(x: x, y: y + bendWidth(modifiedStringNumber) * size.height))
                    stringPath.addLine(to: .init(x: size.width, y: y))
                    cx.stroke(stringPath, with: .color(.white), lineWidth: stringThickness(stringNumber))

                    
                    //                let stringRect = CGRect(origin: .init(x: 0, y: y), size: stringSize)
                    //                cx.fill(rect: stringRect, with: .gray)
                }
            }
            .shadow(color: .black, radius: 1, x: 0, y: -3)

        }

    }
    func bendWidth(_ i: Int) -> CGFloat {
        var s = i
        if bassMode {
            s -= 1
        }
        let direction = (bends.indexOfMax! > 2) ? -1.0 : 1.0
        if playedFrets[s] == nil {
            return 0
        }
        return bends[s] / CGFloat(stringCount) * direction
    }
}
