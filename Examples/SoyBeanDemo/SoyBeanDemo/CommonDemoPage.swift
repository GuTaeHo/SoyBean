import SoyBean
import SwiftUI

/// 섹션 배경과 입력란에 적용하는 기본 모서리 반경이다.
enum DemoMetrics {
    static let cornerRadius: CGFloat = 24
    /// `contentMaxWidth()`의 기본값과 같은 iPad 콘텐츠 최대 너비다.
    static let contentMaxWidth: CGFloat = 744
}

/// 데모 목록과 상세 카드의 여백, 배경과 iPad 콘텐츠 너비를 통일한다.
struct CommonDemoPage<Content: View>: View {
    @FocusedValue(\.commonTextFieldDismissKeyboard) private var dismissKeyboard
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                content
            }
            .padding(16)
            .contentMaxWidth()
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let dismissKeyboard { CommonDemoActionBar(title: "닫기", action: dismissKeyboard) }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// 한 기능의 설정과 실행 결과를 같은 표면에 표시한다.
struct CommonDemoCard<Content: View>: View {
    @ScaledMetric(relativeTo: .body) private var cornerRadius = DemoMetrics.cornerRadius
    private let title: String?
    private let runButton: CommonDemoRunButton?
    private let footer: String?
    private let content: Content

    init(_ title: String? = nil, footer: String? = nil, runButton: CommonDemoRunButton? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.runButton = runButton
        self.footer = footer
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let title {
                HStack {
                    Text(title)
                        .font(.headline)
                        .accessibilityAddTraits(.isHeader)
                    if let runButton {
                        Spacer()
                        runButton
                    }
                }
            }

            content

            if let footer {
                Text(footer)
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

/// 섹션의 단일 실행 동작을 재생 아이콘으로 표시한다.
struct CommonDemoRunButton: View {
    let title: String
    var isDisabled = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: "play.fill")
                .labelStyle(.iconOnly)
        }
        .disabled(isDisabled)
        .demoGlassAction()
        .fixedSize()
    }
}

/// 목록 항목 사이에만 구분선을 배치한다.
@resultBuilder
enum DemoListBuilder {
    static func buildPartialBlock<First: View>(first: First) -> First { first }

    @ViewBuilder
    static func buildPartialBlock<Rows: View, Row: View>(accumulated: Rows, next: Row) -> some View {
        accumulated
        Divider()
            .opacity(0.5)
            .padding(.horizontal, 8)
            .accessibilityHidden(true)
        next
    }
}

/// 기능 목록을 공통 섹션 배경에 표시한다.
struct CommonDemoListCard<Rows: View>: View {
    private let title: String?
    private let rows: Rows

    init(_ title: String? = nil, @DemoListBuilder rows: () -> Rows) {
        self.title = title
        self.rows = rows()
    }

    var body: some View {
        CommonDemoCard(title) { rows }
    }
}

/// 기능 목록에서 심볼과 제목, 선택적인 설명을 탭해 상세로 이동한다.
struct CommonDemoLink<Destination: View>: View {
    private let title: String
    private let symbol: String?
    private let detail: String?
    private let destination: () -> Destination

    init(
        _ title: String,
        symbol: String? = nil,
        detail: String? = nil,
        @ViewBuilder destination: @escaping () -> Destination
    ) {
        self.title = title
        self.symbol = symbol
        self.detail = detail
        self.destination = destination
    }

    var body: some View {
        NavigationLink(destination: destination()) {
            HStack(spacing: 12) {
                if let symbol {
                    Image(systemName: symbol)
                        .font(.headline)
                        .foregroundColor(Color(uiColor: .label))
                        .frame(width: 40, height: 40)
                        .background(Color(uiColor: .label).opacity(0.12), in: Circle())
                        .accessibilityHidden(true)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.body.weight(.semibold))
                    if let detail {
                        Text(detail).font(.subheadline).foregroundColor(.secondary)
                    }
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.secondary)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// 액션을 고유 너비로 오른쪽에 모으고 한 줄에 맞지 않으면 세로로 배치한다.
struct CommonDemoActions<Content: View>: View {
    @Environment(\.sizeCategory) private var sizeCategory
    @ViewBuilder let content: Content

    var body: some View {
        Group {
            if #available(iOS 16, *) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) { content }.fixedSize(horizontal: true, vertical: false)
                    VStack(alignment: .trailing, spacing: 4) { content }
                }
            } else if sizeCategory.isAccessibilityCategory {
                VStack(alignment: .trailing, spacing: 4) { content }
            } else {
                HStack(spacing: 8) { content }
            }
        }
        .demoGlassAction()
    }
}

/// 큰 글자에서는 메뉴로 전환해 긴 선택 항목을 그대로 표시한다.
private struct DemoPickerStyle: ViewModifier {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func body(content: Content) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            content.pickerStyle(.menu)
        } else {
            content.pickerStyle(.segmented)
        }
    }
}

/// 작은 캡슐 주위의 투명한 여백까지 버튼의 터치 영역에 포함한다.
private struct DemoGlassButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(configuration.role == .destructive ? .red : .primary)
            .modifier(DemoGlassCapsule())
            .opacity(isEnabled ? (configuration.isPressed ? 0.7 : 1) : 0.45)
    }
}

/// 버튼과 메뉴 레이블에 공통 캡슐 배경과 터치 영역을 적용한다.
struct DemoGlassCapsule: ViewModifier {
    func body(content: Content) -> some View {
        let label = content
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)

        Group {
            #if compiler(>=6.2)
            if #available(iOS 26, *) {
                label.glassEffect(.regular.interactive(), in: Capsule())
            } else {
                label.background(.thinMaterial, in: Capsule())
                    .overlay(Capsule().strokeBorder(.secondary.opacity(0.3)))
            }
            #else
            label.background(.thinMaterial, in: Capsule())
                .overlay(Capsule().strokeBorder(.secondary.opacity(0.3)))
            #endif
        }
        .frame(minWidth: 44, minHeight: 44)
        .contentShape(Rectangle())
    }
}

/// 스크롤 위치와 키보드 높이에 맞춰 화면 하단에 주요 실행 버튼을 유지한다.
struct CommonDemoActionBar: View {
    let title: String
    /// 버튼이 본문 카드의 오른쪽 끝에 맞도록 본문과 같은 최대 너비를 전달한다.
    var maxWidth = DemoMetrics.contentMaxWidth
    let action: () -> Void

    var body: some View {
        CommonDemoActions {
            Button(title, action: action)
        }
        .padding(.horizontal, 16)
        .contentMaxWidth(maxWidth)
    }
}

/// 옵션 사이드바의 제목과 닫기 동작을 표시한다.
struct CommonDemoSidebarHeader: View {
    let title: String
    let dismiss: () -> Void

    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Button("완료", action: dismiss)
                .frame(minWidth: 44, minHeight: 44)
        }
        .padding(.horizontal, 16)
    }
}

extension View {
    /// 화면 오른쪽 상단에 사이드바 방향을 나타내는 버튼을 배치한다.
    func demoSidebarButton(_ title: String, edge: HorizontalEdge = .trailing, action: @escaping () -> Void) -> some View {
        toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: action) {
                    Label(title, systemImage: edge == .leading ? "sidebar.left" : "sidebar.right")
                        .labelStyle(.iconOnly)
                }
            }
        }
    }

    /// 현재 글자 크기에 맞춰 분할 컨트롤 또는 메뉴를 사용한다.
    func demoPickerStyle() -> some View {
        modifier(DemoPickerStyle())
    }

    /// 글래스 액션을 작은 캡슐로 표시하고 오른쪽 끝에 정렬한다.
    func demoGlassAction() -> some View {
        buttonStyle(DemoGlassButtonStyle())
            .font(.subheadline.weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .trailing)
    }

    /// 결과나 색상 견본의 전체 값을 길게 누르거나 VoiceOver 동작으로 복사한다.
    func demoCopyMenu(_ title: String, value: String) -> some View {
        contextMenu {
            Button {
                AppUtil.clipboard = value
            } label: {
                Label(title, systemImage: "doc.on.doc")
            }
        }
        .accessibilityAction(named: Text(title)) { AppUtil.clipboard = value }
    }
}

/// 현재 상세 화면의 Swift 사용 예시를 선택 가능한 코드로 표시한다.
struct CommonDemoCodeCard: View {
    let code: String

    var body: some View {
        CommonDemoCard("예시 코드") {
            Text(verbatim: code)
                .font(.system(.footnote, design: .monospaced))
                .textSelection(.enabled)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}

/// 표시와 복사에 사용할 항목명과 원본 결과를 보관한다.
struct DemoResult {
    let label: String?
    let value: String

    init(_ label: String?, _ value: String) {
        self.label = label
        self.value = value
    }

    var description: String {
        label.map { "\($0): \(value)" } ?? value
    }
}

/// 한 줄의 실제 너비를 측정해 긴 값은 항목명 아래에 배치한다.
struct CommonDemoResultRow: View {
    let result: DemoResult
    @State private var fitsInline = true

    var body: some View {
        Group {
            if let label = result.label {
                let title = Text(verbatim: label + ":").font(.body.weight(.semibold))
                let inline = title + Text(" ") + value

                Group {
                    if fitsInline && !result.value.contains(where: \.isNewline) {
                        inline
                    } else {
                        VStack(alignment: .leading, spacing: 2) {
                            title
                            value
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .background {
                    GeometryReader { available in
                        inline.fixedSize()
                            .background {
                                GeometryReader { ideal in
                                    Color.clear.preference(
                                        key: InlineFitKey.self,
                                        value: ideal.size.width <= available.size.width
                                    )
                                }
                            }
                            .hidden()
                    }
                }
                .onPreferenceChange(InlineFitKey.self) { fitsInline = $0 }
            } else {
                value
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private var value: Text {
        Text(verbatim: result.value.isEmpty ? "빈 문자열" : result.value)
            .font(.system(.body, design: .monospaced))
    }

    private enum InlineFitKey: PreferenceKey {
        static let defaultValue = true

        static func reduce(value: inout Bool, nextValue: () -> Bool) {
            value = value && nextValue()
        }
    }
}
