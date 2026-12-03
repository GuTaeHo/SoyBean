#if os(iOS)
#if DEBUG
import SwiftUI
#endif
import UIKit

/// 명시적으로 선택할 수 있는 iOS 토스트의 등장과 퇴장 효과입니다.
public enum ToastMotion {
    /// 안전 영역 상단으로 물방울처럼 내려오고 등장 동작을 역재생하며 퇴장합니다.
    case dropFromTop
    /// 화면 중앙에서 탄성 있게 펼쳐지고 본문을 흐리며 같은 중심으로 접힙니다.
    case foldAtCenter
}

@MainActor
extension ToastMotion {
    private enum Curve {
        case easeOut, settle, linear

        func timingFunction(reversed: Bool) -> CAMediaTimingFunction {
            let y: (Float, Float)
            switch self {
            case .easeOut: y = (1, 1)
            case .settle: y = (0, 1)
            case .linear: y = (1.0 / 3, 2.0 / 3)
            }
            return CAMediaTimingFunction(controlPoints: 1.0 / 3, reversed ? 1 - y.1 : y.0,
                                         2.0 / 3, reversed ? 1 - y.0 : y.1)
        }
    }

    private var duration: TimeInterval { self == .dropFromTop ? 0.50 : 0.38 }

    func play(on toast: ToastView, exiting: Bool, completion: @escaping @MainActor () -> Void) {
        CATransaction.begin()
        CATransaction.setCompletionBlock(completion)
        if exiting { toast.alpha = 0 }
        switch self {
        case .dropFromTop:
            playDrop(on: toast, reversed: exiting)
        case .foldAtCenter:
            playFold(on: toast, exiting: exiting)
        }
        CATransaction.commit()
    }

    private func playDrop(on toast: ToastView, reversed: Bool) {
        let path = [
            pose(width: 0.12, height: 0.44),
            pose(width: 0.32, height: 1.34),
            pose(width: 0.94, height: 0.69),
            pose(width: 1.08, height: 0.95),
            pose(width: 1, height: 1),
        ]
        // 낙하 위치를 크기와 별도로 보간해 물방울의 형태가 변하는 순간에도 이동 속도가 이어진다.
        let descent = track("position.y", [-82, 8, 0], times: [0, 0.68, 1],
                            curves: [.settle, .settle], reversed: reversed)
        descent.isAdditive = true
        toast.layer.add(descent, forKey: "toast.descent")
        toast.layer.add(track("transform", path, times: [0, 0.32, 0.68, 0.84, 1],
                              curves: [.settle, .settle, .settle, .settle], reversed: reversed), forKey: "toast.drop")
        toast.layer.add(track("opacity", [0, 1, 1], times: [0, 0.22, 1],
                              curves: [.easeOut, .linear], reversed: reversed), forKey: "toast.fade")
        toast.messageLayer.add(track("opacity", [0, 0, 1], times: [0, 0.57, 1],
                                     curves: [.linear, .settle], reversed: reversed), forKey: "toast.message")
    }

    private func playFold(on toast: ToastView, exiting: Bool) {
        let full = pose(width: 1, height: 1)
        if exiting {
            toast.layer.add(track("transform", [full, pose(width: 0.065, height: 0.24)], times: [0, 1],
                                  curves: [.settle]), forKey: "toast.fold")
            toast.layer.add(track("opacity", [1, 0], times: [0, 1], curves: [.easeOut]), forKey: "toast.fade")
            toast.messageLayer.add(track("opacity", [1, 0, 0], times: [0, 0.38, 1],
                                         curves: [.easeOut, .linear]), forKey: "toast.message")
        } else {
            let path = [pose(width: 0.055, height: 0.24), pose(width: 1.045, height: 1.025), full]
            toast.layer.add(track("transform", path, times: [0, 0.70, 1],
                                  curves: [.settle, .settle]), forKey: "toast.fold")
            toast.layer.add(track("opacity", [0, 1, 1], times: [0, 0.20, 1],
                                  curves: [.easeOut, .linear]), forKey: "toast.fade")
            toast.messageLayer.add(track("opacity", [0, 0, 1, 1], times: [0, 0.23, 0.65, 1],
                                         curves: [.linear, .settle, .linear]), forKey: "toast.message")
        }
    }

    private func pose(width: CGFloat, height: CGFloat) -> NSValue {
        NSValue(caTransform3D: CATransform3DMakeScale(width, height, 1))
    }

    private func track(
        _ path: String, _ values: [Any], times: [Double], curves: [Curve], reversed: Bool = false
    ) -> CAKeyframeAnimation {
        let animation = CAKeyframeAnimation(keyPath: path)
        animation.values = reversed ? Array(values.reversed()) : values
        let keyTimes = reversed ? times.reversed().map { 1 - $0 } : times
        animation.keyTimes = keyTimes.map { NSNumber(value: $0) }
        let keyCurves = reversed ? Array(curves.reversed()) : curves
        animation.timingFunctions = keyCurves.map { $0.timingFunction(reversed: reversed) }
        animation.duration = duration
        animation.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
        return animation
    }
}

#if DEBUG
@available(iOS 17, *)
#Preview("토스트 모션") {
    let controller = UIViewController()
    let stack = UIStackView()
    stack.axis = .vertical
    stack.spacing = 16

    for (title, motion) in [("위에서 내려오기", ToastMotion.dropFromTop), ("중앙에서 펼치기", .foldAtCenter)] {
        let action = UIAction(title: title) { [weak controller] _ in
            controller?.view.window?.sbShowToast(message: title, motion: motion)
        }
        stack.addArrangedSubview(UIButton(configuration: .tinted(), primaryAction: action))
    }

    stack.translatesAutoresizingMaskIntoConstraints = false
    controller.view.addSubview(stack)
    NSLayoutConstraint.activate([
        stack.centerXAnchor.constraint(equalTo: controller.view.centerXAnchor),
        stack.centerYAnchor.constraint(equalTo: controller.view.centerYAnchor),
    ])
    return controller
}
#endif
#endif
