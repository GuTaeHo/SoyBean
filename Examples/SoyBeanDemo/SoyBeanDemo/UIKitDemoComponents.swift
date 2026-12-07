import Combine
import SoyBean
import UIKit

/// UIKit 데모 화면이 공통으로 사용하는 간격과 구성 요소를 만든다.
enum UIKitDemo {
    static let screenInset: CGFloat = 16
    static let sectionSpacing: CGFloat = 16
    static let itemSpacing: CGFloat = 8
    static let cornerRadius: CGFloat = 12
    /// SwiftUI 데모의 `contentMaxWidth()` 기본값과 같은 최대 콘텐츠 너비다.
    static let maxContentWidth: CGFloat = 744

    /// 제목·설명·내용을 세로로 배치한 섹션을 만든다.
    static func makeSection(title: String, footer: String? = nil, runButton: UIButton? = nil, content: [UIView]) -> UIStackView {
        let titleLabel = UILabel().then {
            $0.text = title
            $0.font = .preferredFont(forTextStyle: .headline)
            $0.numberOfLines = 0
        }
        let header: UIView
        if let runButton {
            runButton.accessibilityLabel = runButton.configuration?.title
            runButton.configuration?.title = nil
            runButton.configuration?.image = UIImage(systemName: "play.fill")
            runButton.setContentHuggingPriority(.required, for: .horizontal)
            header = UIStackView(axis: .horizontal, spacing: itemSpacing, alignment: .center, subviews: [titleLabel, runButton])
        } else {
            header = titleLabel
        }

        let items = content.map { view -> UIView in
            if let button = view as? UIButton { return makeButtonRow([button]) }

            return view
        }
        let stack = UIStackView(
            axis: .vertical,
            spacing: itemSpacing,
            padding: NSDirectionalEdgeInsets(all: screenInset),
            subviews: [header] + items
        )
        stack.backgroundColor = .secondarySystemGroupedBackground
        stack.layer.cornerRadius = DemoMetrics.cornerRadius
        stack.layer.cornerCurve = .continuous

        if let footer { stack.addArrangedSubview(makeCaption(footer)) }

        return stack
    }

    /// Swift 사용 예시를 글자 크기 설정에 맞춘 고정폭 텍스트로 표시한다.
    static func makeCodeSection(_ code: String) -> UIView {
        let label = makeCaption(code)
        let font = UIFont.monospacedSystemFont(ofSize: 13, weight: .regular)
        label.font = UIFontMetrics(forTextStyle: .footnote).scaledFont(for: font)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .label
        return makeSection(title: "예시 코드", content: [label])
    }

    /// 보조 설명 라벨을 만든다.
    static func makeCaption(_ text: String) -> UILabel {
        UILabel().then {
            $0.text = text
            $0.font = .preferredFont(forTextStyle: .footnote)
            $0.textColor = .secondaryLabel
            $0.numberOfLines = 0
        }
    }

    /// 시스템 글래스 버튼을 만들고 이전 버전에서는 반투명 캡슐을 표시한다.
    static func makeButton(_ title: String) -> UIButton {
        var configuration: UIButton.Configuration
        #if compiler(>=6.2)
        if #available(iOS 26, *) {
            configuration = .glass()
        } else {
            configuration = materialButtonConfiguration()
        }
        #else
        configuration = materialButtonConfiguration()
        #endif

        configuration.baseForegroundColor = .label
        configuration.title = title
        configuration.cornerStyle = .capsule
        configuration.buttonSize = .small
        return DemoActionButton(configuration: configuration)
    }

    private static func materialButtonConfiguration() -> UIButton.Configuration {
        var configuration = UIButton.Configuration.plain()
        configuration.background.visualEffect = UIBlurEffect(style: .systemThinMaterial)
        configuration.background.strokeColor = .separator
        configuration.background.strokeWidth = 1
        return configuration
    }

    /// 버튼을 제목 너비로 오른쪽에 모아 배치한다.
    static func makeButtonRow(_ buttons: [UIButton]) -> UIStackView {
        let row = DemoActionStack(axis: .horizontal, spacing: itemSpacing, alignment: .center, subviews: buttons)
        row.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
        return UIStackView(axis: .vertical, alignment: .trailing, subviews: [row])
    }

    /// 선택 위치를 지정한 분할 컨트롤을 만든다.
    static func makeSegmentedControl(_ items: [String], selectedIndex: Int = 0) -> UISegmentedControl {
        UISegmentedControl(items: items).then {
            $0.selectedSegmentIndex = selectedIndex
        }
    }

    /// 분할 선택기는 제목 아래에서 전체 너비를 사용하고 나머지 컨트롤은 제목 옆에 배치한다.
    static func makeLabeledRow(_ title: String, control: UIView) -> UIStackView {
        let label = UILabel().then {
            $0.text = title
            $0.font = .preferredFont(forTextStyle: .subheadline)
            $0.adjustsFontForContentSizeCategory = true
            $0.numberOfLines = 0
            $0.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        }
        if control is UISegmentedControl {
            return UIStackView(axis: .vertical, spacing: itemSpacing, subviews: [label, control])
        }

        return UIStackView(axis: .horizontal, spacing: itemSpacing, alignment: .center, subviews: [label, control])
    }
}

/// 접근성 글자 크기에서는 여러 버튼이 각자의 제목 너비를 사용하도록 세로로 배치한다.
private final class DemoActionStack: UIStackView {
    override func layoutSubviews() {
        let stacksVertically = traitCollection.preferredContentSizeCategory.isAccessibilityCategory
        let targetAxis: NSLayoutConstraint.Axis = stacksVertically ? .vertical : .horizontal
        if axis != targetAxis {
            axis = targetAxis
            alignment = stacksVertically ? .trailing : .center
        }

        super.layoutSubviews()
    }
}

/// 캡슐 모양을 유지하면서 작은 UIKit 버튼의 터치 범위를 확보한다.
private final class DemoActionButton: UIButton {
    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: max(44, size.width), height: size.height)
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        let inset = min(0, (bounds.height - 44) / 2)
        return bounds.insetBy(dx: 0, dy: inset).contains(point)
    }
}

/// 세로 스크롤 안에 섹션을 쌓는 UIKit 데모 화면의 기반이다.
class UIKitDemoScrollViewController: UIViewController, CancellableBag {
    var cancellables = Set<AnyCancellable>()

    let scrollView = UIScrollView().then {
        $0.alwaysBounceVertical = true
        $0.keyboardDismissMode = .interactive
    }

    let contentStack = UIStackView(
        axis: .vertical,
        spacing: UIKitDemo.sectionSpacing,
        padding: NSDirectionalEdgeInsets(all: UIKitDemo.screenInset)
    )

    /// 화면 너비와 최대 콘텐츠 너비 중 작은 값을 `viewWillLayoutSubviews()`에서 반영한다.
    private lazy var contentWidthConstraint = contentStack.widthAnchor.constraint(
        equalToConstant: UIKitDemo.maxContentWidth
    )

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemGroupedBackground
        view.tintColor = .label
        view.addSubviews(scrollView)
        scrollView.addSubview(contentStack)
        scrollView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide.topAnchor)
            $0.leading.equalToSuperview()
            $0.trailing.equalToSuperview()
            // 키보드가 올라오면 스크롤 영역을 키보드 위로 줄인다.
            $0.bottom.equalTo(view.keyboardLayoutGuide.topAnchor)
        }
        // 가로 스크롤을 막고, iPad처럼 넓은 화면에서는 콘텐츠를 최대 너비로 제한해 가운데 정렬한다.
        scrollView.contentLayoutGuide.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor).isActive = true
        contentStack.snp.makeConstraints {
            $0.top.equalTo(scrollView.contentLayoutGuide.topAnchor)
            $0.bottom.equalTo(scrollView.contentLayoutGuide.bottomAnchor)
            $0.centerX.equalTo(scrollView.contentLayoutGuide.centerXAnchor)
        }
        contentWidthConstraint.isActive = true
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()

        // 우선순위 999의 화면 너비 제약으로 최솟값을 구하면 넓은 화면에서 그 제약이 항상 위반되어
        // 하위 스택의 너비가 모호해지고 섹션이 화면 밖으로 넓어지므로 너비를 직접 계산한다.
        let width = min(UIKitDemo.maxContentWidth, view.bounds.width)
        guard width > 0, contentWidthConstraint.constant != width else { return }

        contentWidthConstraint.constant = width
    }
}
