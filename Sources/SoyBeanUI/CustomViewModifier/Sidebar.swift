import SwiftUI

#if os(iOS)
import UIKit

// MARK: - 공개 API

public extension View {
    /// 화면 뒤에 사이드바를 배치하고, 화면을 반대 방향으로 밀어 사이드바를 드러냅니다.
    ///
    /// 화면을 좌우로 스와이프하거나 밀려난 화면을 누르면 사이드바를 열고 닫을 수 있습니다.
    /// 닫혀 있을 때는 사이드바가 붙은 가장자리에서 시작한 스와이프만 사이드바를 엽니다.
    /// - Parameters:
    ///   - width: 사이드바 폭. 화면 폭의 80%를 넘으면 80%로 줄입니다.
    ///   - allowsContentDrag: `false`이면 화면 스와이프로 여닫지 않고 `isPresented`로만 제어합니다.
    ///   - background: 밀려난 화면의 둥근 모서리 뒤에 표시할 색. 사이드바 표면과 같은 색을 권장합니다.
    ///   - onRevealChange: 사이드바가 조금이라도 드러나거나 완전히 가려질 때 호출합니다.
    /// - Note: 화면 위에 고정으로 얹힌 버튼처럼 함께 밀리지 않는 층은 `onRevealChange`로 숨깁니다.
    func sidebar<SidebarContent: View>(
        isPresented: Binding<Bool>,
        width: CGFloat = SidebarMetrics.width,
        edge: HorizontalEdge = .leading,
        allowsContentDrag: Bool = true,
        background: Color = Color(uiColor: .secondarySystemBackground),
        onRevealChange: ((Bool) -> Void)? = nil,
        @ViewBuilder content: () -> SidebarContent
    ) -> some View {
        modifier(
            SidebarModifier(
                isPresented: isPresented,
                width: width,
                edge: edge,
                allowsContentDrag: allowsContentDrag,
                background: background,
                onRevealChange: onRevealChange,
                sidebarContent: content()
            )
        )
    }

    /// 사이드바 안의 스크롤이 처음 판정한 축을 제스처가 끝날 때까지 유지하게 합니다.
    /// - Note: 세로 목록을 스크롤하다 가로로 흔들려 사이드바 닫기와 겹치는 것을 막습니다.
    func sidebarScrollAxisLocked() -> some View {
        background(SidebarScrollAxisLocker())
    }

    /// 이 영역에서 시작한 드래그를 사이드바 여닫기 스와이프로 쓰지 않게 합니다.
    /// - Note: 가로 스크롤 목록이나 넘기는 카드처럼 자체 가로 제스처가 있는 뷰에 붙입니다.
    func sidebarDragExcluded() -> some View {
        background(
            GeometryReader { geometry in
                Color.clear.preference(
                    key: SidebarDragExclusionPreferenceKey.self,
                    value: [geometry.frame(in: .named(SidebarMetrics.contentCoordinateSpace))]
                )
            }
        )
    }
}

/// 사이드바의 기본 폭과 제스처 판정 기준입니다.
public enum SidebarMetrics {
    /// 사이드바 기본 폭입니다.
    public static let width: CGFloat = 288
    /// 가로 이동이 세로 이동의 이 배수를 넘어야 가로 스와이프로 간주합니다.
    public static let horizontalIntentRatio: CGFloat = 1.35
    /// 사이드바가 밀어내는 화면의 좌표 공간 이름입니다.
    ///
    /// 화면 안에서 `SidebarEdgeActivation.capturesDrag(startingAt:)`에 전달할 위치는 이 좌표 공간 기준으로 측정합니다.
    public static let contentCoordinateSpace = "soybean.sidebar.content"

    /// 사이드바가 차지할 수 있는 화면 폭의 최대 비율.
    /// 좁은 화면에서도 밀려난 화면이 충분히 남아 탭으로 닫을 수 있게 한다.
    static let maximumWidthRatio: CGFloat = 0.8
    /// 스와이프를 시작한 것으로 간주할 최소 이동 거리. 목록 스크롤이나 탭과 겹치지 않게 한다.
    static let minimumDragDistance: CGFloat = 20
    /// 완전히 열렸을 때 밀려난 화면의 모서리 반경.
    static let contentCornerRadius: CGFloat = 28
    /// 닫힌 사이드바를 여는 스와이프를 시작할 수 있는 가장자리 폭.
    /// 화면 안쪽에서 시작한 가로 스와이프는 달력의 월 이동처럼 화면 자체의 제스처로 남긴다.
    static let edgeActivationWidth: CGFloat = 24
    static let shadowOpacity: CGFloat = 0.18
    static let shadowRadius: CGFloat = 18
    static let shadowOffset: CGFloat = 6

    /// 화면 폭에 맞춰 상한을 적용한 사이드바 폭. 컨테이너 폭을 아직 모르는 첫 배치에서는 요청한 폭을 쓴다.
    static func resolvedWidth(_ requestedWidth: CGFloat, containerWidth: CGFloat) -> CGFloat {
        guard containerWidth > 0 else { return requestedWidth }

        return min(requestedWidth, containerWidth * maximumWidthRatio)
    }
}

/// 사이드바가 가져가는 가로 스와이프 영역입니다.
///
/// 자체 가로 제스처가 있는 화면은 `\.sidebarEdgeActivation` 값으로 사이드바 몫의 드래그를 양보합니다.
public struct SidebarEdgeActivation {
    /// 사이드바가 붙은 가장자리입니다.
    public let edge: HorizontalEdge
    /// 사이드바를 포함한 컨테이너의 폭입니다.
    public let containerWidth: CGFloat
    /// 닫힌 사이드바를 여는 스와이프를 시작할 수 있는 가장자리 폭입니다.
    public let activationWidth: CGFloat
    /// 사이드바가 열려 있는지 여부입니다.
    public let isPresented: Bool
    /// 화면 스와이프로 사이드바를 여닫을 수 있는지 여부입니다.
    public let allowsContentDrag: Bool

    /// 지정한 위치에서 시작한 드래그를 사이드바가 처리하는지 반환합니다.
    /// - Parameters:
    ///   - location: `SidebarMetrics.contentCoordinateSpace` 기준의 드래그 시작 위치.
    /// - Returns: 열려 있는 동안에는 화면 전체가 닫기 영역이므로 항상 `true`입니다.
    public func capturesDrag(startingAt location: CGPoint) -> Bool {
        guard allowsContentDrag else { return false }
        guard !isPresented else { return true }
        guard activationWidth > 0 else { return false }

        if edge == .leading {
            return location.x <= activationWidth
        }
        return containerWidth > 0 && location.x >= containerWidth - activationWidth
    }
}

public extension EnvironmentValues {
    /// 현재 화면을 감싸는 사이드바의 스와이프 영역입니다. 사이드바가 없으면 `nil`입니다.
    internal(set) var sidebarEdgeActivation: SidebarEdgeActivation? {
        get { self[SidebarEdgeActivationKey.self] }
        set { self[SidebarEdgeActivationKey.self] = newValue }
    }
}

// MARK: - 내부 구현

private struct SidebarEdgeActivationKey: EnvironmentKey {
    static let defaultValue: SidebarEdgeActivation? = nil
}

private struct SidebarDragExclusionPreferenceKey: PreferenceKey {
    static let defaultValue: [CGRect] = []

    static func reduce(value: inout [CGRect], nextValue: () -> [CGRect]) {
        value.append(contentsOf: nextValue())
    }
}

private struct SidebarContainerWidthPreferenceKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

private enum SidebarDragAxis {
    case horizontal
    case vertical
}

private struct SidebarModifier<SidebarContent: View>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion

    @Binding var isPresented: Bool
    let width: CGFloat
    let edge: HorizontalEdge
    let allowsContentDrag: Bool
    let background: Color
    let onRevealChange: ((Bool) -> Void)?
    let sidebarContent: SidebarContent

    /// 스와이프 중인 이동 거리. 손가락을 떼면 0으로 복원하고 열림 여부만 남긴다.
    @State private var dragTranslation: CGFloat = 0
    /// 한 번 판정한 드래그 축은 손가락을 뗄 때까지 유지해 세로 스크롤과 가로 스와이프가 서로 전환되지 않게 한다.
    @State private var contentDragAxis: SidebarDragAxis?
    @State private var sidebarDragAxis: SidebarDragAxis?
    /// 자체 가로 제스처가 있는 뷰가 알려 온, 사이드바 스와이프에서 제외할 영역.
    @State private var dragExclusionRects: [CGRect] = []
    /// 오른쪽 가장자리 스와이프 영역과 사이드바 폭 상한을 계산하는 데 쓰는 컨테이너 폭.
    @State private var containerWidth: CGFloat = 0

    func body(content: Content) -> some View {
        ZStack(alignment: sidebarAlignment) {
            sidebarLayer
            contentLayer(content)
        }
        .coordinateSpace(name: SidebarMetrics.contentCoordinateSpace)
        .background(
            GeometryReader { geometry in
                Color.clear.preference(key: SidebarContainerWidthPreferenceKey.self, value: geometry.size.width)
            }
        )
        .onPreferenceChange(SidebarDragExclusionPreferenceKey.self) { dragExclusionRects = $0 }
        .onPreferenceChange(SidebarContainerWidthPreferenceKey.self) { containerWidth = $0 }
        .onAppear { onRevealChange?(isRevealing) }
        .onChange(of: isRevealing) { onRevealChange?($0) }
        .onDisappear { onRevealChange?(false) }
        // 둥글게 잘린 모서리와 드러난 사이드바 영역 뒤에만 표시되는 배경.
        .background(background.ignoresSafeArea())
    }

    private var edgeActivation: SidebarEdgeActivation {
        SidebarEdgeActivation(
            edge: edge,
            containerWidth: containerWidth,
            activationWidth: SidebarMetrics.edgeActivationWidth,
            isPresented: isPresented,
            allowsContentDrag: allowsContentDrag
        )
    }

    /// 아래에 깔리는 사이드바. 위 화면이 밀린 만큼만 표시된다.
    private var sidebarLayer: some View {
        sidebarContent
            .frame(width: resolvedWidth)
            .contentShape(Rectangle())
            .simultaneousGesture(sidebarDismissGesture)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: sidebarAlignment)
            .accessibilityHidden(revealRatio < 0.5)
    }

    /// 위에 얹혀 밀려나는 화면. 밀린 정도에 비례해 모서리가 둥글어지고 그림자가 짙어진다.
    private func contentLayer(_ content: Content) -> some View {
        content
            .environment(\.sidebarEdgeActivation, edgeActivation)
            .overlay(closeTapLayer)
            .mask { contentMask }
            .compositingGroup()
            .shadow(
                color: .black.opacity(SidebarMetrics.shadowOpacity * revealRatio),
                radius: SidebarMetrics.shadowRadius,
                x: SidebarMetrics.shadowOffset * -openingDirection
            )
            .offset(x: revealedWidth * openingDirection)
            .simultaneousGesture(contentDragGesture)
            .animation(sidebarAnimation, value: isPresented)
    }

    /// iOS 26 이상에서는 시스템 컨테이너 곡률로 기기별 디스플레이 모서리에 맞춘다.
    @ViewBuilder
    private var contentMask: some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            ConcentricRectangle(corners: .concentric(minimum: .fixed(contentCornerRadius)))
                .ignoresSafeArea()
        } else {
            fallbackContentMask
        }
        #else
        fallbackContentMask
        #endif
    }

    private var fallbackContentMask: some View {
        RoundedRectangle(cornerRadius: contentCornerRadius, style: .continuous)
            .ignoresSafeArea()
    }

    /// 사이드바가 열려 있는 동안 위 화면의 터치를 막고, 누르면 사이드바를 닫는 투명한 층.
    /// 닫혀 있을 때 `allowsHitTesting`으로 끄면 뒤에 붙는 `contentShape`가 다시 터치를 받아
    /// 툴바 버튼까지 막히므로, 층 자체를 생성하지 않는다.
    @ViewBuilder
    private var closeTapLayer: some View {
        if isPresented {
            Color.clear
                .contentShape(Rectangle())
                .ignoresSafeArea()
                .onTapGesture { setPresented(false) }
                .accessibilityLabel("사이드바 닫기")
                .accessibilityAddTraits(.isButton)
        }
    }

    // MARK: - 제스처

    /// 위 화면을 좌우로 밀어 사이드바를 여닫는 제스처.
    private var contentDragGesture: some Gesture {
        DragGesture(
            minimumDistance: SidebarMetrics.minimumDragDistance,
            coordinateSpace: .named(SidebarMetrics.contentCoordinateSpace)
        )
        .onChanged { value in
            guard capturesContentDrag(startingAt: value.startLocation) else {
                dragTranslation = 0
                return
            }

            let axis = contentDragAxis ?? dragAxis(for: value.translation)

            contentDragAxis = axis
            dragTranslation = axis == .horizontal ? value.translation.width : 0
        }
        .onEnded { value in
            let axis = contentDragAxis ?? dragAxis(for: value.translation)

            contentDragAxis = nil

            guard capturesContentDrag(startingAt: value.startLocation), axis == .horizontal else {
                dragTranslation = 0
                return
            }

            // 손을 뗀 뒤 관성까지 반영한 위치가 절반을 넘으면 마저 연다.
            let momentum = value.predictedEndTranslation.width - value.translation.width
            let projectedWidth = revealedWidth + momentum * openingDirection

            settle(isPresented: projectedWidth > resolvedWidth / 2)
        }
    }

    /// 열린 사이드바 위를 닫는 방향으로 스와이프하면 사이드바를 닫는 제스처.
    private var sidebarDismissGesture: some Gesture {
        DragGesture(
            minimumDistance: SidebarMetrics.minimumDragDistance,
            coordinateSpace: .named(SidebarMetrics.contentCoordinateSpace)
        )
        .onChanged { value in
            guard !isDragExcluded(value.startLocation) else {
                dragTranslation = 0
                return
            }

            let axis = sidebarDragAxis ?? dragAxis(for: value.translation)
            // 닫는 방향(여는 방향의 반대)으로 이동한 거리만 반영한다.
            let closingDistance = max(0, -value.translation.width * openingDirection)

            sidebarDragAxis = axis
            dragTranslation = isPresented && axis == .horizontal ? -closingDistance * openingDirection : 0
        }
        .onEnded { value in
            let axis = sidebarDragAxis ?? dragAxis(for: value.translation)

            sidebarDragAxis = nil

            guard !isDragExcluded(value.startLocation), isPresented, axis == .horizontal else {
                dragTranslation = 0
                return
            }

            let closingDistance = max(0, -value.predictedEndTranslation.width * openingDirection)

            settle(isPresented: resolvedWidth - closingDistance > resolvedWidth / 2)
        }
    }

    private func capturesContentDrag(startingAt location: CGPoint) -> Bool {
        !isDragExcluded(location) && edgeActivation.capturesDrag(startingAt: location)
    }

    private func isDragExcluded(_ startLocation: CGPoint) -> Bool {
        dragExclusionRects.contains { $0.contains(startLocation) }
    }

    private func dragAxis(for translation: CGSize) -> SidebarDragAxis {
        let isHorizontal = abs(translation.width) > abs(translation.height) * SidebarMetrics.horizontalIntentRatio

        return isHorizontal ? .horizontal : .vertical
    }

    private func settle(isPresented newValue: Bool) {
        withAnimation(sidebarAnimation) {
            dragTranslation = 0
            isPresented = newValue
        }
    }

    private func setPresented(_ newValue: Bool) {
        withAnimation(sidebarAnimation) {
            isPresented = newValue
        }
    }

    // MARK: - 배치 계산

    /// 사이드바가 열리는 방향. 왼쪽 사이드바는 오른쪽 드래그, 오른쪽 사이드바는 왼쪽 드래그가 양수다.
    private var openingDirection: CGFloat {
        edge == .leading ? 1 : -1
    }

    private var sidebarAlignment: Alignment {
        edge == .leading ? .leading : .trailing
    }

    private var resolvedWidth: CGFloat {
        SidebarMetrics.resolvedWidth(width, containerWidth: containerWidth)
    }

    /// 현재 드러난 사이드바 폭. 0이면 닫힘, `resolvedWidth`면 완전히 열린 상태다.
    private var revealedWidth: CGFloat {
        let openWidth = resolvedWidth
        let baseWidth = isPresented ? openWidth : 0

        return min(openWidth, max(0, baseWidth + dragTranslation * openingDirection))
    }

    private var isRevealing: Bool {
        revealedWidth > 0
    }

    private var revealRatio: CGFloat {
        resolvedWidth > 0 ? revealedWidth / resolvedWidth : 0
    }

    private var contentCornerRadius: CGFloat {
        SidebarMetrics.contentCornerRadius * revealRatio
    }

    private var sidebarAnimation: Animation {
        accessibilityReduceMotion ? .easeInOut(duration: 0.18) : .interpolatingSpring(stiffness: 300, damping: 30)
    }
}

/// 가장 가까운 상위 `UIScrollView`의 방향 고정을 켜는 보이지 않는 뷰.
private struct SidebarScrollAxisLocker: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)

        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        // SwiftUI가 뷰를 계층에 붙인 뒤에야 상위 스크롤 뷰를 찾을 수 있으므로 다음 런루프에서 탐색한다.
        DispatchQueue.main.async { [weak uiView] in
            var ancestor = uiView?.superview

            while let current = ancestor {
                if let scrollView = current as? UIScrollView {
                    scrollView.isDirectionalLockEnabled = true
                    return
                }
                ancestor = current.superview
            }
        }
    }
}

#if DEBUG
#Preview("사이드바") {
    SidebarPreview()
}

private struct SidebarPreview: View {
    @State private var isPresented = false

    var body: some View {
        NavigationView {
            Button("사이드바 열기") { isPresented = true }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(uiColor: .systemBackground))
                .navigationTitle("본문")
                .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(.stack)
        .sidebar(isPresented: $isPresented) {
            List(1...20, id: \.self) { Text("항목 \($0)") }
                .listStyle(.plain)
                .sidebarScrollAxisLocked()
        }
    }
}
#endif
#endif
