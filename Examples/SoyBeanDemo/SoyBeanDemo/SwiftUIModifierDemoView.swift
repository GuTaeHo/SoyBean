import SoyBean
import SwiftUI
import UIKit

/// 흔들림·로딩 표시·햅틱 모디파이어를 옵션별로 실행한다.
struct SwiftUIModifierDemoView: View {
    var body: some View {
        CommonDemoPage {
            CommonDemoListCard {
                CommonDemoLink("흔들림", symbol: "waveform.path") {
                    CommonDemoPage {
                        ShakeSection()
                        CommonDemoCodeCard(code: #"Text("흔들리는 대상").shake(amount: shakeAmount)"#)
                    }
                    .navigationTitle("흔들림")
                }
                CommonDemoLink("로딩 표시", symbol: "hourglass") {
                    CommonDemoPage {
                        IndicatorSection()
                        CommonDemoCodeCard(code: #"""
                            content.indicator(isLoading: isLoading, indicatorType: indicatorType)
                            """#)
                    }
                    .navigationTitle("로딩 표시")
                }
                CommonDemoLink("햅틱 유형", symbol: "hand.tap") {
                    CommonDemoPage {
                        HapticManagerSection()
                        CommonDemoCodeCard(code: #"HapticManager.shared.start(.impact(.medium))"#)
                    }
                    .navigationTitle("햅틱 유형")
                }
                CommonDemoLink("컨트롤 햅틱", symbol: "switch.2") {
                    CommonDemoPage {
                        HapticModifierSection()
                        CommonDemoCodeCard(code: #"""
                            Stepper("단계", value: $level, in: 1...5)
                                .controlValueHaptics(value: level)
                            """#)
                    }
                    .navigationTitle("컨트롤 햅틱")
                }
            }
        }
        .navigationTitle("흔들림·로딩·햅틱")
    }
}

// MARK: - 흔들림

/// `shake(amount:)`의 흔들림 폭과 애니메이션 시간을 비교한다.
private struct ShakeSection: View {
    private enum Metrics {
        static let amountRange: ClosedRange<Double> = 2...20
        static let durationRange: ClosedRange<Double> = 0.1...1
    }

    @State private var targetAmount = 6.0
    @State private var duration = 0.45
    @State private var usesValidationShake = false
    @State private var shakeAmount = 0.0

    var body: some View {
        CommonDemoCard("shake(amount:)", footer: "누를 때마다 같은 방향으로 시작해 좌우로 세 번 흔들립니다.", runButton: .init(title: "흔들기", action: shake)) {
            Text("흔들리는 대상")
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(Capsule().fill(Color.red.opacity(0.15)))
                .frame(maxWidth: .infinity)
                .shake(amount: shakeAmount)

            Stepper(value: $targetAmount, in: Metrics.amountRange, step: 2) {
                LabeledValueRow(title: "흔들림 값", value: "\(Int(targetAmount))")
            }

            Toggle("Animation.validationShake 사용", isOn: $usesValidationShake)

            if !usesValidationShake {
                Slider(value: $duration, in: Metrics.durationRange) {
                    Text("시간")
                }
                LabeledValueRow(title: "linear 시간", value: String(format: "%.2f초", duration))
            }
        }
    }

    private func shake() {
        withAnimation(animation) {
            shakeAmount = shakeAmount == 0 ? targetAmount : 0
        }
    }

    private var animation: Animation {
        usesValidationShake ? .validationShake : .linear(duration: duration)
    }
}

// MARK: - 로딩 표시

/// `indicator(isLoading:indicatorType:)`의 옵션을 비교한다.
private struct IndicatorSection: View {
    private enum Metrics {
        static let loadingNanoseconds: UInt64 = 2_000_000_000
    }

    private static let indicatorTypes: [ViewIndicatorType] = [
        .roundLoading, .blurOnly, .topBar, .skeleton, .fadingDotsCapSule
    ]

    @State private var isLoading = false
    @State private var indicatorType = ViewIndicatorType.roundLoading

    var body: some View {
        CommonDemoCard("indicator", footer: "blurOnly는 진행 표시 없이 흐림과 입력 차단만 적용한다.", runButton: .init(title: "2초 동안 로딩", isDisabled: isLoading) {
            Task { await loadBriefly() }
        }) {
            Text("로딩 표시 영역")
                .font(.caption)
                .foregroundStyle(.secondary)

            ReadingListPreview()
                .indicator(isLoading: isLoading, indicatorType: indicatorType)
                .overlay {
                    Rectangle()
                        .strokeBorder(.secondary.opacity(0.6), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }

            HStack {
                Text("로딩 종류")
                Spacer()
                Menu {
                    Picker("로딩 종류", selection: $indicatorType) {
                        ForEach(Self.indicatorTypes, id: \.self) { type in
                            Text(type.demoTitle).tag(type)
                        }
                    }
                } label: {
                    Label(indicatorType.demoTitle, systemImage: "chevron.down")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .modifier(DemoGlassCapsule())
                }
                .accessibilityLabel("로딩 종류")
                .accessibilityValue(indicatorType.demoTitle)
            }

            Toggle("로딩 중", isOn: $isLoading)
        }
    }

    @MainActor
    private func loadBriefly() async {
        isLoading = true
        defer { isLoading = false }

        try? await Task.sleep(nanoseconds: Metrics.loadingNanoseconds)
    }
}

/// 읽기 목록의 문서 정보와 저장·상세 동작을 로딩 예제로 표시한다.
private struct ReadingListPreview: View {
    @State private var isSaved = false
    @State private var isExpanded = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("읽기 목록", systemImage: "books.vertical")
                .font(.caption)
                .foregroundStyle(.secondary)

            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 12) { documentDetails }
            } else {
                HStack(spacing: 12) { documentDetails }
            }

            if isExpanded {
                Text("버튼에는 동작을 설명하는 이름을 붙이고, 글자가 커지면 썸네일과 본문을 세로로 배치합니다.")
                    .font(.subheadline)
            }

            Divider()
            HStack {
                Button(isExpanded ? "요약 접기" : "요약 보기") { isExpanded.toggle() }
                Spacer()
                Button {
                    isSaved.toggle()
                } label: {
                    Label(isSaved ? "저장됨" : "저장", systemImage: isSaved ? "bookmark.fill" : "bookmark")
                }
            }
            .font(.subheadline)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var documentDetails: some View {
        Image(systemName: "book.closed")
            .font(.title)
            .frame(width: 56, height: 68)
            .background(.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
            .accessibilityHidden(true)

        VStack(alignment: .leading, spacing: 4) {
            Text("모바일 접근성 가이드")
                .font(.headline)
            Text("큰 글자와 화면 읽기 기능을 고려한 인터페이스 설계")
                .font(.subheadline)
            Text("디자인 팀 · 읽기 4분")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

private extension ViewIndicatorType {
    var demoTitle: String {
        switch self {
        case .roundLoading: return "기본 원형"
        case .blurOnly: return "흐림만"
        case .topBar: return "상단 진행선"
        case .skeleton: return "스켈레톤"
        case .fadingDotsCapSule: return "중앙 캡슐"
        }
    }
}

// MARK: - HapticManager

/// `HapticManager.shared.start(_:)`의 모든 유형을 실행한다.
private struct HapticManagerSection: View {
    private enum Kind: String, CaseIterable {
        case impact = "충격"
        case notification = "알림"
        case selection = "선택"
    }

    @State private var kind = Kind.impact
    @State private var impact = UIImpactFeedbackGenerator.FeedbackStyle.medium
    @State private var notification = UINotificationFeedbackGenerator.FeedbackType.success

    private let impactStyles: [(String, UIImpactFeedbackGenerator.FeedbackStyle)] = [
        ("light", .light), ("medium", .medium), ("heavy", .heavy), ("soft", .soft), ("rigid", .rigid),
    ]
    private let notificationTypes: [(String, UINotificationFeedbackGenerator.FeedbackType)] = [
        ("success", .success), ("warning", .warning), ("error", .error),
    ]

    var body: some View {
        CommonDemoCard("HapticManager", footer: "햅틱은 실제 기기에서만 느낄 수 있다.", runButton: .init(title: "햅틱 실행", action: playHaptic)) {
            Picker("햅틱 유형", selection: $kind) {
                ForEach(Kind.allCases, id: \.self) { kind in
                    Text(kind.rawValue).tag(kind)
                }
            }
            .demoPickerStyle()

            if kind == .impact {
                stylePicker("충격 스타일", selection: $impact, items: impactStyles)
            } else if kind == .notification {
                stylePicker("알림 종류", selection: $notification, items: notificationTypes)
            }

        }
    }

    private func playHaptic() {
        switch kind {
        case .impact: HapticManager.shared.start(.impact(impact))
        case .notification: HapticManager.shared.start(.notification(notification))
        case .selection: HapticManager.shared.start(.selection)
        }
    }

    private func stylePicker<Value: Hashable>(
        _ title: String,
        selection: Binding<Value>,
        items: [(String, Value)]
    ) -> some View {
        HStack {
            Text(title)
            Spacer()
            Picker(title, selection: selection) {
                ForEach(items, id: \.1) { name, value in
                    Text(name).tag(value)
                }
            }
            .pickerStyle(.menu)
        }
    }
}

// MARK: - 햅틱 모디파이어

/// 얼럿 표시와 컨트롤 값 변경에 햅틱을 연결한다.
private struct HapticModifierSection: View {
    @State private var isAlertPresented = false
    @State private var level = 3
    @State private var isEnabled = true

    var body: some View {
        CommonDemoCard("alertPresentationHaptics · controlValueHaptics", footer: "스테퍼와 토글 값이 변경될 때마다 선택 햅틱이 실행된다.", runButton: .init(title: "경고 얼럿 표시") { isAlertPresented = true }) {
            Stepper("단계 \(level)", value: $level, in: 1...5)
                .controlValueHaptics(value: level)

            Toggle("토글", isOn: $isEnabled)
                .controlValueHaptics(value: isEnabled)
        }
        .alert("알림", isPresented: $isAlertPresented) {
            Button("확인", role: .cancel) { }
        } message: {
            Text("얼럿이 표시될 때 경고 햅틱이 실행된다.")
        }
        .alertPresentationHaptics(isPresented: isAlertPresented)
    }
}
