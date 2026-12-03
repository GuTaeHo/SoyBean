import SoyBean
import SwiftUI

/// 로컬 SoyBean 패키지의 기능을 실행한다.
@main
struct SoyBeanDemoApp: App {
    var body: some Scene {
        WindowGroup {
            DemoView()
        }
    }
}

/// 모듈별 테스트 화면과 현재 앱 정보를 표시한다.
private struct DemoView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var installationSource = "조회 중…"

    var body: some View {
        NavigationView {
            CommonDemoPage {
                CommonDemoListCard("기능 테스트") {
                    CommonDemoLink("화면 구성과 피드백", symbol: "square.on.square", detail: "SwiftUI · UIKit · 토스트") { UIDemoView() }
                    CommonDemoLink("입력 변환과 검증", symbol: "textformat.123", detail: "문자열 · 날짜 · JSON") { ConversionDemoView() }
                    CommonDemoLink("이벤트와 로그", symbol: "waveform.path.ecg", detail: "연속 탭 · Combine · 디버그 로그") { EventDemoView() }
                    CommonDemoLink("저장소와 시스템 연동", symbol: "externaldrive", detail: "UserDefaults · Keychain · 외부 앱") { SystemDemoView() }
                }

                CommonDemoCard {
                    DisclosureGroup("앱 정보") {
                        VStack(spacing: 8) {
                            LabeledValueRow(title: "설치 경로", value: installationSource)
                            LabeledValueRow(title: "번들 ID", value: Bundle.main.appBundleID)
                            LabeledValueRow(title: "앱 이름", value: Bundle.main.appName.toOptionalIfEmpty ?? "미설정")
                            LabeledValueRow(title: "버전", value: "\(Bundle.main.appVersion) (\(Bundle.main.appBuildNumber))")
                        }
                        .padding(.top, 8)
                    }
                }
            }
            .navigationTitle("SoyBean 데모")
            .task {
                guard #available(iOS 17.4, *) else {
                    installationSource = "iOS 17.4 이상에서 확인할 수 있습니다."
                    return
                }

                do {
                    installationSource = try await Bundle.main.appInstallEnvironment.name
                } catch {
                    installationSource = "확인 불가 · \(error.localizedDescription)"
                }
            }
        }
        .navigationViewStyle(.stack)
        .tint(Color(uiColor: .label))
        // 다크 모드의 흰색 손잡이가 켜진 트랙과 구분되도록 중간 회색을 사용한다.
        .toggleStyle(SwitchToggleStyle(tint: colorScheme == .dark ? Color(white: 0.48) : .black))
    }
}
