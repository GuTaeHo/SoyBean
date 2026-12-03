import SwiftUI
import UIKit

/// 모디라의 공통 입력란처럼 포커스 테두리, 지우기, 비밀번호 표시를 제공한다.
struct CommonDemoTextField<Field: Hashable>: View {
    enum Kind {
        case text, password, multiline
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
    @ScaledMetric(relativeTo: .body) private var minimumHeight: CGFloat = 48

    init(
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

    var body: some View {
        HStack(alignment: kind == .multiline ? .top : .center, spacing: 8) {
            input
                .focused(focus, equals: field)
                .textFieldStyle(.plain)

            if isEnabled && isFocused && !text.isEmpty {
                accessory("입력 내용 지우기", symbol: "xmark.circle.fill") { text.removeAll() }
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
            }
        }
        .padding(.leading, kind == .multiline ? 8 : 16)
        .padding(.trailing, 12)
        .padding(.vertical, kind == .multiline ? 6 : 0)
        .frame(minHeight: minimumHeight)
        .background(Color(uiColor: isEnabled ? .systemBackground : .tertiarySystemFill))
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(borderColor, lineWidth: isFocused && isEnabled ? 2 : 1)
                .allowsHitTesting(false)
        }
        .onChange(of: text.isEmpty) { isEmpty in
            if isEmpty { showsPassword = false }
        }
    }

    @ViewBuilder
    private var input: some View {
        switch kind {
        case .multiline:
            ZStack(alignment: .topLeading) {
                TextEditor(text: $text)
                    .accessibilityLabel(placeholder)
                if text.isEmpty {
                    Text(placeholder)
                        .foregroundColor(Color(uiColor: .placeholderText))
                        .padding(.leading, 6)
                        .padding(.top, 8)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .frame(height: max(80, minimumHeight * 1.5))
        case .password where !showsPassword:
            SecureField(placeholder, text: $text)
        case .password:
            TextField(placeholder, text: $text)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
        case .text:
            TextField(placeholder, text: $text)
        }
    }

    private var cornerRadius: CGFloat { kind == .multiline ? 24 : minimumHeight / 2 }

    private var borderColor: Color {
        if isInvalid { return .red }

        return isFocused && isEnabled ? .primary : .secondary.opacity(0.35)
    }

    private func accessory(_ label: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .foregroundColor(.secondary)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

extension CommonDemoTextField where Field == Bool {
    /// 포커스를 자체 관리하는 한 줄 입력란을 생성한다.
    init(_ placeholder: String, text: Binding<String>) {
        self.init(placeholder, text: text, field: true, focus: nil)
    }
}
