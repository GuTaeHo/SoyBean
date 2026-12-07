import SwiftUI


/// 0과 지정한 진폭 사이의 전환을 같은 방향의 흔들림으로 표시한다.
struct ShakeEffect: GeometryEffect {
    private static let oscillations: CGFloat = 3

    private let returnsToZero: Bool
    private var progress: CGFloat
    private var amount: CGFloat

    init(amount: CGFloat) {
        returnsToZero = amount == 0
        progress = amount == 0 ? 0 : 1
        self.amount = amount
    }

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(progress, amount) }
        set {
            progress = newValue.first
            amount = newValue.second
        }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        let elapsed = returnsToZero ? 1 - progress : progress
        // 보간된 `amount`는 진폭 × 진행도이므로 양방향에서 동일한 포물선 형태의 진폭을 만든다.
        let amplitude = 4 * amount * (1 - progress)
        let offset = amplitude * sin(2 * .pi * Self.oscillations * elapsed)
        return ProjectionTransform(CGAffineTransform(translationX: offset, y: 0))
    }
}

#if DEBUG
private struct ShakePreview: View {
    @State private var amount = 0.0

    var body: some View {
        Button("눌러서 흔들기") {
            withAnimation(.validationShake) { amount = amount == 0 ? 6 : 0 }
        }
        .shake(amount: amount)
        .padding()
    }
}

#Preview("흔들림") {
    ShakePreview()
}
#endif
