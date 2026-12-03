#if os(iOS)
import SwiftUI
import UIKit

public extension View {
    /// 화면 또는 시트의 입력란에 포커스가 있고 키보드가 표시되면 키보드 우측 상단에 닫기 버튼을 배치합니다.
    /// - Parameters:
    ///   - isPresented: 이 화면에서 키보드 닫기를 제공할 입력란에 포커스가 있는지 여부입니다.
    ///   - dismiss: 현재 입력란의 포커스를 해제하는 동작입니다.
    /// - Important: 화면의 사용 가능 영역을 채우는 컨테이너에 적용합니다.
    func keyboardDismissButton(isPresented: Bool, dismiss: @escaping () -> Void) -> some View {
        overlay {
            KeyboardDismissOverlay(isPresented: isPresented, dismiss: dismiss)
                .ignoresSafeArea(.all, edges: .bottom)
        }
    }
}

private struct KeyboardDismissOverlay: View {
    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    let isPresented: Bool
    let dismiss: () -> Void
    @State private var keyboardCorner: CGPoint?

    var body: some View {
        ZStack(alignment: .topLeading) {
            GeometryReader { proxy in
                KeyboardFrameReader(hostBounds: proxy.frame(in: .global), corner: $keyboardCorner)
            }
            .accessibilityHidden(true)
            .allowsHitTesting(false)

            if isPresented, let keyboardCorner {
                CommonGlassButton("닫기", action: dismiss)
                    .accessibilityLabel("키보드 닫기")
                    .transition(reducesMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.9)))
                    .padding(.trailing, 16)
                    .padding(.bottom, 8)
                    .frame(width: keyboardCorner.x, height: keyboardCorner.y, alignment: .bottomTrailing)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .animation(reducesMotion ? nil : .easeOut(duration: 0.2), value: isPresented && keyboardCorner != nil)
    }
}

/// 키보드 프레임을 오버레이의 로컬 좌표로 읽어 시트와 이동식 키보드에도 같은 위치 기준을 적용합니다.
private struct KeyboardFrameReader: UIViewRepresentable {
    // 화면이 이동하면 SwiftUI가 로컬 좌표를 다시 측정하도록 갱신을 요청합니다.
    let hostBounds: CGRect
    @Binding var corner: CGPoint?

    func makeUIView(context: Context) -> KeyboardTrackingView {
        KeyboardTrackingView()
    }

    func updateUIView(_ uiView: KeyboardTrackingView, context: Context) {
        uiView.onCornerChange = { corner = $0 }
        uiView.setNeedsLayout()
    }
}

private final class KeyboardTrackingView: UIView {
    var onCornerChange: ((CGPoint?) -> Void)?
    private var screenFrame: CGRect?
    private var lastCorner: CGPoint?

    override func didMoveToWindow() {
        super.didMoveToWindow()

        let center = NotificationCenter.default
        center.removeObserver(self)
        screenFrame = nil

        guard let window else { return }
        // 이미 키보드가 표시된 상태에서 시트나 화면이 진입할 수 있습니다.
        let initialFrame = window.keyboardLayoutGuide.layoutFrame
        if initialFrame.height > window.safeAreaInsets.bottom {
            screenFrame = window.convert(initialFrame, to: window.screen.coordinateSpace)
        }

        for name in [UIResponder.keyboardWillChangeFrameNotification, UIResponder.keyboardDidChangeFrameNotification,
                     UIResponder.keyboardWillHideNotification] {
            center.addObserver(self, selector: #selector(keyboardChanged(_:)), name: name, object: nil)
        }
        setNeedsLayout()
    }

    @objc private func keyboardChanged(_ notification: Notification) {
        guard let window else { return }
        if let screen = notification.object as? UIScreen, screen !== window.screen { return }
        if notification.name == UIResponder.keyboardWillHideNotification {
            screenFrame = nil
        } else if let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
            screenFrame = frame
        }
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let corner = keyboardCorner()
        guard corner != lastCorner else { return }
        lastCorner = corner

        // UIKit 레이아웃을 마친 뒤 가장 최근 위치만 SwiftUI에 전달합니다.
        Task { @MainActor [weak self] in
            guard let self, lastCorner == corner else { return }
            onCornerChange?(corner)
        }
    }

    private func keyboardCorner() -> CGPoint? {
        guard let window, window.isKeyWindow, let screenFrame else { return nil }
        let visibleFrame = window.bounds.intersection(window.convert(screenFrame, from: window.screen.coordinateSpace))
        guard !visibleFrame.isEmpty else { return nil }

        // 작은 시트가 키보드 위에서 끝나면 닫기 버튼을 시트 안쪽 가장자리에 유지합니다.
        let localFrame = convert(visibleFrame, from: window)
        let right = min(bounds.maxX, localFrame.maxX)
        let top = min(bounds.maxY, localFrame.minY)
        guard right > max(bounds.minX, localFrame.minX), top > bounds.minY else { return nil }
        return CGPoint(x: right, y: top)
    }
}

#if DEBUG
private struct KeyboardDismissPreview: View {
    @State private var text = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField("여기를 눌러 키보드 열기", text: $text)
            .textFieldStyle(.roundedBorder)
            .focused($isFocused)
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .keyboardDismissButton(isPresented: isFocused) { isFocused = false }
    }
}

#Preview("키보드 닫기") {
    KeyboardDismissPreview()
}
#endif
#endif
