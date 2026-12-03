import SwiftUI
import UIKit

/// UIKit 데모 뷰 컨트롤러를 SwiftUI 내비게이션 안에 표시한다.
struct UIKitDemoScreen<Controller: UIViewController>: View {
    let title: String
    let makeController: () -> Controller

    var body: some View {
        ControllerContainer(makeController: makeController)
            .ignoresSafeArea(.keyboard)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
    }
}

/// 뷰 컨트롤러를 한 번 생성해 유지한다.
private struct ControllerContainer<Controller: UIViewController>: UIViewControllerRepresentable {
    let makeController: () -> Controller

    func makeUIViewController(context: Context) -> Controller {
        makeController()
    }

    func updateUIViewController(_ uiViewController: Controller, context: Context) { }
}
