#if os(macOS)
import AppKit
#endif
import SwiftUI
#if os(iOS)
import UIKit
#endif

/// 버튼, 피드백, 본문과 배경에서 용도별로 선택하는 SoyBean 공용 색상입니다.
public enum SoyBeanColor: String, CaseIterable, Sendable {
    /// 확인·저장처럼 화면의 주된 실행 버튼 배경에 사용합니다.
    case primaryAction
    /// `primaryAction`와 짝을 이루며 주요 작업을 안내하는 카드의 배경에 사용합니다.
    case primaryActionPastel
    /// 주요 버튼 위의 제목과 아이콘에 사용합니다.
    case onPrimaryAction
    /// 선택된 탭의 표시선이나 켜진 스위치에 사용합니다.
    case selectedControl
    /// `selectedControl`와 짝을 이루며 선택된 칩이나 목록 행의 배경에 사용합니다.
    case selectedControlPastel
    /// 다른 화면이나 상세 정보로 이동하는 링크에 사용합니다.
    case link
    /// `link`와 짝을 이루며 상세 화면으로 이동하는 링크 카드의 배경에 사용합니다.
    case linkPastel
    /// 쿠폰이나 혜택 배지 배경에 사용합니다.
    case highlightBackground
    /// `highlightBackground`와 짝을 이루며 쿠폰과 혜택 안내 영역의 배경에 사용합니다.
    case highlightPastel
    /// 구독 상품이나 유료 기능을 구분하는 배지에 사용합니다.
    case premiumAccent
    /// `premiumAccent`와 짝을 이루며 구독 혜택 카드와 유료 기능 안내의 배경에 사용합니다.
    case premiumPastel
    /// 진행하기 전에 확인이 필요한 상태의 배경에 사용합니다.
    case warningBackground
    /// `warningBackground`와 짝을 이루며 주의 문구가 포함된 안내 영역의 배경에 사용합니다.
    case warningPastel
    /// 주황·시안·보라·노랑 강조 배경과 파스텔 배경의 글자와 아이콘에 사용합니다.
    case onHighlight
    /// 저장·처리 완료를 알리는 체크 아이콘과 상태 표시에 사용합니다.
    case positiveAccent
    /// 저장·처리 완료 토스트의 배경에 검정 글자와 함께 사용합니다.
    case positiveBackground
    /// 입력 오류 아이콘과 실패 상태의 테두리에 사용합니다.
    case negativeAccent
    /// 실패·오류 토스트의 배경에 검정 글자와 함께 사용합니다.
    case negativeBackground
    /// 제목과 본문처럼 먼저 읽어야 하는 내용에 사용합니다.
    case primaryText
    /// 날짜·단위·보충 설명에 사용합니다.
    case secondaryText
    /// 목록이나 카드 뒤의 화면 전체 배경에 사용합니다.
    case pageBackground
    /// 화면 배경 위에 놓이는 카드와 시트에 사용합니다.
    case surface
    /// 카드 외곽과 입력 영역의 테두리에 사용합니다.
    case border

    /// 지정한 화면 모드의 불투명 sRGB 색상값을 `#RRGGBB` 형식으로 반환합니다.
    public func hex(for colorScheme: ColorScheme) -> String {
        switch self {
        case .primaryAction: return colorScheme == .dark ? "#C49364" : "#8B5B34"
        case .primaryActionPastel: return "#E4D2BF"
        case .onPrimaryAction: return colorScheme == .dark ? "#1F1C18" : "#FFFCF6"
        case .selectedControl: return "#F37B32"
        case .selectedControlPastel: return "#F5CBAE"
        case .link: return colorScheme == .dark ? "#609CFF" : "#006CE2"
        case .linkPastel: return "#BCD6F5"
        case .highlightBackground: return "#01CAFF"
        case .highlightPastel: return "#BCE9F3"
        case .premiumAccent: return "#9B84EE"
        case .premiumPastel: return "#D9CFF1"
        case .warningBackground: return "#FAA61A"
        case .warningPastel: return "#F5DFB5"
        case .onHighlight: return "#212121"
        case .positiveAccent: return "#1E865C"
        case .positiveBackground: return "#B1D1C1"
        case .negativeAccent: return "#CE4252"
        case .negativeBackground: return "#E8BDC0"
        case .primaryText: return colorScheme == .dark ? "#E0E0E0" : "#212121"
        case .secondaryText: return colorScheme == .dark ? "#B0B0B0" : "#666666"
        case .pageBackground: return colorScheme == .dark ? "#121212" : "#F9F9F9"
        case .surface: return colorScheme == .dark ? "#2F3136" : "#FFFFFF"
        case .border: return colorScheme == .dark ? "#404044" : "#E6E6E6"
        }
    }

    /// SwiftUI 환경의 `colorScheme`에 맞는 색상을 반환합니다.
    public func color(for colorScheme: ColorScheme) -> Color {
        Color(hex: hex(for: colorScheme))
    }

    #if os(iOS)
    /// 뷰의 라이트·다크 모드를 따르는 UIKit 색상입니다.
    public var uiColor: UIColor {
        UIColor { traits in
            UIColor(hex: hex(for: traits.userInterfaceStyle == .dark ? .dark : .light))
        }
    }
    #elseif os(macOS)
    /// 뷰의 라이트·다크 모드를 따르는 AppKit 색상입니다.
    public var nsColor: NSColor {
        NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            return NSColor(color(for: isDark ? .dark : .light))
        }
    }
    #endif
}

#if DEBUG
#Preview("공용 색상 · 라이트와 다크") {
    List(SoyBeanColor.allCases, id: \.self) { color in
        HStack {
            Text(color.rawValue)
            Spacer()
            ForEach([ColorScheme.light, .dark], id: \.self) { scheme in
                Circle()
                    .fill(color.color(for: scheme))
                    .overlay(Circle().stroke(Color.secondary))
                    .frame(width: 24, height: 24)
            }
        }
    }
}
#endif
