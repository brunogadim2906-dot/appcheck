import SwiftUI

/// A caixa de marcação. Apagada, é só um contorno neutro; marcada, acende.
struct CheckMark: View {
    let isOn: Bool
    var shape: Shape = .square
    var size: CGFloat = 25

    enum Shape { case square, circle }

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size, weight: .regular))
            .symbolRenderingMode(isOn ? .palette : .monochrome)
            .foregroundStyle(isOn ? Theme.onLime : Theme.inkFaint, isOn ? Theme.lime : Theme.inkFaint)
            .shadow(color: isOn ? Theme.glowSmall : .clear, radius: 9)
            .contentTransition(.symbolEffect(.replace))
            .frame(width: size + 4, height: size + 4)
    }

    private var symbol: String {
        switch (shape, isOn) {
        case (.square, true): return "checkmark.square.fill"
        case (.square, false): return "square"
        case (.circle, true): return "checkmark.circle.fill"
        case (.circle, false): return "circle"
        }
    }
}

#Preview {
    HStack(spacing: 14) {
        CheckMark(isOn: false)
        CheckMark(isOn: true)
        CheckMark(isOn: false, shape: .circle)
        CheckMark(isOn: true, shape: .circle)
    }
    .padding(40)
    .background(AuroraBackground())
}
