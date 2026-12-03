import SwiftUI

/// 시스템 글래스 버튼 또는 작은 캡슐 링크로 동작을 실행합니다.
public struct CommonGlassButton: View {
    /// 버튼의 크기와 구버전 OS에서 사용할 표현을 지정합니다.
    public enum Style {
        /// 시스템 버튼 크기를 사용하며 구버전에서는 반투명 캡슐을 표시합니다.
        case regular
        /// 글자 둘레에 작은 여백을 두며 구버전에서는 밑줄 링크를 표시합니다.
        case compactLink
    }

    @Environment(\.isEnabled) private var isEnabled
    private let title: String
    private let style: Style
    private let isLoading: Bool
    private let action: () -> Void

    /// 제목과 표시 형태, 탭 동작으로 버튼을 생성합니다.
    /// - Parameters:
    ///   - isLoading: 제목을 진행 표시로 전환하고 추가 탭을 차단합니다.
    /// - Note: 입력 조건에 따른 비활성화에는 `.disabled(_:)`를 사용합니다.
    public init(_ title: String, style: Style = .regular, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.style = style
        self.isLoading = isLoading
        self.action = action
    }

    /// 선택한 형태의 버튼을 표시합니다.
    public var body: some View {
        styledButton
            .disabled(isLoading)
            .opacity(isEnabled ? 1 : 0.5)
            .accessibilityLabel(Text(title))
            .accessibilityValue(isLoading ? Text("처리 중") : Text(""))
    }

    @ViewBuilder
    private var styledButton: some View {
        switch style {
        case .regular:
            regularButton
        case .compactLink:
            Button(action: action) {
                CommonGlassLinkButtonLabel(title, isLoading: isLoading)
            }
            .buttonStyle(GlassPressStyle())
        }
    }

    @ViewBuilder
    private var regularButton: some View {
        #if compiler(>=6.2) && !os(visionOS)
        if #available(iOS 26, macOS 26, watchOS 26, tvOS 26, *) {
            Button(action: action) { titleLabel }
                .buttonStyle(.glass)
        } else {
            materialButton
        }
        #else
        materialButton
        #endif
    }

    private var titleLabel: some View {
        Text(title)
            .font(.body.weight(.semibold))
            .modifier(GlassLoadingTitle(isLoading: isLoading))
            .foregroundStyle(.primary)
    }

    private var materialButton: some View {
        Button(action: action) {
            titleLabel
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background { capsuleBackground }
                .overlay(Capsule().strokeBorder(.secondary.opacity(0.45), lineWidth: 1))
                .shadow(color: .black.opacity(0.18), radius: 8, y: 3)
                .contentShape(Capsule())
        }
        .buttonStyle(GlassPressStyle())
    }

    @ViewBuilder
    private var capsuleBackground: some View {
        if #available(watchOS 10, *) {
            Capsule().fill(.ultraThinMaterial)
        } else {
            Capsule().fill(.secondary.opacity(0.2))
        }
    }
}

/// `NavigationLink` 또는 `Button`에 작은 글래스 링크와 동일한 라벨을 표시합니다.
/// - Note: 컨트롤에 `.buttonStyle(.plain)`을 적용하면 시스템 버튼의 추가 여백을 제거합니다.
public struct CommonGlassLinkButtonLabel: View {
    @Environment(\.colorScheme) private var colorScheme
    private let title: String
    private let isLoading: Bool

    /// 제목과 로딩 표시 여부를 지정합니다. 로딩 중인 링크에는 `.disabled(true)`를 함께 적용합니다.
    public init(_ title: String, isLoading: Bool = false) {
        self.title = title
        self.isLoading = isLoading
    }

    /// 가로 8pt, 세로 4pt의 여백을 둔 링크를 표시합니다.
    public var body: some View {
        #if compiler(>=6.2) && !os(visionOS)
        if #available(iOS 26, macOS 26, watchOS 26, tvOS 26, *) {
            padded(Text(title))
                .foregroundStyle(.primary)
                .glassEffect(.regular.interactive(), in: Capsule())
        } else {
            underlinedLabel
        }
        #else
        underlinedLabel
        #endif
    }

    private var underlinedLabel: some View {
        padded(Text(title).underline())
            .foregroundStyle(SoyBeanColor.link.color(for: colorScheme))
            .contentShape(Capsule())
    }

    private func padded(_ text: Text) -> some View {
        text
            .modifier(GlassLoadingTitle(isLoading: isLoading))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
    }
}

/// 제목의 크기를 유지하면서 진행 표시로 전환합니다.
private struct GlassLoadingTitle: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    let isLoading: Bool

    func body(content: Content) -> some View {
        content
            .opacity(isLoading ? 0 : 1)
            .overlay {
                if isLoading {
                    let progress = ProgressView()
                        .progressViewStyle(.circular)
                        .accessibilityHidden(true)

                    if #available(watchOS 9, *) {
                        progress.controlSize(.small)
                    } else {
                        progress
                    }
                }
            }
            .animation(reducesMotion ? nil : .easeOut(duration: 0.15), value: isLoading)
    }
}

/// 기본 글래스 스타일이 눌림을 처리하지 않는 형태에 피드백을 적용합니다.
private struct GlassPressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reducesMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reducesMotion ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(reducesMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

#if DEBUG
#Preview("글래스 버튼") {
    VStack {
        CommonGlassButton("확인") {}
        CommonGlassButton("저장 중", isLoading: true) {}
        CommonGlassButton("비활성") {}
            .disabled(true)
        CommonGlassButton("자세히 보기", style: .compactLink) {}
    }
    .padding()
}

#Preview("글래스 링크 라벨") {
    CommonGlassLinkButtonLabel("전체 보기")
        .padding()
}
#endif
