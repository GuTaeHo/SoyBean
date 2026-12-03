import SoyBean
import SwiftUI
import UIKit

/// 토스트의 호출 진입점과 표시 옵션을 조합해 실행한다.
struct ToastPlaygroundView: View {
    private enum Metrics {
        static let editorMinHeight: CGFloat = 88
        static let defaultFontSize: Double = 14
        static let fontSizeRange: ClosedRange<Double> = 10...28
        static let customSecondsRange: ClosedRange<Double> = 0.5...15
        // `ToastView.defaultFont`는 공개되지 않아 같은 값을 둔다.
        static let defaultFont = UIFont.systemFont(ofSize: 14, weight: .medium)
    }

    @State private var message = ToastSample.oneLine.text
    @State private var entryPoint = ToastEntryPoint.swiftUIView
    @State private var isShowTop = false
    @State private var usesMotion = false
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
    @FocusState private var isEditorFocused: Bool

    var body: some View {
        Form {
            messageSection
            entryPointSection
            appearanceSection
            durationSection
            fontSection
            actionSection
        }
        .navigationTitle("토스트")
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("완료") { isEditorFocused = false }
            }
        }
    }

    // MARK: - 섹션

    private var messageSection: some View {
        Section("메시지") {
            TextEditor(text: $message)
                .frame(minHeight: Metrics.editorMinHeight)
                .focused($isEditorFocused)

            HStack {
                ForEach(ToastSample.allCases) { sample in
                    Button(sample.title) { message = sample.text }
                        .buttonStyle(.bordered)
                }
            }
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
                .pickerStyle(.segmented)
            } else {
                Picker("진입점", selection: $entryPoint) {
                    ForEach(ToastEntryPoint.allCases) { entryPoint in
                        Text(entryPoint.title).tag(entryPoint)
                    }
                }
                Picker("위치", selection: $isShowTop) {
                    Text("중앙").tag(false)
                    Text("상단").tag(true)
                }
                .pickerStyle(.segmented)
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
            .pickerStyle(.segmented)

            Picker("테마", selection: $theme) {
                Text("시스템").tag(ToastTheme.system)
                Text("라이트").tag(ToastTheme.light)
                Text("다크").tag(ToastTheme.dark)
            }
            .pickerStyle(.segmented)
            .disabled(type != .normal)

            Toggle("글자색 직접 지정", isOn: $usesCustomTextColor)
                .disabled(!usesMotion || type != .normal)

            if usesCustomTextColor && usesMotion && type == .normal {
                ColorPicker("글자색", selection: $textColor, supportsOpacity: false)
            }
        } header: {
            Text("유형·테마")
        } footer: {
            Text("일반은 선택한 테마를 따릅니다. 긍정은 초록색, 부정은 빨간색 배경에 검정 글자로 표시합니다.")
        }
    }

    private var durationSection: some View {
        Section {
            Picker("지속 시간", selection: $durationOption) {
                ForEach(ToastDurationOption.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
            .pickerStyle(.segmented)

            if durationOption == .custom {
                Stepper(value: $customSeconds, in: Metrics.customSecondsRange, step: 0.5) {
                    LabeledValueRow(title: "표시 시간", value: String(format: "%.1f초", customSeconds))
                }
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

            if fontType != nil {
                Stepper(value: $fontSize, in: Metrics.fontSizeRange, step: 2) {
                    LabeledValueRow(title: "크기", value: "\(Int(fontSize))pt")
                }
            }
        }
    }

    private var actionSection: some View {
        Section {
            Button("토스트 표시", action: showToast)

            if usesMotion {
                Button("마지막 토스트 즉시 제거", role: .destructive) {
                    lastWindowToast?.removeFromSuperview()
                    lastWindowToast = nil
                }
                .disabled(lastWindowToast == nil)
            }
        } footer: {
            if let statusMessage {
                Text(statusMessage)
            }
        }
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
        isEditorFocused = false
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

        lastWindowToast = toast
    }

    private func reportMissingPresenter() {
        statusMessage = "키 윈도우나 최상위 화면을 찾을 수 없습니다."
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
