import Foundation

public extension FormatUtil {
    /// 국내 번호에 적용할 표시 형식입니다.
    enum KoreanNumberFormat {
        /// 지역번호, 휴대전화, 대표번호, 050 안심번호 형식입니다.
        case phone
        /// 사업자등록번호의 3-2-5 형식입니다.
        case businessRegistration
    }

    /// 숫자와 하이픈으로 입력한 국내 번호를 지정한 형식으로 표시합니다.
    /// - Note: 해석할 수 없는 입력은 원문을 반환하고, 입력 중인 번호에는 현재 자릿수에 맞춰 하이픈을 삽입합니다.
    static func formatKoreanNumber(_ number: String, as format: KoreanNumberFormat) -> String {
        let digits = number.filter { $0 != "-" }
        guard !digits.isEmpty, digits.allSatisfy({ $0.isASCII && $0.isNumber }) else { return number }

        let groups: [Int]
        switch format {
        case .businessRegistration:
            groups = [3, 2, 5]
        case .phone where digits.hasPrefix("02"):
            groups = [2, digits.count > 9 ? 4 : 3, 4]
        case .phone where digits.hasPrefix("1"):
            groups = [4, 4]
        case .phone where digits.hasPrefix("050"):
            groups = [4, digits.count > 11 ? 4 : 3, 4]
        case .phone where digits.hasPrefix("0"):
            groups = [3, digits.count > 10 ? 4 : 3, 4]
        case .phone:
            return number
        }

        guard digits.count <= groups.reduce(0, +) else { return number }

        var remaining = digits[...]
        var parts: [Substring] = []
        for length in groups where !remaining.isEmpty {
            parts.append(remaining.prefix(length))
            remaining = remaining.dropFirst(length)
        }

        return parts.joined(separator: "-")
    }
}
