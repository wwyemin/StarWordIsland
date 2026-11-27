import SwiftUI

struct ConfettiPiece: Identifiable {
    let id = UUID()
    let xRatio: CGFloat
    let startY: CGFloat
    let endY: CGFloat
    let driftX: CGFloat
    let size: CGFloat
    let color: Color
    let symbol: String
    let delay: Double
    let duration: Double
    let spin: Double
}

struct ConfettiView: View {
    @State private var animate = false

    private let pieces: [ConfettiPiece] = {
        let colors: [Color] = [
            Color(hex: "FF6B8B"),
            Color(hex: "FFB830"),
            Color(hex: "34C789"),
            Color(hex: "4DA6FF"),
            Color(hex: "8B7BFF"),
            Color(hex: "FF85C0")
        ]
        let symbols = ["★", "●", "♦", "♥", "✦"]
        return (0..<34).map { idx in
            ConfettiPiece(
                xRatio: CGFloat.random(in: 0.05...0.95),
                startY: CGFloat.random(in: -140 ... -20),
                endY: CGFloat.random(in: 520...920),
                driftX: CGFloat.random(in: -65...65),
                size: CGFloat.random(in: 12...22),
                color: colors[idx % colors.count],
                symbol: symbols[idx % symbols.count],
                delay: Double.random(in: 0...0.35),
                duration: Double.random(in: 1.8...2.9),
                spin: Double.random(in: -360...360)
            )
        }
    }()

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(pieces) { piece in
                    Text(piece.symbol)
                        .font(.system(size: piece.size, weight: .bold))
                        .foregroundColor(piece.color)
                        .position(
                            x: geo.size.width * piece.xRatio + (animate ? piece.driftX : 0),
                            y: animate ? piece.endY : piece.startY
                        )
                        .rotationEffect(.degrees(animate ? piece.spin : 0))
                        .opacity(animate ? 0.1 : 1.0)
                        .animation(
                            .easeOut(duration: piece.duration).delay(piece.delay),
                            value: animate
                        )
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onAppear {
            animate = true
        }
    }
}
