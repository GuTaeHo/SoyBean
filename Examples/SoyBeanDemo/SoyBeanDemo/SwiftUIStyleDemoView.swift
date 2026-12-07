import SoyBean
import SwiftUI
import UIKit

/// 공용 색상의 용도와 모드별 실제 값을 비교합니다.
struct PaletteDemoView: View {
    private enum Metrics {
        static let swatchSize: CGFloat = 20
    }

    var body: some View {
        CommonDemoPage {
            CommonDemoListCard("버튼과 탐색") {
                row(.primaryAction, title: "주요 버튼", usage: "확인·저장처럼 화면의 주된 실행 버튼 배경에 사용합니다.",
                    pastel: (.primaryActionPastel, "주요 작업을 안내하는 카드의 배경에 사용합니다."))
                row(.onPrimaryAction, title: "주요 버튼 글자", usage: "주요 버튼 위의 제목과 아이콘에 사용합니다.")
                row(.selectedControl, title: "선택 상태", usage: "선택된 탭의 표시선이나 켜진 스위치에 사용합니다.",
                    pastel: (.selectedControlPastel, "선택된 칩이나 목록 행의 배경에 사용합니다."))
                row(.link, title: "링크", usage: "다른 화면이나 상세 정보로 이동하는 링크에 사용합니다.",
                    pastel: (.linkPastel, "상세 화면으로 이동하는 링크 카드의 배경에 사용합니다."))
            }
            CommonDemoListCard("강조와 피드백") {
                row(.highlightBackground, title: "혜택 강조", usage: "쿠폰이나 혜택 배지 배경에 사용합니다.",
                    pastel: (.highlightPastel, "쿠폰과 혜택 안내 영역의 배경에 사용합니다."))
                row(.premiumAccent, title: "구독 강조", usage: "구독 상품이나 유료 기능을 구분하는 배지에 사용합니다.",
                    pastel: (.premiumPastel, "구독 혜택 카드와 유료 기능 안내의 배경에 사용합니다."))
                row(.warningBackground, title: "주의", usage: "진행하기 전에 확인이 필요한 상태의 배경에 사용합니다.",
                    pastel: (.warningPastel, "주의 문구가 포함된 안내 영역의 배경에 사용합니다."))
                row(.onHighlight, title: "강조 배경 글자", usage: "시안·보라·노랑 강조 배경과 연한 배경의 글자와 아이콘에 사용합니다.")
                row(.positiveAccent, title: "완료 강조", usage: "저장·처리 완료를 알리는 체크 아이콘과 상태 표시에 사용합니다.")
                row(.positiveBackground, title: "완료 배경", usage: "저장·처리 완료 토스트의 배경에 검정 글자와 함께 사용합니다.")
                row(.negativeAccent, title: "오류 강조", usage: "입력 오류 아이콘과 실패 상태의 테두리에 사용합니다.")
                row(.negativeBackground, title: "오류 배경", usage: "실패·오류 토스트의 배경에 검정 글자와 함께 사용합니다.")
            }
            CommonDemoListCard("본문과 표면") {
                row(.primaryText, title: "본문", usage: "제목과 본문처럼 먼저 읽어야 하는 내용에 사용합니다.")
                row(.secondaryText, title: "보조 글자", usage: "날짜·단위·보충 설명에 사용합니다.")
                row(.pageBackground, title: "화면 배경", usage: "목록이나 카드 뒤의 화면 전체 배경에 사용합니다.")
                row(.surface, title: "카드 배경", usage: "화면 배경 위에 놓이는 카드와 시트에 사용합니다.")
                row(.border, title: "경계선", usage: "카드 외곽과 입력 영역의 테두리에 사용합니다.")
            }
            CommonDemoCodeCard(code: #"""
                let role = SoyBeanColor.primaryAction
                let color = role.color(for: .light)
                let hex = role.hex(for: .dark)
                """#)
        }
        .navigationTitle("공용 색상표")
    }

    private func row(
        _ role: SoyBeanColor,
        title: String,
        usage: String,
        pastel: (color: SoyBeanColor, usage: String)? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            Text(role.rawValue).font(.caption.monospaced())
            Text(usage).font(.subheadline)

            if role.hex(for: .light) == role.hex(for: .dark) {
                swatch(role, scheme: .light, label: "공통")
            } else {
                swatch(role, scheme: .light, label: "라이트")
                swatch(role, scheme: .dark, label: "다크")
            }

            if let pastel {
                swatch(pastel.color, scheme: .light, label: "파스텔")
                Text(pastel.color.rawValue).font(.caption.monospaced())
                Text(pastel.usage).font(.subheadline)
            }
        }
        .padding(.vertical, 4)
    }

    private func swatch(_ role: SoyBeanColor, scheme: ColorScheme, label: String) -> some View {
        HStack {
            Circle()
                .fill(role.color(for: scheme))
                .overlay(Circle().strokeBorder(Color.secondary.opacity(0.4)))
                .frame(width: Metrics.swatchSize, height: Metrics.swatchSize)
                .accessibilityHidden(true)
            Text(label)
            Text(role.hex(for: scheme)).monospacedDigit()
        }
        .font(.caption)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .demoCopyMenu("HEX 값 복사", value: role.hex(for: scheme))
    }
}

/// 색상·폰트·텍스트 스타일 API의 입력과 결과를 비교한다.
struct SwiftUIStyleDemoView: View {
    var body: some View {
        CommonDemoPage {
            CommonDemoListCard {
                CommonDemoLink("HEX 색상", symbol: "number") {
                    CommonDemoPage {
                        HexColorSection()
                        CommonDemoCodeCard(code: #"let color = Color(hex: hex, alpha: alpha)"#)
                    }
                    .navigationTitle("HEX 색상")
                }
                CommonDemoLink("RGB 색상", symbol: "slider.horizontal.3") {
                    CommonDemoPage {
                        RGBColorSection()
                        CommonDemoCodeCard(code: #"let color = Color(red: red, green: green, blue: blue, alpha: 1)"#)
                    }
                    .navigationTitle("RGB 색상")
                }
                CommonDemoLink("텍스트 스타일", symbol: "textformat") {
                    CommonDemoPage {
                        TextStyleSection()
                        CommonDemoCodeCard(code: #"""
                            Text(text).textStyle(fontType: fontType, fontSize: fontSize,
                                                 color: color, alignment: alignment)
                            """#)
                    }
                    .navigationTitle("텍스트 스타일")
                }
                CommonDemoLink("숫자 애니메이션", symbol: "plus.forwardslash.minus") {
                    CommonDemoPage {
                        NumberAnimationSection()
                        CommonDemoCodeCard(code: #"NumberAnimationTextView(font: .custom(.IBMPlexBold, size: 32), number: number)"#)
                    }
                    .navigationTitle("숫자 애니메이션")
                }
                CommonDemoLink("안쪽 여백", symbol: "rectangle.dashed") {
                    CommonDemoPage {
                        EdgeInsetsSection()
                        CommonDemoCodeCard(code: #"content.padding(EdgeInsets(horizontal: value, vertical: value / 2))"#)
                    }
                    .navigationTitle("안쪽 여백")
                }
            }
        }
        .navigationTitle("색상·폰트·텍스트")
    }
}

// MARK: - HEX 색상

/// `Color(hex:alpha:)`와 `UIColor(hex:alpha:)`의 결과를 나란히 표시한다.
private struct HexColorSection: View {
    private enum Metrics {
        static let swatchHeight: CGFloat = 44
        static let swatchCornerRadius: CGFloat = 8
        static let uiColorHexLength = 6
    }

    @State private var hex = "#FF5733"
    @State private var alpha = 1.0

    var body: some View {
        CommonDemoCard("HEX 색상", footer: "Color는 3·6자리, UIColor는 6자리 HEX 값을 지원합니다.") {
            CommonTextField("HEX", text: $hex)
                .textInputAutocapitalization(.characters)
                .disableAutocorrection(true)

            Slider(value: $alpha, in: 0...1) {
                Text("알파")
            }

            HStack(spacing: 8) {
                swatch(title: "Color", color: Color(hex: hex, alpha: alpha))
                swatch(title: "UIColor", color: uiColor?.toSwiftUIColor)
            }

            LabeledValueRow(title: "toUIColor → toHexString", value: convertedHex)
        }
    }

    private var convertedHex: String {
        Color(hex: hex).toUIColor?.toHexString() ?? "변환 불가"
    }

    private var uiColor: UIColor? {
        let digits = hex
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")

        guard digits.count == Metrics.uiColorHexLength else { return nil }

        return UIColor(hex: digits, alpha: alpha)
    }

    private func swatch(title: String, color: Color?) -> some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: Metrics.swatchCornerRadius)
                .fill(color ?? .clear)
                .overlay(
                    RoundedRectangle(cornerRadius: Metrics.swatchCornerRadius)
                        .stroke(Color.secondary.opacity(0.3))
                )
                .frame(height: Metrics.swatchHeight)
            Text(color == nil ? "\(title) · 생성 안 함" : title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - RGB 색상

/// RGB 생성자와 `ColorConvertible` 변환, `clamped(to:)`를 확인한다.
private struct RGBColorSection: View {
    private enum Metrics {
        static let swatchSize: CGFloat = 44
        static let channelRange: ClosedRange<Double> = -0.5...1.5
    }

    @State private var red = 0.2
    @State private var green = 0.6
    @State private var blue = 1.2

    var body: some View {
        CommonDemoCard("RGB · ColorConvertible", footer: "왼쪽은 Color, 오른쪽은 UIColor입니다. 채널 값은 0~1 범위로 제한합니다.") {
            channelSlider("R", value: $red)
            channelSlider("G", value: $green)
            channelSlider("B", value: $blue)

            HStack(spacing: 8) {
                ForEach(convertibles.indices, id: \.self) { index in
                    convertibles[index].toSwiftUIColor
                        .frame(width: Metrics.swatchSize, height: Metrics.swatchSize)
                        .clipShape(Circle())
                }
            }
        }
    }

    private var convertibles: [any ColorConvertible] {
        let color = Color(red: red, green: green, blue: blue, alpha: 1)
        let uiColor = UIColor(
            r: red.clamped(to: 0...1) * 255,
            g: green.clamped(to: 0...1) * 255,
            b: blue.clamped(to: 0...1) * 255,
            a: 1
        )
        return [color, uiColor]
    }

    private func channelSlider(_ title: String, value: Binding<Double>) -> some View {
        HStack {
            Text(title)
            Slider(value: value, in: Metrics.channelRange)
            Text(String(format: "%.2f → %.2f", value.wrappedValue, value.wrappedValue.clamped(to: 0...1)))
                .font(.caption.monospacedDigit())
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - 텍스트 스타일

/// `textStyle`과 `AttributedString.styledText`에 같은 서체·크기·정렬을 적용해 비교한다.
private struct TextStyleSection: View {
    private enum Metrics {
        static let fontSizeRange: ClosedRange<Double> = 10...32
    }

    @State private var text = "SoyBean 폰트 미리보기 123"
    @State private var fontType = FontType.pretendardRegular
    @State private var fontSize = 18.0
    @State private var alignment = TextAlignment.leading
    @State private var color = Color.primary

    var body: some View {
        CommonDemoCard("미리보기") {
            VStack(alignment: .leading, spacing: 8) {
                Text("textStyle").font(.caption).foregroundColor(.secondary)
                Text(text)
                    .textStyle(fontType: fontType, fontSize: fontSize, color: color, alignment: alignment)
                    .frame(maxWidth: .infinity, alignment: frameAlignment)

                Text("AttributedString.styledText").font(.caption).foregroundColor(.secondary)
                Text(styledText)
                    .frame(maxWidth: .infinity, alignment: frameAlignment)

                Text("AttributedStringBuilder.build() → AttributedString").font(.caption).foregroundColor(.secondary)
                Text(builtText)
                    .frame(maxWidth: .infinity, alignment: frameAlignment)
            }
        }

        CommonDemoCard("텍스트 설정", footer: "멀티라인 정렬은 문구가 두 줄 이상일 때 차이가 드러난다.") {
            CommonTextField("문구", text: $text)

            HStack {
                Text("서체")
                Spacer()
                Picker("서체", selection: $fontType) {
                    ForEach(FontType.allCases, id: \.self) { fontType in
                        Text(fontType.rawValue).tag(fontType)
                    }
                }
                .pickerStyle(.menu)
            }

            Stepper(value: $fontSize, in: Metrics.fontSizeRange, step: 2) {
                LabeledValueRow(title: "크기", value: "\(Int(fontSize))pt")
            }

            Picker("정렬", selection: $alignment) {
                Text("왼쪽").tag(TextAlignment.leading)
                Text("가운데").tag(TextAlignment.center)
                Text("오른쪽").tag(TextAlignment.trailing)
            }
            .demoPickerStyle()

            ColorPicker("색상", selection: $color)

            LabeledValueRow(title: "UIFont.fontNames()", value: "\(UIFont.fontNames().count)개")
        }
    }

    private var frameAlignment: Alignment {
        switch alignment {
        case .leading: return .leading
        case .center: return .center
        case .trailing: return .trailing
        }
    }

    private var builtText: AttributedString {
        let built: AttributedString? = AttributedStringBuilder
            .factory(default: [.customFont(fontType, size: fontSize), .foregroundColor(UIColor(color))])
            .text(text)
            .space()
            .text("강조", attributes: [.underline(), .foregroundColor(.systemPink)])
            .build()

        return built ?? AttributedString(text)
    }

    private var styledText: AttributedString {
        let textAlignment: NSTextAlignment
        switch alignment {
        case .leading: textAlignment = .left
        case .center: textAlignment = .center
        case .trailing: textAlignment = .right
        }

        return .styledText(
            text,
            fontType: fontType,
            fontSize: fontSize,
            fontColor: UIColor(color),
            textAlignment: textAlignment
        )
    }
}

// MARK: - 숫자 애니메이션

/// `NumberAnimationTextView`의 숫자 전환을 확인한다.
private struct NumberAnimationSection: View {
    @State private var number = 1_000

    var body: some View {
        CommonDemoCard("숫자 애니메이션", footer: "iOS 16 이상에서 숫자 전환 애니메이션을 적용한다.") {
            NumberAnimationTextView(font: .custom(.IBMPlexBold, size: 32), number: number)
                .frame(maxWidth: .infinity)

            CommonDemoActions {
                Button("-1") { change(by: -1) }
                Button("+1") { change(by: 1) }
                Button("+137") { change(by: 137) }
                Button("무작위") {
                    withAnimation { number = Int.random(in: 0...99_999) }
                }
            }
        }
    }

    private func change(by delta: Int) {
        withAnimation { number += delta }
    }
}

// MARK: - EdgeInsets

/// `EdgeInsets`의 편의 생성자를 패딩으로 적용해 비교한다.
private struct EdgeInsetsSection: View {
    private enum InsetsKind: CaseIterable, Identifiable {
        case all, horizontal, vertical, both

        var id: Self { self }

        var title: String {
            switch self {
            case .all: return "all"
            case .horizontal: return "horizontal"
            case .vertical: return "vertical"
            case .both: return "h + v"
            }
        }
    }

    @State private var kind = InsetsKind.all
    @State private var value = 16.0

    var body: some View {
        CommonDemoCard("EdgeInsets") {
            Picker("생성자", selection: $kind) {
                ForEach(InsetsKind.allCases) { kind in
                    Text(kind.title).tag(kind)
                }
            }
            .demoPickerStyle()

            Stepper(value: $value, in: 0...40, step: 4) {
                LabeledValueRow(title: "값", value: "\(Int(value))")
            }

            Text("패딩 적용 영역")
                .padding(insets)
                .background(Color.accentColor.opacity(0.2))
                .frame(maxWidth: .infinity)
        }
    }

    private var insets: EdgeInsets {
        switch kind {
        case .all: return EdgeInsets(all: value)
        case .horizontal: return EdgeInsets(horizontal: value)
        case .vertical: return EdgeInsets(vertical: value)
        case .both: return EdgeInsets(horizontal: value, vertical: value / 2)
        }
    }
}

// MARK: - 미리보기

/// Xcode 미리보기에서는 앱 진입점을 거치지 않으므로 번들 폰트를 직접 등록한다.
struct SwiftUIStyleDemoView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            SwiftUIStyleDemoView()
        }
        .loadCustomFontsForXcodePreviews()
    }
}
