import SwiftUI


/// 애니메이션이 적용된 TextView
/// - Note: iOS 16, macOS 13.0, watchOS 9.0 이상부터 애니메이션 적용
public struct NumberAnimationTextView: View {
    @Binding var number: Int
    @Binding var font: Font
    
    public init(font: Font, number: Int) {
        self._font = .constant(font)
        self._number = .constant(number)
    }
    
    public var body: some View {
        if #available(iOS 16.0, macOS 13.0, watchOS 9.0, *) {
            numberText
                .contentTransition(.numericText())
        } else {
            numberText
        }
    }
    
    @ViewBuilder
    var numberText: some View {
        Text("\(number)")
            .font(font)
    }
}

#if DEBUG
private struct NumberAnimationPreview: View {
    @State private var number = 1000

    var body: some View {
        VStack {
            NumberAnimationTextView(font: .custom(.IBMPlexThin, size: 30), number: number)
            Button("숫자 증가") {
                withAnimation { number += 1 }
            }
        }
        .padding()
        .loadCustomFontsForXcodePreviews()
    }
}

#Preview("숫자 전환") {
    NumberAnimationPreview()
}
#endif
