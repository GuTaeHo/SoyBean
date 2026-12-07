import Combine
import SoyBean
import UIKit

/// baseline·좌우·부등호 제약과 `ToastView` 직접 배치를 조작한다.
final class UIKitAnchorDemoViewController: UIKitDemoScrollViewController {
    private enum Metrics {
        static let canvasInset: CGFloat = 16
        static let labelSpacing: CGFloat = 8
        static let minimumBoxWidth: CGFloat = 48
        static let maximumBoxWidthRatio: CGFloat = 0.8
        static let minimumHeightRatio: CGFloat = 0.25
        static let maximumBoxHeight: CGFloat = 64
        static let requestedWidthRange: ClosedRange<Float> = 0...480
        static let requestedWidthPriority: Float = 250
    }

    // MARK: - baseline

    private let baselineCanvas = UIView().then {
        $0.backgroundColor = .secondarySystemBackground
        $0.cornerRadius = UIKitDemo.cornerRadius
    }
    private let titleLabel = UILabel().then {
        $0.text = "큰 제목\n두 번째 줄"
        $0.font = .preferredFont(forTextStyle: .title1)
        $0.numberOfLines = 0
    }
    private let badgeLabel = UILabel().then {
        $0.text = "작은 배지"
        $0.font = .preferredFont(forTextStyle: .caption1)
        $0.textColor = .systemBlue
    }

    // MARK: - 부등호

    private let rangeCanvas = UIView().then {
        $0.backgroundColor = .secondarySystemBackground
        $0.cornerRadius = UIKitDemo.cornerRadius
    }
    private let rangeBox = UIView().then {
        $0.backgroundColor = UIColor(hex: "#10AC84")
        $0.cornerRadius = 6
    }
    private let rangeStatusLabel = UIKitDemo.makeCaption("")
    private var requestedWidth = CGFloat(Metrics.requestedWidthRange.upperBound / 2)

    override func viewDidLoad() {
        super.viewDidLoad()

        contentStack.addArrangedSubviews(
            makeBaselineSection(),
            makeRangeSection(),
            makeToastViewSection(),
            UIKitDemo.makeCodeSection(#"""
                let toast = ToastView(message: "안내", theme: .dark)
                """#)
        )
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        updateRangeStatus()
    }

    // MARK: - baseline 섹션

    private func makeBaselineSection() -> UIView {
        baselineCanvas.addSubviews(titleLabel, badgeLabel)
        titleLabel.snp.makeConstraints {
            $0.left.equalToSuperview(offset: Metrics.canvasInset)
            $0.top.equalToSuperview(offset: Metrics.canvasInset)
            $0.bottom.equalToSuperview(offset: -Metrics.canvasInset)
            $0.right.lessThanOrEqualTo(badgeLabel.leftAnchor, offset: -Metrics.labelSpacing)
        }
        alignBadge(toLastBaseline: false)

        let baselineControl = UIKitDemo.makeSegmentedControl(["firstBaseline", "lastBaseline"])
        Publishers.ControlProperty(control: baselineControl, event: .valueChanged, keyPath: \.selectedSegmentIndex)
            .dropFirst()
            .sink { [weak self] in self?.alignBadge(toLastBaseline: $0 == 1) }
            .store(in: &cancellables)

        return UIKitDemo.makeSection(
            title: "baseline · left/right",
            footer: """
            배지를 제목의 첫 줄 또는 마지막 줄 기준선에 맞춘다. \
            제목의 right는 배지 left 이하, 배지 right는 캔버스 right 이하로 제한한다.
            """,
            content: [baselineCanvas, UIKitDemo.makeLabeledRow("기준선", control: baselineControl)]
        )
    }

    private func alignBadge(toLastBaseline: Bool) {
        badgeLabel.snp.remakeConstraints {
            if toLastBaseline {
                $0.lastBaseline.equalTo(titleLabel.lastBaselineAnchor)
            } else {
                $0.firstBaseline.equalTo(titleLabel.firstBaselineAnchor)
            }
            $0.left.equalTo(titleLabel.rightAnchor, offset: Metrics.labelSpacing).priority(.defaultHigh)
            $0.right.lessThanOrEqualToSuperview(offset: -Metrics.canvasInset)
        }
        UIView.animate(withDuration: 0.25) {
            self.baselineCanvas.layoutIfNeeded()
        }
    }

    // MARK: - 부등호 섹션

    private func makeRangeSection() -> UIView {
        rangeCanvas.addSubview(rangeBox)
        rangeCanvas.snp.makeConstraints {
            $0.height.equalTo(Metrics.maximumBoxHeight + Metrics.canvasInset * 2)
        }
        rangeBox.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.top.greaterThanOrEqualToSuperview(offset: Metrics.canvasInset)
            $0.centerY.equalToSuperview()
            $0.leading.greaterThanOrEqualToSuperview(offset: Metrics.canvasInset)
            $0.width.equalTo(requestedWidth).priority(Metrics.requestedWidthPriority)
            $0.width.greaterThanOrEqualTo(Metrics.minimumBoxWidth)
            $0.width.lessThanOrEqualTo(rangeCanvas.widthAnchor, multiplier: Metrics.maximumBoxWidthRatio)
            $0.height.greaterThanOrEqualTo(rangeBox.widthAnchor, multiplier: Metrics.minimumHeightRatio)
            $0.height.lessThanOrEqualTo(Metrics.maximumBoxHeight)
            $0.height.equalTo(rangeBox.widthAnchor, multiplier: Metrics.minimumHeightRatio).priority(.defaultLow)
        }

        let slider = UISlider().then {
            $0.minimumValue = Metrics.requestedWidthRange.lowerBound
            $0.maximumValue = Metrics.requestedWidthRange.upperBound
            $0.value = Float(requestedWidth)
        }
        Publishers.ControlProperty(control: slider, event: .valueChanged, keyPath: \.value)
            .dropFirst()
            .sink { [weak self] in self?.requestBoxWidth(CGFloat($0)) }
            .store(in: &cancellables)

        return UIKitDemo.makeSection(
            title: "greaterThanOrEqual · lessThanOrEqual",
            footer: """
            요청 너비는 우선순위 \(Int(Metrics.requestedWidthPriority))로 두고, \
            최소 \(Int(Metrics.minimumBoxWidth))·최대 캔버스의 \(Int(Metrics.maximumBoxWidthRatio * 100))%로 제한한다. \
            높이는 너비의 \(Int(Metrics.minimumHeightRatio * 100))% 이상, \(Int(Metrics.maximumBoxHeight)) 이하이다.
            """,
            content: [rangeCanvas, UIKitDemo.makeLabeledRow("요청 너비", control: slider), rangeStatusLabel]
        )
    }

    private func requestBoxWidth(_ width: CGFloat) {
        requestedWidth = width
        // 우선순위까지 같아야 기존 제약과 매칭되므로 설치할 때와 같은 우선순위를 지정한다.
        rangeBox.snp.updateConstraints {
            $0.width.equalTo(width).priority(Metrics.requestedWidthPriority)
        }
        rangeCanvas.layoutIfNeeded()
        updateRangeStatus()
    }

    private func updateRangeStatus() {
        let frame = rangeBox.frame

        let status = "요청 \(Int(requestedWidth)) → 실제 \(Int(frame.width)) × \(Int(frame.height))"
        if rangeStatusLabel.text != status { rangeStatusLabel.text = status }
    }

    // MARK: - ToastView 섹션

    private func makeToastViewSection() -> UIView {
        let defaultToast = ToastView(message: "init(message:) · 시스템 테마")
        let fontToast = ToastView(message: "init(message:font:)", font: .custom(type: .nanumSquareRoundBold, size: 15))
        let lightToast = ToastView(message: "light 테마", font: .systemFont(ofSize: 14), theme: .light)
        let darkToast = ToastView(message: "dark 테마 · textColor 지정\n두 줄 메시지", theme: .dark).then {
            $0.textColor = .systemYellow
        }
        let toastStack = UIStackView(
            axis: .vertical,
            spacing: UIKitDemo.itemSpacing,
            alignment: .center,
            padding: NSDirectionalEdgeInsets(all: Metrics.canvasInset),
            subviews: [defaultToast, fontToast, lightToast, darkToast]
        ).then {
            $0.backgroundColor = .systemGray4
            $0.cornerRadius = UIKitDemo.cornerRadius
        }

        toastStack.arrangedSubviews.forEach { toast in
            toast.snp.makeConstraints {
                $0.width.lessThanOrEqualTo(toastStack.layoutMarginsGuide.widthAnchor, multiplier: 1)
            }
        }

        return UIKitDemo.makeSection(
            title: "ToastView 직접 배치",
            footer: "생성자별 결과와 테마·textColor를 화면에 고정 배치해 비교한다. 시스템 테마는 현재 화면 모드의 반대 색을 쓴다.",
            content: [toastStack]
        )
    }
}
