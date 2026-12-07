import SoyBean
import SwiftUI
import UIKit

/// `ValidationFeedback`·`keyboardAdaptive`·`contentMaxWidth`를 한 폼에서 조합한다.
struct ValidationFormDemoView: View {
    private enum Metrics {
        static let fieldSpacing: CGFloat = 16
        static let shakeAmount: Double = 6
        static let minimumPasswordLength = 8
        static let maxWidthOptions: [CGFloat] = [320, 480, 744]
    }

    @State private var showsOptions = false
    @State private var values: [FormField: String] = [:]
    @State private var invalidFields: Set<FormField> = []
    @State private var feedback = ValidationFeedback<FormField>()
    @State private var usesKeyboardAdaptive = true
    @State private var isIgnoreSafeArea = true
    @State private var keyboardPadding: CGFloat = 0
    @State private var maxWidth: CGFloat = 480
    @State private var resultMessage: String?
    @FocusState private var focusedField: FormField?

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: Metrics.fieldSpacing) {
                    CommonDemoCard("입력", runButton: .init(title: "제출", action: submit)) {
                        ForEach(FormField.allCases) { field in
                            fieldView(field)
                        }
                    }
                    CommonDemoCodeCard(code: #"form.scrollsToValidationField($feedback.scrollTarget, proxy: proxy)"#)
                }
                .padding()
                .contentMaxWidth(maxWidth)
            }
            .scrollsToValidationField($feedback.scrollTarget, proxy: proxy)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(spacing: 0) {
                    if let resultMessage {
                        Text(resultMessage)
                            .font(.footnote)
                            .padding(.top, 8)
                    }
                    if focusedField != nil {
                        CommonDemoActionBar(title: "닫기", maxWidth: maxWidth) { focusedField = nil }
                    }
                }
            }
            .modifier(KeyboardAdaptiveOption(
                isEnabled: usesKeyboardAdaptive,
                padding: keyboardPadding,
                isIgnoreSafeArea: isIgnoreSafeArea
            ))
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .sidebar(
            isPresented: $showsOptions,
            width: 360,
            edge: .trailing,
            background: Color(uiColor: .systemGroupedBackground)
        ) {
            ScrollView {
                VStack(spacing: 0) {
                    CommonDemoSidebarHeader(title: "레이아웃·키보드 옵션") { showsOptions = false }
                    optionsView.padding(16)
                }
            }
            .sidebarScrollAxisLocked()
            .accessibilityAction(.escape) { showsOptions = false }
        }
        .onChange(of: showsOptions) { if $0 { focusedField = nil } }
        .demoSidebarButton("레이아웃·키보드 옵션") { showsOptions.toggle() }
        .navigationTitle("폼 검증")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - 구성

    private var optionsView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("빈 항목이나 형식이 틀린 항목을 두고 제출하면 첫 번째 오류 항목으로 스크롤·포커스하고 흔든다.")
                .font(.footnote)
                .foregroundColor(.secondary)

            Picker("contentMaxWidth", selection: $maxWidth) {
                ForEach(Metrics.maxWidthOptions, id: \.self) { width in
                    Text("\(Int(width))").tag(width)
                }
            }
            .demoPickerStyle()

            Text("`contentMaxWidth`는 regular 너비(iPad 등)에서만 적용된다.")
                .font(.caption)
                .foregroundColor(.secondary)

            Toggle("keyboardAdaptive 사용", isOn: $usesKeyboardAdaptive)
            Toggle("isIgnoreSafeArea", isOn: $isIgnoreSafeArea)
                .disabled(!usesKeyboardAdaptive)
            Stepper(value: $keyboardPadding, in: 0...48, step: 8) {
                LabeledValueRow(title: "기본 하단 여백", value: "\(Int(keyboardPadding))")
            }
            .disabled(!usesKeyboardAdaptive)
        }
    }

    private func fieldView(_ field: FormField) -> some View {
        let isInvalid = invalidFields.contains(field)
        let isShaking = !feedback.shakeTrigger(for: field).isMultiple(of: 2)

        return VStack(alignment: .leading, spacing: 4) {
            Text(field.title).font(.subheadline)
            CommonTextField(
                field.placeholder,
                text: binding(for: field),
                kind: field.isSecure ? .password : .text,
                field: field,
                focus: $focusedField,
                isInvalid: isInvalid
            )
            .keyboardType(field.keyboardType)
            .textInputAutocapitalization(.never)
            .shake(amount: isShaking ? Metrics.shakeAmount : 0)

            if isInvalid {
                Text(field.errorMessage)
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
        .validationFieldID(field)
    }

    private func binding(for field: FormField) -> Binding<String> {
        Binding(
            get: { values[field, default: ""] },
            set: { values[field] = $0 }
        )
    }

    // MARK: - 검증

    private func submit() {
        let invalid = FormField.allCases.filter { !isValid($0) }

        invalidFields = Set(invalid)

        guard let firstInvalid = invalid.first else {
            focusedField = nil
            resultMessage = "모든 항목이 유효합니다."
            return
        }

        resultMessage = "\(invalid.count)개 항목을 확인하세요."
        withAnimation(.validationShake) {
            feedback.markFailure(firstInvalid)
        }
        focusedField = firstInvalid
        HapticManager.shared.start(.notification(.error))
    }

    private func isValid(_ field: FormField) -> Bool {
        let value = values[field, default: ""].trimmingCharacters(in: .whitespacesAndNewlines)

        switch field {
        case .name, .address:
            return !value.isEmpty
        case .email:
            return value.contains("@") && value.contains(".")
        case .phone:
            return value.count >= 10 && value.allSatisfy(\.isNumber)
        case .password:
            return value.count >= Metrics.minimumPasswordLength
        }
    }
}

// MARK: - 입력 항목

/// 검증 대상 입력 항목이다.
private enum FormField: CaseIterable, Identifiable {
    case name
    case email
    case phone
    case address
    case password

    var id: Self { self }

    var title: String {
        switch self {
        case .name: return "이름"
        case .email: return "이메일"
        case .phone: return "휴대폰 번호"
        case .address: return "주소"
        case .password: return "비밀번호"
        }
    }

    var placeholder: String {
        switch self {
        case .name: return "홍길동"
        case .email: return "name@example.com"
        case .phone: return "숫자만 입력"
        case .address: return "도로명 주소"
        case .password: return "8자 이상"
        }
    }

    var errorMessage: String {
        switch self {
        case .name: return "이름을 입력하세요."
        case .email: return "이메일 형식이 아닙니다."
        case .phone: return "10자리 이상의 숫자를 입력하세요."
        case .address: return "주소를 입력하세요."
        case .password: return "8자 이상 입력하세요."
        }
    }

    var keyboardType: UIKeyboardType {
        switch self {
        case .email: return .emailAddress
        case .phone: return .numberPad
        case .name, .address, .password: return .default
        }
    }

    var isSecure: Bool { self == .password }
}

// MARK: - 키보드 대응 옵션

/// `keyboardAdaptive` 적용 여부를 전환한다.
private struct KeyboardAdaptiveOption: ViewModifier {
    let isEnabled: Bool
    let padding: CGFloat
    let isIgnoreSafeArea: Bool

    func body(content: Content) -> some View {
        if isEnabled {
            // SwiftUI 기본 키보드 회피와 겹치지 않도록 기본 회피를 끄고 모디파이어의 여백만 적용한다.
            content
                .keyboardAdaptive(padding, isIgnoreSafeArea: isIgnoreSafeArea)
                .ignoresSafeArea(.keyboard, edges: .bottom)
        } else {
            content
        }
    }
}
