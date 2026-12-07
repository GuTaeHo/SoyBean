import SwiftUI

/// 로딩 중인 화면을 표시하는 방법입니다.
public enum ViewIndicatorType: Sendable {
    case roundLoading
    case blurOnly
    /// 콘텐츠 상단에 이동하는 진행선을 표시합니다.
    case topBar
    /// 콘텐츠 배치를 유지하며 텍스트와 이미지를 로딩 자리표시자로 표시합니다.
    case skeleton
    /// 콘텐츠 중앙에 세 점과 로딩 문구를 표시합니다.
    case fadingDotsCapSule
}

public extension View {
    /// 로딩 중에는 선택한 표시 방식을 적용하고 사용자 입력을 막습니다.
    func indicator(isLoading: Bool, indicatorType: ViewIndicatorType = .roundLoading) -> some View {
        modifier(IndicatorViewModifier(isLoading: isLoading, indicatorType: indicatorType))
    }
}

/// 로딩 상태와 표시 유형의 전환을 적용한다.
private struct IndicatorViewModifier: ViewModifier {
    let isLoading: Bool
    let indicatorType: ViewIndicatorType

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reducesMotion

    private var transition: AnyTransition {
        if reducesMotion { return .opacity }

        switch indicatorType {
        case .topBar:
            return .offset(y: -4).combined(with: .opacity)
        case .fadingDotsCapSule:
            return .scale(scale: 0.86).combined(with: .opacity)
        case .skeleton, .roundLoading, .blurOnly:
            return .opacity
        }
    }

    func body(content: Content) -> some View {
        let backgroundColor = SoyBeanColor.surface.color(for: colorScheme)
        let tintColor = SoyBeanColor.primaryText.color(for: colorScheme)
        let showsSkeleton = isLoading && indicatorType == .skeleton

        return ZStack {
            content
                .disabled(isLoading)
                .blur(radius: isLoading && indicatorType != .skeleton ? 5 : 0)
                .redacted(reason: showsSkeleton ? .placeholder : [])
                .saturation(showsSkeleton ? 0 : 1)
                .opacity(showsSkeleton ? 0.8 : 1)
                .background {
                    if showsSkeleton {
                        // 비어 있거나 내부 구조를 제공하지 않는 뷰도 원래 경계를 유지한다.
                        backgroundColor.overlay(tintColor.opacity(0.08))
                    }
                }
                .accessibilityHidden(showsSkeleton)

            if isLoading, indicatorType == .roundLoading {
                ProgressView()
                    .padding()
                    .background(backgroundColor)
                    .tint(tintColor)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(tintColor.opacity(0.28)))
                    .shadow(radius: 10)
            }
        }
        .overlay {
            if isLoading, indicatorType != .roundLoading, indicatorType != .blurOnly {
                LoadingOverlay(style: indicatorType, background: backgroundColor, tint: tintColor)
                    .transition(transition)
                    .id(indicatorType)
            }
        }
        .animation(.easeInOut, value: isLoading)
        .animation(.easeInOut, value: indicatorType)
    }
}

/// 콘텐츠 영역에 진행선, 자리표시자 또는 상태 캡슐을 배치한다.
private struct LoadingOverlay: View {
    let style: ViewIndicatorType
    let background: Color
    let tint: Color
    @Environment(\.accessibilityReduceMotion) private var reducesMotion

    private static let period = 1.2
    private static let progressBarHeight: CGFloat = 6

    var body: some View {
        TimelineView(.animation(minimumInterval: style == .topBar ? nil : 1.0 / 30, paused: reducesMotion)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            let phase = reducesMotion ? 0.5 : time.truncatingRemainder(dividingBy: Self.period) / Self.period
            switch style {
            case .topBar:
                GeometryReader { geometry in
                    let width = geometry.size.width
                    ZStack(alignment: .leading) {
                        background
                        tint.opacity(0.14)
                        Capsule()
                            .fill(tint)
                            .frame(width: width / 3)
                            .offset(x: width * (4 * phase - 1) / 3)
                    }
                    .frame(height: Self.progressBarHeight)
                    .clipShape(Capsule())
                }
            case .skeleton:
                background.opacity(0.14 + 0.10 * cos(2 * .pi * phase))
            case .fadingDotsCapSule:
                HStack(spacing: 3) {
                    ForEach(0..<3) { index in
                        Circle()
                            .frame(width: 5, height: 5)
                            .opacity(0.8 + 0.2 * cos(2 * .pi * (phase - Double(index) / 6)))
                    }
                    Text("로딩 중")
                        .font(.caption)
                        .padding(.leading, 3)
                }
                .foregroundStyle(tint)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(background, in: Capsule())
                .overlay(Capsule().strokeBorder(tint.opacity(0.28)))
                .shadow(color: .black.opacity(0.18), radius: 3, y: 1)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .roundLoading, .blurOnly:
                EmptyView()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("로딩 중")
    }
}

#if DEBUG
#Preview("로딩 표시") {
    VStack {
        Text("진행 표시")
            .padding()
            .indicator(isLoading: true)
        Text("흐림 효과")
            .padding()
            .indicator(isLoading: true, indicatorType: .blurOnly)
    }
    .padding()
}
#endif
