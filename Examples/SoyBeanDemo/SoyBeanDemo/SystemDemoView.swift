import ImageIO
import SoyBean
import SwiftUI

/// 데모 전용 저장소와 시스템 서비스를 조작한다.
struct SystemDemoView: View {
    var body: some View {
        CommonDemoPage {
            CommonDemoListCard {
                CommonDemoLink("UserDefaults와 마이그레이션", symbol: "archivebox") { DefaultsDemoView() }
                CommonDemoLink("Keychain", symbol: "key") { KeychainDemoView() }
                CommonDemoLink("클립보드와 외부 앱", symbol: "doc.on.clipboard") { ApplicationDemoView() }
                CommonDemoLink("알림 이미지 첨부", symbol: "photo") { AttachmentDemoView() }
            }
        }
        .navigationTitle("저장소와 시스템 연동")
    }
}

private struct DemoDefaults: UserDefaultsMigratable {
    enum KeyType: String, CaseIterable { case sample }
    let standard: UserDefaults
    var allKeys: [String] { KeyType.allCases.map(\.rawValue) }
}

private struct DefaultsDemoView: View {
    private enum Action: String {
        case save = "저장"
        case load = "조회"
        case delete = "삭제"
        case migrate = "원본에서 대상으로 이전"
    }

    @State private var value = "저장할 문자열"
    @State private var isPropertyList = false
    @State private var isDestination = false
    @State private var result = ""

    var body: some View {
        CommonDemoPage {
            CommonDemoCard("저장소") {
                CommonTextField("저장할 값", text: $value)
                Picker("저장 형식", selection: $isPropertyList) {
                    Text("JSON").tag(false)
                    Text("Property List").tag(true)
                }
                .demoPickerStyle()
                HStack {
                    Text("저장 위치")
                    Spacer()
                    Picker("저장 위치", selection: $isDestination) {
                        Text("원본 저장소").tag(false)
                        Text("이전 대상 저장소").tag(true)
                    }
                    .pickerStyle(.menu)
                }
                CommonDemoActions {
                    Button(Action.save.rawValue) { execute(.save) }
                    Button(Action.load.rawValue) { execute(.load) }
                }
                if !result.isEmpty {
                    CommonDemoResultRow(result: DemoResult("결과", result)).textSelection(.enabled)
                }
            }
            CommonDemoCodeCard(code: #"""
                try defaults.save(value, forKey: key)
                let saved = try defaults.load(String.self, forKey: key)
                """#)
        }
        .navigationTitle("UserDefaults")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button(Action.migrate.rawValue) { execute(.migrate) }
                    Button(isDestination ? "이전 대상 저장소 값 삭제" : "원본 저장소 값 삭제", role: .destructive) { execute(.delete) }
                } label: {
                    Label("저장소 작업 더보기", systemImage: "ellipsis.circle")
                }
            }
        }
    }

    private func execute(_ action: Action) {
        do { result = try perform(action) }
        catch { result = error.localizedDescription }
    }

    private func perform(_ action: Action) throws -> String {
        guard let source = UserDefaults(suiteName: "SoyBeanDemo.Source"),
              let target = UserDefaults(suiteName: "SoyBeanDemo.Target") else {
            throw SoyBeanError.message("데모 저장소를 열 수 없습니다.")
        }
        let defaults = isDestination ? target : source
        let key = DemoDefaults.KeyType.sample.rawValue
        switch action {
        case .save, .delete:
            let item: String? = action == .save ? value : nil
            if isPropertyList {
                // Property List의 최상위 컨테이너에는 배열을 사용한다.
                try defaults.save(item.map { [$0] }, forKey: key, encoder: PropertyListEncoder())
            } else {
                try defaults.save(item, forKey: key)
            }
            return "\(action.rawValue) 완료"
        case .load:
            if isPropertyList {
                return try defaults.load([String].self, forKey: key, decoder: PropertyListDecoder())?.first ?? "값 없음"
            }
            return try defaults.load(String.self, forKey: key) ?? "값 없음"
        case .migrate:
            DemoDefaults(standard: source).migrate(to: DemoDefaults(standard: target))
            return source.object(forKey: key) == nil ? "이전할 값 없음" : "이전 완료: 대상 저장소에서 조회하세요."
        }
    }
}

private struct KeychainDemoView: View {
    @State private var value = "테스트 값"
    @State private var slot = "A"
    @State private var group = ""
    @State private var result: [DemoResult] = []
    private let keychain = KeychainManager.shared
    private let prefix = "SoyBeanDemo.Keychain."

    var body: some View {
        CommonDemoPage {
            CommonDemoCard("테스트 키") {
                Picker("테스트 키", selection: $slot) {
                    Text("A").tag("A")
                    Text("B").tag("B")
                }
                .demoPickerStyle()
                DisclosureGroup("공유 그룹") {
                    CommonTextField("그룹 ID (비워 두면 기본 그룹)", text: $group)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }
                CommonTextField("저장할 값", text: $value)
                CommonDemoActions {
                    Button("저장") { report(keychain.save(value, forKey: selectedKey, groupAt: accessGroup)) }
                    Button("조회") {
                        let saved = keychain.load(String.self, forKey: selectedKey, groupAt: accessGroup)
                        result = [DemoResult(selectedKey, saved ?? "값 없음")]
                    }
                }
                ForEach(result.indices, id: \.self) { index in
                    CommonDemoResultRow(result: result[index]).textSelection(.enabled)
                }
            }
            CommonDemoCodeCard(code: #"""
                let keychain = KeychainManager.shared
                keychain.save(value, forKey: selectedKey, groupAt: accessGroup)
                let saved = keychain.load(String.self, forKey: selectedKey, groupAt: accessGroup)
                """#)
        }
        .navigationTitle("Keychain")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button("선택한 키 수정") { report(keychain.update(value, forKey: selectedKey, groupAt: accessGroup)) }
                    Button("전체 원문 조회", action: loadAll)
                    Divider()
                    Button("선택한 키 삭제", role: .destructive) {
                        report(keychain.delete(forKey: selectedKey, groupAt: accessGroup))
                    }
                    Button("A·B 모두 삭제", role: .destructive) {
                        report(keychain.delete(forKeys: [prefix + "A", prefix + "B"], groupAt: accessGroup))
                    }
                } label: {
                    Label("키 관리 더보기", systemImage: "ellipsis.circle")
                }
            }
        }
    }

    private var selectedKey: String { prefix + slot }
    private var accessGroup: String? { group.toOptionalIfEmpty }

    private func loadAll() {
        let items = keychain.loadAll(groupAt: accessGroup).filter { $0.key.hasPrefix(prefix) }
        let rows = items.keys.sorted().map { DemoResult($0, items[$0] ?? "") }
        result = rows.isEmpty ? [DemoResult(nil, "값 없음")] : rows
    }

    private func report(_ success: Bool) { result = [DemoResult(nil, success ? "성공" : "실패")] }
}

private struct ApplicationDemoView: View {
    @State private var text = "복사할 문자열"
    @State private var url = "https://www.apple.com/kr/"
    @State private var storeURL = "https://apps.apple.com/kr/app/id375380948"
    @State private var clipboardResult = ""
    @State private var externalResult = ""
    @State private var showsExit = false

    var body: some View {
        CommonDemoPage {
            CommonDemoCard("클립보드") {
                CommonTextField("복사할 값", text: $text)
                CommonDemoActions {
                    Button("복사") {
                        AppUtil.clipboard = text
                        clipboardResult = "복사 완료"
                    }
                    Button("읽기") { clipboardResult = AppUtil.clipboard ?? "문자열 없음" }
                }
                if !clipboardResult.isEmpty {
                    CommonDemoResultRow(result: DemoResult("클립보드", clipboardResult)).textSelection(.enabled)
                }
            }
            CommonDemoCard("외부 앱") {
                CommonTextField("웹 주소", text: $url)
                    .keyboardType(.URL)
                    .disableAutocorrection(true)
                Button("Safari 열기") {
                    do {
                        try AppUtil.openSafari(url: url)
                        externalResult = "Safari로 이동 요청"
                    }
                    catch { externalResult = error.localizedDescription }
                }
                .demoGlassAction()
                CommonTextField("App Store 주소", text: $storeURL)
                    .keyboardType(.URL)
                    .disableAutocorrection(true)
                Button("App Store 열기") {
                    externalResult = "열기 요청: 이 환경에서 열 수 없으면 화면이 유지됩니다."
                    AppUtil.openAppStore(appStoreUrl: storeURL) { externalResult = "App Store로 이동 요청" }
                }
                .demoGlassAction()
                CommonDemoActions {
                    Button("앱 설정 열기") { AppUtil.openSettings() }
                    Button("데모 앱 종료", role: .destructive) { showsExit = true }
                }
                if !externalResult.isEmpty {
                    CommonDemoResultRow(result: DemoResult("실행 결과", externalResult))
                }
            }
            CommonDemoCodeCard(code: #"""
                AppUtil.clipboard = text
                try AppUtil.openSafari(url: url)
                """#)
        }
        .autocapitalization(.none)
        .navigationTitle("클립보드와 외부 앱")
        .alert("데모 앱을 종료할까요?", isPresented: $showsExit) {
            Button("취소", role: .cancel) { }
            Button("종료", role: .destructive) { AppUtil.exitApp() }
        }
    }
}

private struct AttachmentDemoView: View {
    @State private var preview: UIImage?
    @State private var address = "https://www.w3.org/Icons/w3c_home.png"
    @State private var timeout = 15.0
    @State private var byteLimit = 1024
    @State private var downloader: NotificationAttachmentDownloader?
    @State private var result = ""

    var body: some View {
        CommonDemoPage {
            CommonDemoCard("이미지 다운로드", runButton: .init(title: "첨부 생성", isDisabled: downloader != nil, action: download)) {
                CommonTextField("이미지 HTTPS 주소", text: $address)
                    .keyboardType(.URL)
                    .autocapitalization(.none)
                HStack {
                    Text("크기 제한")
                    Spacer()
                    Picker("크기 제한", selection: $byteLimit) {
                        ForEach([1, 16, 256, 1024, 4096], id: \.self) { Text("\($0) KB").tag($0) }
                    }
                    .pickerStyle(.menu)
                }
                Stepper("제한 시간 · \(Int(timeout))초", value: $timeout, in: 1...30)
                CommonDemoActions {
                    Button("취소") {
                        cancel()
                        result = "취소됨"
                    }
                    .disabled(downloader == nil)
                }
                if !result.isEmpty {
                    CommonDemoResultRow(result: DemoResult("결과", result)).textSelection(.enabled)
                }
                if let preview {
                    Image(uiImage: preview)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 200)
                        .accessibilityLabel("생성된 첨부 이미지")
                }
            }
            CommonDemoCodeCard(code: #"""
                let downloader = NotificationAttachmentDownloader(
                    maximumByteCount: byteLimit * 1024, timeout: timeout
                )
                downloader.attachment(for: url) { attachment in print(attachment as Any) }
                """#)
        }
        .navigationTitle("알림 이미지 첨부")
        .onDisappear { cancel() }
    }

    private func download() {
        guard let url = URL(string: address), url.scheme == "https", url.host != nil else {
            result = "HTTPS 이미지 주소를 입력하세요."
            return
        }
        preview = nil
        let request = NotificationAttachmentDownloader(maximumByteCount: byteLimit * 1024, timeout: timeout)
        downloader = request
        result = "다운로드 중…"
        request.attachment(for: url) { attachment in
            let image = attachment.flatMap { Self.thumbnail(at: $0.url) }
            DispatchQueue.main.async {
                guard downloader === request else { return }
                downloader = nil
                preview = image
                result = attachment.map { "생성 완료: \($0.type)" } ?? "실패: 주소, 이미지 형식, 크기 제한을 확인하세요."
            }
        }
    }

    private static func thumbnail(at url: URL) -> UIImage? {
        let hasAccess = url.startAccessingSecurityScopedResource()
        defer { if hasAccess { url.stopAccessingSecurityScopedResource() } }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 640
        ]
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return UIImage(cgImage: image)
    }

    private func cancel() {
        downloader?.cancel()
        downloader = nil
    }
}
