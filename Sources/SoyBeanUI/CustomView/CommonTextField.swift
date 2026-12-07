#if os(iOS)
import SwiftUI
import UIKit

/// 일반 텍스트, 비밀번호 또는 여러 줄 텍스트를 편집하는 입력란이다.
public struct CommonTextField<Field: Hashable>: View {
    /// 입력 형식과 비밀번호 표시 버튼의 사용 여부를 결정한다.
    public enum Kind {
        /// 한 줄 텍스트를 입력한다.
        case text
        /// 비밀번호를 입력하고 표시 여부를 전환한다.
        case password
        /// 여러 줄 텍스트를 입력한다.
        case multiline
    }

    private let placeholder: String
    @Binding private var text: String
    private let kind: Kind
    private let field: Field
    private let externalFocus: FocusState<Field?>.Binding?
    private let isInvalid: Bool

    @Environment(\.isEnabled) private var isEnabled
    @FocusState private var localFocus: Field?
    @State private var showsPassword = false
    private let transitionAnimation = Animation.easeInOut(duration: 0.2)

    /// 지정한 식별자로 폼의 포커스 상태와 연동하는 입력란을 생성한다.
    /// - Parameters:
    ///   - focus: 상위 뷰의 포커스 바인딩. `nil`이면 입력란에서 포커스를 관리한다.
    ///   - isInvalid: 검증 실패 테두리를 표시할지 결정한다.
    public init(
        _ placeholder: String,
        text: Binding<String>,
        kind: Kind = .text,
        field: Field,
        focus: FocusState<Field?>.Binding?,
        isInvalid: Bool = false
    ) {
        self.placeholder = placeholder
        _text = text
        self.kind = kind
        self.field = field
        externalFocus = focus
        self.isInvalid = isInvalid
    }

    private var focus: FocusState<Field?>.Binding { externalFocus ?? $localFocus }
    private var isFocused: Bool { focus.wrappedValue == field }

    /// 현재 입력 형식과 포커스 상태에 맞는 입력란을 표시한다.
    public var body: some View {
        if externalFocus == nil {
            input.focusedValue(\.commonTextFieldDismissKeyboard, { localFocus = nil })
        } else {
            input
        }
    }

    private var input: some View {
        Group {
            if kind == .multiline {
                multilineInput
            } else {
                singleLineInput
            }
        }
        .background(Color(uiColor: isEnabled ? .systemBackground : .tertiarySystemFill))
        .clipShape(fieldShape)
        .overlay {
            fieldShape
                .strokeBorder(borderColor, lineWidth: isFocused && isEnabled ? 2 : 1)
                .allowsHitTesting(false)
        }
        .animation(transitionAnimation, value: isFocused)
        .animation(transitionAnimation, value: isEnabled)
        .animation(transitionAnimation, value: text.isEmpty)
        .onChange(of: text.isEmpty) { isEmpty in
            if isEmpty { showsPassword = false }
        }
    }

    private var fieldShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 24, style: kind == .multiline ? .continuous : .circular)
    }

    private var singleLineInput: some View {
        HStack(spacing: 8) {
            Group {
                if kind == .password && !showsPassword {
                    SecureField(placeholder, text: $text)
                } else if kind == .password {
                    TextField(placeholder, text: $text)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                } else {
                    TextField(placeholder, text: $text)
                }
            }
            .focused(focus, equals: field)
            .textFieldStyle(.plain)

            if showsClearButton {
                clearButton.transition(.opacity.combined(with: .scale(scale: 0.8)))
            }

            if kind == .password && !text.isEmpty {
                accessory(showsPassword ? "비밀번호 숨기기" : "비밀번호 표시", symbol: showsPassword ? "eye.slash" : "eye") {
                    let restoresFocus = isFocused
                    showsPassword.toggle()

                    if restoresFocus {
                        Task { @MainActor in
                            await Task.yield()
                            focus.wrappedValue = field
                        }
                    }
                }
                .frame(width: 20, height: 20)
                .transition(.opacity.combined(with: .scale(scale: 0.8)))
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, 12)
        .frame(height: 48)
    }

    private var multilineInput: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $text)
                .focused(focus, equals: field)
                .accessibilityLabel(placeholder)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .padding(.trailing, 28)

            if text.isEmpty {
                Text(placeholder)
                    .foregroundColor(Color(uiColor: .placeholderText))
                    .padding(.leading, 14)
                    .padding(.top, 12)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }

            HStack {
                Spacer(minLength: 0)
                if showsClearButton {
                    clearButton
                        .frame(width: 28, height: 28)
                        .transition(.opacity.combined(with: .scale(scale: 0.8)))
                }
            }
            .padding(.top, 8)
            .padding(.trailing, 8)
        }
        .frame(height: 120)
    }

    private var showsClearButton: Bool { isEnabled && isFocused && !text.isEmpty }

    private var clearButton: some View {
        accessory("입력 내용 지우기", symbol: "xmark.circle.fill") { text.removeAll() }
    }

    private var borderColor: Color {
        if isInvalid { return .red }

        return isFocused && isEnabled ? .primary : .secondary.opacity(0.35)
    }

    private func accessory(_ label: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .foregroundColor(.secondary)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

public extension CommonTextField where Field == Bool {
    /// 포커스를 자체 관리하는 한 줄 입력란을 생성한다.
    init(_ placeholder: String, text: Binding<String>) {
        self.init(placeholder, text: text, field: true, focus: nil)
    }
}

private struct CommonTextFieldDismissKeyboardKey: FocusedValueKey {
    typealias Value = () -> Void
}

public extension FocusedValues {
    /// 자체 포커스를 관리하는 입력란의 키보드를 닫는다.
    var commonTextFieldDismissKeyboard: (() -> Void)? {
        get { self[CommonTextFieldDismissKeyboardKey.self] }
        set { self[CommonTextFieldDismissKeyboardKey.self] = newValue }
    }
}
#endif
