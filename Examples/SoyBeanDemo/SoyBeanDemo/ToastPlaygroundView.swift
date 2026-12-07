import SoyBean
import SwiftUI
import UIKit

/// 토스트의 호출 진입점과 표시 옵션을 조합해 실행한다.
struct ToastPlaygroundView: View {
    private enum Metrics {
        static let defaultFontSize: Double = 14
        static let fontSizeRange: ClosedRange<Double> = 10...28
        static let customDurations = Array(stride(from: 0.5, through: 15, by: 0.5))
        static let sidebarWidth: CGFloat = 360
        // `ToastView.defaultFont`는 공개되지 않아 같은 값을 둔다.
        static let defaultFont = UIFont.systemFont(ofSize: 14, weight: .medium)
    }

    private enum OptionGroup: String, CaseIterable {
        case position = "위치"
        case duration = "시간"
        case style = "스타일"
    }

    @State private var optionGroup = OptionGroup.position
    @State private var showsOptions = false
    @State private var message = ToastSample.oneLine.text
    @State private var entryPoint = ToastEntryPoint.swiftUIView
    @State private var isShowTop = false
    @State private var usesMotion = true
    @State private var motion = ToastMotion.dropFromTop
    @State private var type = ToastType.normal
    @State private var theme = ToastTheme.system
    @State private var durationOption = ToastDurationOption.short
    @State private var customSeconds = 2.0
    @State private var fontType: FontType?
    @State private var fontSize = Metrics.defaultFontSize
    @State private var usesCustomTextColor = false
    @State private var textColor = Color.orange
    @State private var lastWindowToast: ToastView?
    @State private var statusMessage: String?
    @FocusState private var focusedEditor: Bool?

    var body: some View {
        playground
            .sidebar(
                isPresented: $showsOptions,
                width: Metrics.sidebarWidth,
                edge: .trailing,
                background: Color(uiColor: .systemGroupedBackground)
            ) {
                optionsView
                    .accessibilityAction(.escape) { showsOptions = false }
            }
            .onChange(of: showsOptions) { if $0 { focusedEditor = nil } }
            .demoSidebarButton("표시 옵션 변경") { showsOptions.toggle() }
            .navigationTitle("토스트")
            .navigationBarTitleDisplayMode(.inline)
    }

    private var playground: some View {
        CommonDemoPage {
            messageSection
            CommonDemoCard("표시 옵션") {
                LabeledValueRow(title: "호출 방식", value: usesMotion ? "UIWindow" : entryPoint.title)
                LabeledValueRow(title: "위치", value: positionTitle)
                LabeledValueRow(title: "시간", value: durationTitle)
            }

            CommonDemoCodeCard(code: usesMotion ? """
                UIApplication.shared.currentWindow?.sbShowToast(
                    message: message, motion: motion, duration: duration,
                    type: type, font: font, theme: theme
                )
                """ : """
                sbShowToast(message: message, duration: duration, isShowTop: isShowTop,
                            type: type, font: font, theme: theme)
                """)
            if usesMotion, lastWindowToast != nil {
                Button("마지막 토스트 즉시 제거", role: .destructive) {
                    lastWindowToast?.removeFromSuperview()
                    lastWindowToast = nil
                }
                .demoGlassAction()
            }

            if let statusMessage { Text(statusMessage).foregroundColor(.secondary) }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if focusedEditor != nil {
                CommonDemoActionBar(title: "닫기") { focusedEditor = nil }
            }
        }
    }

    // MARK: - 섹션

    private var optionsView: some View {
        VStack(spacing: 0) {
            CommonDemoSidebarHeader(title: "표시 옵션") { showsOptions = false }

            Picker("옵션 분류", selection: $optionGroup) {
                ForEach(OptionGroup.allCases, id: \.self) { group in
                    Text(group.rawValue).tag(group)
                }
            }
            .demoPickerStyle()
            .padding(.horizontal, 16)
            .padding(.vertical, 8)

            Form {
                switch optionGroup {
                case .position:
                    entryPointSection
                case .duration:
                    durationSection
                case .style:
                    appearanceSection
                    fontSection
                }
            }
            .sidebarScrollAxisLocked()
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }

    private var messageSection: some View {
        CommonDemoCard {
            HStack {
                Text("메시지")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Menu {
                    ForEach(ToastSample.allCases) { sample in
                        Button(sample.title) { message = sample.text }
                    }
                } label: {
                    Label("예문", systemImage: "chevron.down")
                        .labelStyle(.titleAndIcon)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.primary)
                        .modifier(DemoGlassCapsule())
                }
                .fixedSize()
                Button(action: showToast) {
                    Label("토스트 표시", systemImage: "play.fill")
                }
                .labelStyle(.iconOnly)
                .demoGlassAction()
                .fixedSize()
            }

            CommonTextField("토스트 메시지", text: $message, kind: .multiline, field: true, focus: $focusedEditor)
        }
    }

    private var entryPointSection: some View {
        Section {
            Toggle("모션 사용", isOn: $usesMotion)

            if usesMotion {
                Picker("모션", selection: $motion) {
                    Text("상단 낙하").tag(ToastMotion.dropFromTop)
                    Text("중앙 펼침").tag(ToastMotion.foldAtCenter)
                }
                .demoPickerStyle()
            } else {
                Picker("진입점", selection: $entryPoint) {
                    ForEach(ToastEntryPoint.allCases) { entryPoint in
                        Text(entryPoint.title).tag(entryPoint)
                    }
                }
                .pickerStyle(.menu)
                Picker("위치", selection: $isShowTop) {
                    Text("중앙").tag(false)
                    Text("상단").tag(true)
                }
                .demoPickerStyle()
            }
        } header: {
            Text("진입점·위치")
        } footer: {
            if usesMotion {
                Text("현재 창에서 선택한 모션으로 표시합니다. 시스템의 동작 줄이기가 켜져 있으면 페이드로 표시합니다.")
            } else {
                Text(entryPoint.footer)
            }
        }
    }

    private var appearanceSection: some View {
        Section {
            Picker("유형", selection: $type) {
                Text("일반").tag(ToastType.normal)
                Text("긍정").tag(ToastType.positive)
                Text("부정").tag(ToastType.negative)
            }
            .demoPickerStyle()

            Picker("테마", selection: $theme) {
                Text("시스템").tag(ToastTheme.system)
                Text("라이트").tag(ToastTheme.light)
                Text("다크").tag(ToastTheme.dark)
            }
            .demoPickerStyle()
            .disabled(type != .normal)

            Toggle("글자색 직접 지정", isOn: $usesCustomTextColor)
                .disabled(!usesMotion || type != .normal)

            if usesCustomTextColor && usesMotion && type == .normal {
                ColorPicker("글자색", selection: $textColor, supportsOpacity: false)
            }
        } header: {
            Text("유형·테마")
        } footer: {
            Text("글자색은 위치 탭에서 모션을 켠 일반 토스트에 지정할 수 있습니다. 긍정·부정 토스트는 민트·로즈 배경과 검정 글자를 사용합니다.")
        }
    }

    private var durationSection: some View {
        Section {
            Picker("지속 시간", selection: $durationOption) {
                ForEach(ToastDurationOption.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
            .demoPickerStyle()

            if durationOption == .custom {
                Picker("표시 시간", selection: $customSeconds) {
                    ForEach(Metrics.customDurations, id: \.self) { seconds in
                        Text(String(format: "%.1f초", seconds)).tag(seconds)
                    }
                }
                .pickerStyle(.wheel)
                .frame(height: 108)
                .clipped()
            }
        } header: {
            Text("지속 시간")
        } footer: {
            Text("`.infinity`는 토스트의 닫기 버튼을 누를 때까지 표시한다.")
        }
    }

    private var fontSection: some View {
        Section("폰트") {
            Picker("서체", selection: $fontType) {
                Text("기본 (14pt Medium)").tag(FontType?.none)
                ForEach(FontType.allCases, id: \.self) { fontType in
                    Text(fontType.rawValue).tag(FontType?.some(fontType))
                }
            }
            .pickerStyle(.menu)

            if fontType != nil {
                Stepper(value: $fontSize, in: Metrics.fontSizeRange, step: 2) {
                    LabeledValueRow(title: "크기", value: "\(Int(fontSize))pt")
                }
            }
        }
    }

    private var positionTitle: String {
        if usesMotion { return motion == .dropFromTop ? "상단 낙하" : "중앙 펼침" }

        return isShowTop ? "상단" : "중앙"
    }

    private var durationTitle: String {
        durationOption == .custom ? String(format: "%.1f초", customSeconds) : durationOption.title
    }

    // MARK: - 실행

    private var duration: ToastDuration {
        switch durationOption {
        case .short: return .short
        case .long: return .long
        case .custom: return .custom(customSeconds)
        case .infinity: return .infinity
        }
    }

    private var font: UIFont {
        guard let fontType else { return Metrics.defaultFont }

        // 등록되지 않은 폰트는 같은 크기의 시스템 폰트로 대체된다.
        return .custom(type: fontType, size: fontSize)
    }

    private func showToast() {
        focusedEditor = nil
        statusMessage = nil

        if usesMotion {
            showWindowToast()
            return
        }

        switch entryPoint {
        case .swiftUIView:
            sbShowToast(
                message: message,
                duration: duration,
                isShowTop: isShowTop,
                type: type,
                font: font,
                theme: theme
            )
        case .uiView:
            guard let view = UIApplication.shared.topViewController?.view else {
                reportMissingPresenter()
                return
            }

            view.sbShowToast(
                message: message,
                duration: duration,
                isShowTop: isShowTop,
                type: type,
                font: font,
                theme: theme
            )
        case .uiViewController:
            guard let viewController = UIApplication.shared.topViewController else {
                reportMissingPresenter()
                return
            }

            viewController.sbShowToast(
                message: message,
                duration: duration,
                isShowTop: isShowTop,
                type: type,
                font: font,
                theme: theme
            )
        }
    }

    private func showWindowToast() {
        guard let window = UIApplication.shared.currentWindow else {
            reportMissingPresenter()
            return
        }

        let toast = window.sbShowToast(
            message: message,
            motion: motion,
            duration: duration,
            type: type,
            font: font,
            theme: theme
        )

        if usesCustomTextColor && type == .normal { toast.textColor = UIColor(textColor) }

        let observer = ToastRemovalObserver()
        observer.onRemoval = { [weak toast, lastToast = $lastWindowToast] in
            if lastToast.wrappedValue === toast { lastToast.wrappedValue = nil }
        }
        toast.addSubview(observer)
        lastWindowToast = toast
    }

    private func reportMissingPresenter() {
        statusMessage = "키 윈도우나 최상위 화면을 찾을 수 없습니다."
    }
}

/// 자동 종료·닫기·직접 제거 모두 실제 토스트가 창에서 이탈할 때 상태에 반영한다.
private final class ToastRemovalObserver: UIView {
    var onRemoval: (() -> Void)?

    override func didMoveToWindow() {
        super.didMoveToWindow()

        guard window == nil else { return }

        onRemoval?()
        onRemoval = nil
    }
}

// MARK: - 옵션

/// 토스트를 호출하는 공개 API의 진입점이다.
private enum ToastEntryPoint: CaseIterable, Identifiable {
    case swiftUIView
    case uiView
    case uiViewController

    var id: Self { self }

    var title: String {
        switch self {
        case .swiftUIView: return "SwiftUI View"
        case .uiView: return "UIView"
        case .uiViewController: return "UIViewController"
        }
    }

    var footer: String {
        switch self {
        case .swiftUIView:
            return "`View.sbShowToast`를 호출한다."
        case .uiView:
            return "`UIApplication.topViewController`의 뷰에서 `UIView.sbShowToast`를 호출한다."
        case .uiViewController:
            return "`UIApplication.topViewController`에서 `UIViewController.sbShowToast`를 호출한다."
        }
    }
}

/// `ToastDuration`의 각 경우를 선택하는 옵션이다.
private enum ToastDurationOption: CaseIterable, Identifiable {
    case short
    case long
    case custom
    case infinity

    var id: Self { self }

    var title: String {
        switch self {
        case .short: return "3초"
        case .long: return "6초"
        case .custom: return "직접"
        case .infinity: return "무한"
        }
    }
}

/// 메시지 편집기에 채울 예문이다.
private enum ToastSample: CaseIterable, Identifiable {
    case oneLine
    case twoLines
    case long

    var id: Self { self }

    var title: String {
        switch self {
        case .oneLine: return "한 줄"
        case .twoLines: return "두 줄"
        case .long: return "긴 문장"
        }
    }

    var text: String {
        switch self {
        case .oneLine:
            return "저장되었습니다."
        case .twoLines:
            return "변경 사항을 저장했습니다.\n다른 기기에도 곧 반영됩니다."
        case .long:
            return "네트워크 연결이 불안정해 일정 동기화를 완료하지 못했습니다. 연결 상태를 확인한 뒤 잠시 후 다시 시도해 주세요."
        }
    }
}
