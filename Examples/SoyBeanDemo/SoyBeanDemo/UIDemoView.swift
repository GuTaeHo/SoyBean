import SoyBean
import SwiftUI

/// `SoyBeanUI`의 iOS 공개 기능을 화면별로 탐색한다.
/// - Important: 하위 화면으로 이동하므로 `NavigationView` 안에 배치한다.
struct UIDemoView: View {
    // 앱 실행 중 한 번만 등록한다. 같은 폰트를 다시 등록하면 실패로 집계된다.
    private static let registeredFontNames = Font.registerFonts()

    @State private var registeredFontCount = 0

    var body: some View {
        CommonDemoPage {
            CommonDemoListCard {
                CommonDemoLink("토스트 플레이그라운드", symbol: "text.bubble") {
                    ToastPlaygroundView()
                }
            }

            CommonDemoListCard("SwiftUI") {
                CommonDemoLink("공용 색상표", symbol: "paintpalette") {
                    PaletteDemoView()
                }
                CommonDemoLink("색상·폰트·텍스트", symbol: "textformat") {
                    SwiftUIStyleDemoView()
                }
                CommonDemoLink("흔들림·로딩·햅틱", symbol: "waveform") {
                    SwiftUIModifierDemoView()
                }
                CommonDemoLink("사이드바", symbol: "sidebar.left") {
                    SidebarDemoView()
                }
                CommonDemoLink("폼 검증·키보드 대응", symbol: "keyboard") {
                    ValidationFormDemoView()
                }
                CommonDemoLink("공유 시트·캘린더 내보내기", symbol: "square.and.arrow.up") {
                    SystemSheetDemoView()
                }
            }

            CommonDemoListCard("UIKit") {
                CommonDemoLink("제약·스택·뷰 확장", symbol: "square.stack.3d.up") {
                    UIKitDemoScreen(title: "제약·스택·뷰 확장") { UIKitLayoutDemoViewController() }
                }
                CommonDemoLink("기준선·부등호 제약·ToastView", symbol: "ruler") {
                    UIKitDemoScreen(title: "기준선·부등호·ToastView") { UIKitAnchorDemoViewController() }
                }
                CommonDemoLink("입력·Combine Publisher", symbol: "text.cursor") {
                    UIKitDemoScreen(title: "입력·Combine") { UIKitInputDemoViewController() }
                }
                CommonDemoLink("목록·nib 등록·자식 화면", symbol: "list.bullet") {
                    UIKitDemoScreen(title: "목록·스크롤") { UIKitListDemoViewController() }
                }
            }

            CommonDemoCard("번들 폰트") {
                LabeledValueRow(title: "등록한 폰트", value: "\(registeredFontCount) / \(FontType.allCases.count)")
            }
        }
        .navigationTitle("SoyBeanUI")
        .onAppear {
            registeredFontCount = Self.registeredFontNames.count
        }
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

// MARK: - 미리보기

/// Xcode 미리보기에서는 앱 진입점을 거치지 않으므로 번들 폰트를 직접 등록한다.
struct UIDemoView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            UIDemoView()
        }
        .loadCustomFontsForXcodePreviews()
    }
}
