import SwiftUI


struct ShakeEffect: GeometryEffect {
    var amount: CGFloat

    var animatableData: CGFloat {
        get { amount }
        set { amount = newValue }
    }
    
    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: amount * sin(amount * .pi),
                                              y: 0))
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
