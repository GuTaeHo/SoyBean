import SoyBean
import SwiftUI

/// 각 예제의 입력을 변경하고 공개 API의 반환값을 확인한다.
struct ConversionDemoView: View {
    var body: some View {
        CommonDemoPage {
            basicTypes
            formatting
            errors
            serialization
        }
        .navigationTitle("입력 변환과 검증")
    }

    private var basicTypes: some View {
        CommonDemoListCard("기본 타입") {
            link("문자열과 이모지", "안녕 👩‍💻", "", code: #"""
                let blank = input.isBlank
                let optional = input.toOptionalIfEmpty
                let emoji = input.filter(\.isEmoji)
                let simple = input.filter(\.isSimpleEmoji)
                let combined = input.filter(\.isCombinedIntoEmoji)
                let hash = input.toSHA256
                """#) { text, _ in
                let optional = text.toOptionalIfEmpty
                let emoji = text.filter(\.isEmoji)
                let simple = text.filter(\.isSimpleEmoji)
                let combined = text.filter(\.isCombinedIntoEmoji)
                return [
                    DemoResult("공백 여부", "\(text.isBlank)"),
                    DemoResult("빈 문자열 처리", "\(optional ?? "nil") → «\(optional.toEmptyIfOptional)»"),
                    DemoResult("이모지", emoji),
                    DemoResult("단일", simple),
                    DemoResult("조합", combined),
                    DemoResult("SHA-256", text.toSHA256)
                ]
            }
            link("배열과 안전한 인덱스", "가,나,가,봄나물,여름 과일,가을 단풍,겨울 바다,완두콩,검은콩,강낭콩,병아리콩", "인덱스", "2", code: #"""
                let items = input.components(separatedBy: ",")
                if let index = Int(secondInput) {
                    let selected = items[safe: index]
                    let unique = items.removeDuplicates()
                }
                """#) { text, index in
                guard let offset = Int(index) else { throw SoyBeanError.message("정수 인덱스를 입력하세요.") }
                let items = text.components(separatedBy: ",")
                return [
                    DemoResult("선택", items[safe: offset] ?? "nil"),
                    DemoResult("중복 제거", "\(items.removeDuplicates())")
                ]
            }
            link("배열 맨 앞에 추가", "가,나,다", "앞에 넣을 값", "콩", code: #"""
                var items = input.components(separatedBy: ",")
                items.prepend(secondInput)
                """#) { text, first in
                var items = text.components(separatedBy: ",")
                items.prepend(first)
                return [DemoResult("배열", items.joined(separator: ", "))]
            }
            link("숫자 변환", "123456", "정수로 변환할 실수", "-12.75", code: #"""
                if let number = Int(input) {
                    let formatted = number.toDecimalString
                    let string = number.toString
                    let cgFloat = number.toCGFloat
                    let double = number.toDouble
                }
                if let value = Double(secondInput),
                   Int(exactly: value.rounded(.towardZero)) != nil {
                    let integer = value.toInt
                }
                """#) { text, decimal in
                guard let number = Int(text) else {
                    throw SoyBeanError.message("첫 번째 값에 정수를 입력하세요.")
                }
                guard let value = Double(decimal), Int(exactly: value.rounded(.towardZero)) != nil else {
                    throw SoyBeanError.message("두 번째 값에 정수로 변환 가능한 실수를 입력하세요.")
                }
                return [
                    DemoResult("천 단위", "\(number.toDecimalString)"),
                    DemoResult("String", "\(number.toString)"),
                    DemoResult("CGFloat", "\(number.toCGFloat)"),
                    DemoResult("Double", "\(number.toDouble)"),
                    DemoResult("실수의 정수부", "\(value.toInt)")
                ]
            }
            link("크기 합산과 Then", "40", "더할 너비", "12", code: #"""
                if let width = Double(input), let extra = Double(secondInput) {
                    let size = CGSize.zero.with { $0.width = width }
                    let sum = size + CGSize(width: extra, height: 0)
                    let label = UILabel().then { $0.text = "합산 너비: \(sum.width)" }
                    label.do { print($0.className, $0.text ?? "") }
                }
                """#) { first, second in
                guard let width = Double(first), let extra = Double(second) else {
                    throw SoyBeanError.message("너비를 숫자로 입력하세요.")
                }
                let size = CGSize.zero.with { $0.width = width }
                let sum = size + CGSize(width: extra, height: 0)
                let label = UILabel().then { $0.text = "합산 너비: \(sum.width)" }
                var result = [DemoResult("클래스", UILabel.className)]
                label.do { result.append(DemoResult($0.className, $0.text ?? "")) }
                return result
            }
        }
    }

    private var formatting: some View {
        CommonDemoListCard("변환과 검증") {
            link("버전 비교", "1.10", "비교할 버전", "1.2", code: #"""
                let lhs = try AppVersion(input)
                let rhs = try AppVersion(secondInput)
                let comparison = lhs == rhs ? "=" : (lhs < rhs ? "<" : ">")
                let components = [lhs.numbers, rhs.numbers]
                """#) { a, b in
                let lhs = try AppVersion(a)
                let rhs = try AppVersion(b)
                let comparison = lhs == rhs ? "=" : (lhs < rhs ? "<" : ">")
                return [
                    DemoResult("비교", "\(lhs) \(comparison) \(rhs)"),
                    DemoResult("구성 요소", "\(lhs.numbers), \(rhs.numbers)")
                ]
            }
            link("날짜 비교와 형식", FormatUtil.currentDate(), "비교 날짜", "2030-01-01 00:00:00", code: #"""
                if let first = input.toDate(), let second = secondInput.toDate() {
                    let seconds = first.timeDifferenceToSecond(second)
                    let days = first.remainingDays(secondInput)
                }
                let formatted = try FormatUtil.formatDate(input, to: .MM_Dot_dd)
                """#) { a, b in
                guard let first = a.toDate(), let second = b.toDate(),
                      let order = first.compareDates(a, targetDate: b), let days = first.remainingDays(b) else {
                    throw SoyBeanError.message("yyyy-MM-dd HH:mm:ss 형식으로 입력하세요.")
                }
                return try [
                    DemoResult("시간 차", "\(first.timeDifferenceToSecond(second))초 (\(order))"),
                    DemoResult("KST 기준 남은 기간 (지난 날짜는 0)", "\(days)일"),
                    DemoResult("월·일", "\(FormatUtil.formatDate(a, to: .MM_Dot_dd))"),
                    DemoResult("연·월·일", "\(FormatUtil.formatDate(a, to: .yy_Dot_MM_Dot_dd))"),
                    DemoResult("연도", "\(FormatUtil.formatDate(a, to: .custom("yyyy")))")
                ]
            }
            link("사용자 지정 날짜 읽기", "2028/08/21\n2028/08/23", "두 날짜의 입력 패턴", "yyyy/MM/dd", code: #"""
                let dates = input.components(separatedBy: .newlines)
                if dates.count == 2, let first = dates.first, let last = dates.last,
                   let date = first.toDate(secondInput) {
                    let days = date.remainingDays(last, format: secondInput)
                }
                """#) { input, pattern in
                let dates = input.components(separatedBy: .newlines)
                guard dates.count == 2, let first = dates.first, let last = dates.last,
                      let date = first.toDate(pattern), let target = last.toDate(pattern),
                      let order = date.compareDates(first, targetDate: last, format: pattern),
                      let days = date.remainingDays(last, format: pattern) else {
                    throw SoyBeanError.message("입력 패턴에 맞춰 날짜를 한 줄에 하나씩 두 줄로 입력하세요.")
                }
                return [
                    DemoResult("비교", "\(order)"),
                    DemoResult("시간 차", "\(date.timeDifferenceToSecond(target))초"),
                    DemoResult("남은 기간", "\(days)일")
                ]
            }
            link("날짜 출력 형식", FormatUtil.currentDate(), "출력 패턴", "yyyy.MM.dd HH:mm", code: #"""
                let result = try FormatUtil.formatDate(input, to: .custom(secondInput))
                """#) { date, format in
                try [DemoResult("날짜", FormatUtil.formatDate(date, to: .custom(format)))]
            }
            link("시간대별 날짜 해석", FormatUtil.currentDate(), "GMT 시차 (시간)", "9", code: #"""
                if let hours = Int(secondInput), (-18...18).contains(hours),
                   let date = input.toDate(secondsFromGMT: hours) {
                    let utc = ISO8601DateFormatter().string(from: date)
                }
                """#) { text, zone in
                guard let hours = Int(zone), (-18...18).contains(hours),
                      let date = text.toDate(secondsFromGMT: hours) else {
                    throw SoyBeanError.message("날짜와 -18~18 사이의 시차를 입력하세요.")
                }
                return [
                    DemoResult("UTC", "\(ISO8601DateFormatter().string(from: date))")
                ]
            }
            link("전화번호와 사업자등록번호", "01012345678", "", code: #"""
                let phone = FormatUtil.formatKoreanNumber(input, as: .phone)
                let business = FormatUtil.formatKoreanNumber(input, as: .businessRegistration)
                """#) { value, _ in
                let phone = FormatUtil.formatKoreanNumber(value, as: .phone)
                let business = FormatUtil.formatKoreanNumber(value, as: .businessRegistration)
                return [
                    DemoResult("전화번호", phone),
                    DemoResult("사업자등록번호", business)
                ]
            }
            link("이메일·생년월일·비밀번호", "demo@example.com", "비밀번호 최소 길이 (1~32)", "8", code: #"""
                let email = RegExpUtil.evaluate(type: .email, compareWith: input)
                let birthday = RegExpUtil.evaluate(type: .birthday, compareWith: input)
                if let min = Int(secondInput), (1...32).contains(min) {
                    let valid = RegExpUtil.evaluate(type: .password(range: min...32), compareWith: input)
                }
                """#) { value, limit in
                guard let minimum = Int(limit), (1...32).contains(minimum) else {
                    throw SoyBeanError.message("최소 길이는 1~32 사이로 입력하세요.")
                }
                return [
                    DemoResult("이메일 (예: demo@example.com)", "\(RegExpUtil.evaluate(type: .email, compareWith: value))"),
                    DemoResult("생년월일 (예: 19990101)", "\(RegExpUtil.evaluate(type: .birthday, compareWith: value))"),
                    DemoResult("영문·숫자 \(minimum)~32자 (예: abc12345)", "\(RegExpUtil.evaluate(type: .password(range: minimum...32), compareWith: value))")
                ]
            }
        }
    }

    private var errors: some View {
        CommonDemoListCard("오류 메시지") {
            link("오류 설명", "입력값을 확인하세요.", "날짜 형식", "yyyy-MM-dd", code: #"""
                let message = SoyBeanError.message(input).localizedDescription
                let error = SoyBeanError.dateFormattingError(format: secondInput)
                """#) { text, format in
                let errors: [Error] = [
                    SoyBeanError.message(text), SoyBeanError.invalidURL, SoyBeanError.externalAppOpenError,
                    SoyBeanError.dateFormattingError(format: format), CodableConvertError.stringConvertFailed,
                    CodableConvertError.dictionaryConvertFailed
                ]
                return errors.map { DemoResult(nil, $0.localizedDescription) }
            }
        }
    }

    private var serialization: some View {
        CommonDemoListCard("직렬화") {
            link("JSON 정렬과 딕셔너리 판독", #"{"count":2,"items":[true,false]}"#, "", code: #"""
                let keys = Data(input.utf8).toJSONDictionary?.keys.sorted()
                let json = input.toPrettyJSON
                """#) { text, _ in
                let dictionary = Data(text.utf8).toJSONDictionary
                let keys = dictionary?.keys.sorted().joined(separator: ", ") ?? "딕셔너리 없음"
                return [
                    DemoResult("키", keys),
                    DemoResult("정렬", text.toPrettyJSON)
                ]
            }
            link("Codable 문자열 딕셔너리", #"{"name":"콩"}"#, "", code: #"""
                let value = try input.toObject([String: String].self)
                let data = try value.toJSONData()
                let restored = try data.toObject([String: String].self)
                """#) { text, _ in
                let value = try text.toObject([String: String].self)
                let data = try value.toJSONData()
                let dictionary = try value.toJSONDictionary()
                return try [
                    DemoResult("정렬", text.toPrettyJSON),
                    DemoResult("인코딩", "\(value.toJSONString())"),
                    DemoResult("Data 복원", "\(data.toObject([String: String].self))"),
                    DemoResult("딕셔너리", "\(data.toJSONDictionary ?? [:])"),
                    DemoResult("딕셔너리 복원", "\(dictionary.toObject([String: String].self))")
                ]
            }
            link("JWT와 Base64URL", "e30.eyJuYW1lIjoiU295QmVhbiJ9.demo", "", code: #"""
                let payload = input.components(separatedBy: ".")[safe: 1] ?? input
                let jwt = DecodeUtil.jwtDecode(jwtToken: input)
                let fields = DecodeUtil.decodeJWTpayload(payload)
                let data = DecodeUtil.base64UrlDecode(payload)
                """#) { token, _ in
                let payload = token.components(separatedBy: ".")[safe: 1] ?? token
                let fields = DecodeUtil.decodeJWTpayload(payload).map { String(describing: $0) } ?? "디코딩 실패"
                let decoded = DecodeUtil.base64UrlDecode(payload).map { String(decoding: $0, as: UTF8.self) }
                return [
                    DemoResult("JWT", "\(DecodeUtil.jwtDecode(jwtToken: token))"),
                    DemoResult("페이로드", fields),
                    DemoResult("Base64URL", decoded ?? "변환 실패")
                ]
            }
            link("Multipart 요청 본문", "첨부 설명", "텍스트 파일 내용", "첨부할 문자열", code: #"""
                var form = MultipartFormData(boundary: "SoyBeanDemo")
                form.append(name: "message", value: input)
                form.append(name: "file", fileName: "demo.txt",
                            mimeType: "text/plain", data: Data(secondInput.utf8))
                var request = URLRequest(url: URL(fileURLWithPath: "/demo"))
                form.apply(to: &request)
                """#) { text, file in
                var form = MultipartFormData(boundary: "SoyBeanDemo")
                form.append(name: "message", value: text)
                form.append(name: "file", fileName: "demo.txt", mimeType: "text/plain", data: Data(file.utf8))
                var request = URLRequest(url: URL(fileURLWithPath: "/demo"))
                form.apply(to: &request)
                return [
                    DemoResult("Content-Type", form.contentType),
                    DemoResult("크기", "\(form.encoded().count) bytes"),
                    DemoResult("본문", String(decoding: request.httpBody ?? Data(), as: UTF8.self))
                ]
            }
        }
    }

    private func link(
        _ title: String, _ sample: String, _ secondLabel: String, _ second: String = "",
        code: String, run: @escaping (String, String) throws -> [DemoResult]
    ) -> some View {
        CommonDemoLink(title) {
            InputDemoView(title: title, sample: sample, secondLabel: secondLabel, second: second, code: code, run: run)
        }
    }
}

/// 입력값과 마지막 실행 결과를 함께 표시한다.
private struct InputDemoView: View {
    let title: String
    let secondLabel: String
    let sample: String
    let secondSample: String
    let code: String
    let run: (String, String) throws -> [DemoResult]
    @State private var input: String
    @State private var secondInput: String
    @State private var result: [DemoResult]?
    @State private var runCount = 0
    private enum Field { case input, secondary }
    @FocusState private var focusedField: Field?

    init(title: String, sample: String, secondLabel: String, second: String, code: String, run: @escaping (String, String) throws -> [DemoResult]) {
        self.title = title
        self.sample = sample
        self.secondSample = second
        self.secondLabel = secondLabel
        self.code = code
        self.run = run
        _input = State(initialValue: sample)
        _secondInput = State(initialValue: second)
    }

    private var exampleCode: String {
        var lines = ["let input = \(String(reflecting: input))"]

        if !secondLabel.isEmpty {
            lines.append("let secondInput = \(String(reflecting: secondInput))")
        }

        return (lines + ["", code]).joined(separator: "\n")
    }

    var body: some View {
        ScrollViewReader { proxy in
            CommonDemoPage {
                CommonDemoCard {
                    HStack {
                        Text("입력")
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)
                        HStack(spacing: 8) {
                            Button {
                                input = sample
                                secondInput = secondSample
                                result = nil
                            } label: {
                                Label("예문 복원", systemImage: "arrow.clockwise")
                            }

                            Button {
                                focusedField = nil
                                do { result = try run(input, secondInput) }
                                catch { result = [DemoResult(nil, error.localizedDescription)] }
                                runCount += 1
                            } label: {
                                Label("실행", systemImage: "play.fill")
                            }
                        }
                        .labelStyle(.iconOnly)
                        .demoGlassAction()
                    }

                    CommonTextField("테스트 입력값", text: $input, kind: .multiline, field: .input, focus: $focusedField)

                    if !secondLabel.isEmpty {
                        Text(secondLabel).font(.subheadline)
                        CommonTextField(secondLabel, text: $secondInput, field: .secondary, focus: $focusedField)
                    }
                }

                CommonDemoCodeCard(code: exampleCode)

                if let result {
                    CommonDemoCard("실행 결과") {
                        ForEach(result.indices, id: \.self) { index in
                            CommonDemoResultRow(result: result[index])
                        }
                    }
                    .demoCopyMenu("결과 전체 복사", value: result.map(\.description).joined(separator: "\n"))
                    .id("result")
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if focusedField != nil {
                    CommonDemoActionBar(title: "닫기") { focusedField = nil }
                }
            }
            .onChange(of: runCount) { _ in
                proxy.scrollTo("result", anchor: .top)
            }
        }
        .autocapitalization(.none)
        .disableAutocorrection(true)
        .navigationTitle(title)
    }
}
