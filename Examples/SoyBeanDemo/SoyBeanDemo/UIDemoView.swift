import SoyBean
import SwiftUI

/// `SoyBeanUI`의 iOS 공개 기능을 화면별로 탐색한다.
/// - Important: 하위 화면으로 이동하므로 `NavigationView` 안에 배치한다.
struct UIDemoView: View {
    var body: some View {
        List {
            Section {
                NavigationLink("토스트 플레이그라운드") {
                    ToastPlaygroundView()
                }
            } header: {
                Text("토스트")
            } footer: {
                Text("SwiftUI `View`·`UIView`·`UIViewController`·`UIWindow` 진입점과 모든 옵션을 조합한다.")
            }

            Section("SwiftUI") {
                NavigationLink("공용 색상표") {
                    PaletteDemoView()
                }
            }
        }
        .navigationTitle("SoyBeanUI")
    }
}

/// 제목과 값을 한 줄에 표시한다.
struct LabeledValueRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.trailing)
        }
    }
}
