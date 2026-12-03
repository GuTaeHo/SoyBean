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

/// 토스트와 현재 앱의 설치 경로를 표시한다.
private struct DemoView: View {
    @State private var installationSource = "조회 중…"

    var body: some View {
        NavigationView {
            List {
                Section("토스트") {
                    Button("성공 토스트 표시") {
                        sbShowToast(message: "저장되었습니다.", type: .positive)
                    }

                    Button("오류 토스트 표시") {
                        sbShowToast(message: "저장할 수 없습니다.", type: .negative)
                    }
                }

                Section("앱 설치 경로") {
                    Text(installationSource)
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
    }
}
