import SwiftUI

public enum FontType: String, CaseIterable {
    /// 400, Regular, Pretendard
    case pretendardRegular = "Pretendard-Regular"
    /// 500, Medium, Pretendard
    case pretendardMedium = "Pretendard-Medium"
    /// 600, SemiBold, Pretendard
    case pretendardSemiBold = "Pretendard-SemiBold"
    /// 700, Bold, Pretendard
    case pretendardBold = "Pretendard-Bold"
    /// 100, Thin, IBMPlexSansKR
    case IBMPlexThin = "IBMPlexSansKR-Thin"
    /// 300, Light, IBMPlexSansKR
    case IBMPlexLight = "IBMPlexSansKR-Light"
    /// 400, Regular, IBMPlexSansKR
    case IBMPlexRegular = "IBMPlexSansKR-Regular"
    /// 500, Medium, IBMPlexSansKR
    case IBMPlexMedium = "IBMPlexSansKR-Medium"
    /// 600, SemiBold, IBMPlexSansKR
    case IBMPlexSemiBold = "IBMPlexSansKR-SemiBold"
    /// 700, Bold, IBMPlexSansKR
    case IBMPlexBold = "IBMPlexSansKR-Bold"
    /// 300, Light, NanumSquareRound
    case nanumSquareRoundLight = "NanumSquareRoundOTFL"
    /// 400, Regular, NanumSquareRound
    case nanumSquareRoundRegular = "NanumSquareRoundOTFR"
    /// 700, Bold, NanumSquareRound
    case nanumSquareRoundBold = "NanumSquareRoundOTFB"
    /// 800, ExtraBold, NanumSquareRound
    case nanumSquareRoundExtraBold = "NanumSquareRoundOTFEB"
}

public extension Font {
    static func custom(_ type: FontType, size: CGFloat) -> Font {
        return .custom(type.rawValue, fixedSize: size)
    }
    
    @discardableResult
    /// 폰트를 등록합니다.
    /// - Returns: 등록된 폰트 이름 배열 반환
    /// - Important: 앱 진입점에서 호출
    static func registerFonts() -> [String] {
        FontType.allCases.compactMap { font in
            guard let url = Bundle.module.url(forResource: font.rawValue,
                                              withExtension: "otf") else { return nil }
            if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
                return font.rawValue
            } else {
                return nil
            }
        }
    }
}

#if DEBUG
#Preview("패키지 글꼴") {
    List(FontType.allCases, id: \.self) { font in
        VStack(alignment: .leading) {
            Text(font.rawValue)
                .font(.caption)
            Text("다람쥐 헌 쳇바퀴에 타고파")
                .font(.custom(font, size: 18))
        }
    }
    .loadCustomFontsForXcodePreviews()
}
#endif
