import Combine
import SoyBean
import UIKit

/// `snp` 제약, 스택 뷰, 뷰·레이어·색상·폰트 확장을 조작한다.
final class UIKitLayoutDemoViewController: UIKitDemoScrollViewController {
    /// 상자에 설치된 제약의 배치 방식이다.
    private enum BoxLayout {
        case corner
        case center
    }

    private enum Metrics {
        static let canvasHeight: CGFloat = 160
        static let boxSize: CGFloat = 64
        static let boxInsetStep: CGFloat = 16
        static let highlightLayerName = "demo.highlight"
        static let stackPreviewMinHeight: CGFloat = 72
        static let tileSize: CGFloat = 32
        static let palette = ["#FF5733", "#2E86DE", "#10AC84", "#F368E0"]
    }

    // MARK: - 제약

    private let constraintCanvas = UIView().then {
        $0.backgroundColor = .secondarySystemBackground
        $0.cornerRadius = UIKitDemo.cornerRadius
    }
    private let constraintBox = UIView().then {
        $0.backgroundColor = UIColor(hex: "#2E86DE")
        $0.cornerRadius = 8
    }
    private let constraintStatusLabel = UIKitDemo.makeCaption("")
    private let makeConstraintButton = UIKitDemo.makeButton("make")
    private var boxInset: CGFloat = 0
    private var boxLayout: BoxLayout?

    // MARK: - 뷰 확장

    private let decoratedView = UIView().then {
        $0.backgroundColor = .tertiarySystemFill
    }
    private let viewStatusLabel = UIKitDemo.makeCaption("")

    // MARK: - 스택 뷰

    private let previewStack = UIStackView(
        axis: .horizontal,
        spacing: UIKitDemo.itemSpacing,
        alignment: .center,
        padding: NSDirectionalEdgeInsets(all: UIKitDemo.itemSpacing)
    ).then {
        $0.backgroundColor = .secondarySystemBackground
    }
    private let axisControl = UIKitDemo.makeSegmentedControl(["가로", "세로"])
    private let distributionControl = UIKitDemo.makeSegmentedControl(["fill", "equally", "spacing"])
    private let paddingControl = UIKitDemo.makeSegmentedControl(["전체", "가로", "세로", "혼합"])

    // MARK: - 텍스트

    private let attributedLabel = UILabel().then {
        $0.numberOfLines = 0
    }
    private let underlineSwitch = UISwitch()
    private let strikethroughSwitch = UISwitch()
    private let kerningSlider = UISlider().then {
        $0.minimumValue = 0
        $0.maximumValue = 8
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        contentStack.addArrangedSubviews(
            makeConstraintSection(),
            makeViewExtensionSection(),
            makeStackSection(),
            makeAttributedTextSection(),
            UIKitDemo.makeCodeSection(#"""
                view.snp.makeConstraints { $0.centerX.equalToSuperview() }
                """#)
        )
        makeCornerConstraints()
        updateViewStatus()
        renderAttributedText()
    }

    // MARK: - 제약 섹션

    private func makeConstraintSection() -> UIView {
        constraintCanvas.addSubview(constraintBox)
        constraintCanvas.snp.makeConstraints {
            $0.height.equalTo(Metrics.canvasHeight)
        }

        let prepareButton = UIKitDemo.makeButton("prepare")
        let updateButton = UIKitDemo.makeButton("update")
        let remakeButton = UIKitDemo.makeButton("remake")
        let removeButton = UIKitDemo.makeButton("remove")

        makeConstraintButton.touchUpInsidePublisher
            .sink { [weak self] in self?.makeCornerConstraints() }
            .store(in: &cancellables)
        prepareButton.touchUpInsidePublisher
            .sink { [weak self] in self?.prepareCenterConstraints() }
            .store(in: &cancellables)
        updateButton.touchUpInsidePublisher
            .sink { [weak self] in self?.updateCornerConstraints() }
            .store(in: &cancellables)
        remakeButton.touchUpInsidePublisher
            .sink { [weak self] in self?.remakeCenterConstraints() }
            .store(in: &cancellables)
        removeButton.touchUpInsidePublisher
            .sink { [weak self] in self?.removeBoxConstraints() }
            .store(in: &cancellables)

        return UIKitDemo.makeSection(
            title: "snp 제약",
            footer: """
            make: 모서리 배치 제약을 설치한다. 기존 제약에 더해지므로 설치된 제약이 없을 때만 누를 수 있다.
            prepare: 중앙 배치 제약을 비활성 상태로 생성만 한다.
            update: 모서리 배치의 여백을 \(Int(Metrics.boxInsetStep))씩 늘리고, 캔버스를 벗어나기 전에 0으로 돌아간다. \
            설치된 제약이 없으면 새로 설치하고, 중앙 배치처럼 정의가 다르면 변경 없이 빈 배열을 반환한다.
            remake: 기존 제약을 해제하고 중앙 배치로 교체한다. remove: 설치한 제약을 모두 해제한다.
            너비는 우선순위 750의 고정값과 캔버스 너비 상한을 함께 둔다.
            """,
            content: [
                constraintCanvas,
                UIKitDemo.makeButtonRow([makeConstraintButton, prepareButton, updateButton]),
                UIKitDemo.makeButtonRow([remakeButton, removeButton]),
                constraintStatusLabel,
            ]
        )
    }

    private func makeCornerConstraints() {
        boxInset = 0
        let constraints = constraintBox.snp.makeConstraints { configureCorner($0, inset: boxInset) }

        boxLayout = .corner
        applyConstraintChange("make: \(constraints.count)개 설치·활성화 (여백 0)")
    }

    private func prepareCenterConstraints() {
        let constraints = constraintBox.snp.prepareConstraints { configureCenter($0) }
        let activeCount = constraints.filter(\.isActive).count

        // 준비한 제약은 `snp`가 추적하지 않으므로 활성화하지 않고 버린다.
        applyConstraintChange("prepare: \(constraints.count)개 생성, 활성 \(activeCount)개, 화면 변화 없음")
    }

    private func updateCornerConstraints() {
        let previousLayout = boxLayout
        let nextInset = boxInset + Metrics.boxInsetStep
        let inset = nextInset > Metrics.canvasHeight - Metrics.boxSize ? 0 : nextInset
        let constraints = constraintBox.snp.updateConstraints { configureCorner($0, inset: inset) }

        switch previousLayout {
        case .none:
            boxInset = inset
            boxLayout = .corner
            applyConstraintChange("update: 설치된 제약이 없어 \(constraints.count)개 새로 설치 (여백 \(Int(inset)))")
        case .corner:
            boxInset = inset
            applyConstraintChange("update: 상수 \(constraints.count)개 변경 (여백 \(Int(inset)))")
        case .center:
            applyConstraintChange("update: 중앙 배치와 정의가 달라 대응 제약 없음, 빈 배열 반환, 변경 없음")
        }
    }

    private func remakeCenterConstraints() {
        let constraints = constraintBox.snp.remakeConstraints { configureCenter($0) }

        boxLayout = .center
        applyConstraintChange("remake: 기존 제약 해제 후 중앙 배치 \(constraints.count)개 설치")
    }

    private func removeBoxConstraints() {
        constraintBox.snp.removeConstraints()

        boxLayout = nil
        applyConstraintChange("remove: 설치한 제약을 모두 해제, 위치와 크기 제약 없음")
    }

    private func configureCorner(_ make: SoyConstraintMaker, inset: CGFloat) {
        make.top.equalToSuperview(offset: inset)
        make.leading.equalToSuperview(offset: inset)
        make.width.equalTo(Metrics.boxSize).priority(.defaultHigh)
        make.width.lessThanOrEqualToSuperview(offset: -inset)
        make.height.equalTo(Metrics.boxSize)
    }

    private func configureCenter(_ make: SoyConstraintMaker) {
        make.centerX.equalToSuperview()
        make.centerY.equalToSuperview()
        make.width.equalTo(constraintCanvas.widthAnchor, multiplier: 0.5)
        make.height.equalTo(Metrics.boxSize)
    }

    private func applyConstraintChange(_ status: String) {
        constraintStatusLabel.text = status
        makeConstraintButton.isEnabled = boxLayout == nil
        UIView.animate(withDuration: 0.3) {
            self.constraintCanvas.layoutIfNeeded()
        }
    }

    // MARK: - 뷰 확장 섹션

    private func makeViewExtensionSection() -> UIView {
        decoratedView.snp.makeConstraints {
            $0.height.equalTo(Metrics.boxSize)
        }

        let hideButton = UIKitDemo.makeButton("hidden")
        let displayButton = UIKitDemo.makeButton("display")
        let shakeButton = UIKitDemo.makeButton("shake")
        let animatedSwitch = UISwitch().then { $0.isOn = true }
        let borderSlider = UISlider().then {
            $0.maximumValue = 8
            $0.value = 2
        }
        let radiusSlider = UISlider().then {
            $0.maximumValue = Float(Metrics.boxSize / 2)
            $0.value = Float(UIKitDemo.cornerRadius)
        }
        let colorControl = UIKitDemo.makeSegmentedControl(Metrics.palette)
        let layerButton = UIKitDemo.makeButton("레이어 추가·제거")

        hideButton.touchUpInsidePublisher
            .sink { [weak self] in
                self?.decoratedView.hidden(animated: animatedSwitch.isOn)
                self?.updateViewStatus()
            }
            .store(in: &cancellables)
        displayButton.touchUpInsidePublisher
            .sink { [weak self] in
                self?.decoratedView.display(animated: animatedSwitch.isOn)
                self?.updateViewStatus()
            }
            .store(in: &cancellables)
        shakeButton.touchUpInsidePublisher
            .sink { [weak self] in self?.decoratedView.shake() }
            .store(in: &cancellables)
        layerButton.touchUpInsidePublisher
            .sink { [weak self] in self?.toggleHighlightLayer() }
            .store(in: &cancellables)

        Publishers.ControlProperty(control: borderSlider, event: .valueChanged, keyPath: \.value)
            .sink { [weak self] in
                self?.decoratedView.borderWidth = CGFloat($0)
                self?.updateViewStatus()
            }
            .store(in: &cancellables)
        Publishers.ControlProperty(control: radiusSlider, event: .valueChanged, keyPath: \.value)
            .sink { [weak self] in
                self?.decoratedView.cornerRadius = CGFloat($0)
                self?.updateViewStatus()
            }
            .store(in: &cancellables)
        Publishers.ControlProperty(control: colorControl, event: .valueChanged, keyPath: \.selectedSegmentIndex)
            .compactMap { Metrics.palette[safe: $0] }
            .sink { [weak self] hex in
                self?.decoratedView.borderColor = UIColor(hex: hex)
                self?.updateViewStatus()
            }
            .store(in: &cancellables)

        return UIKitDemo.makeSection(
            title: "UIView 확장",
            footer: """
            hidden·display는 isHidden과 alpha를 함께 변경한다. shake는 오류 햅틱을 함께 실행한다.
            슬라이더와 색상은 Publishers.ControlProperty로 구독한다.
            """,
            content: [
                decoratedView,
                UIKitDemo.makeButtonRow([hideButton, displayButton, shakeButton]),
                UIKitDemo.makeLabeledRow("애니메이션", control: animatedSwitch),
                UIKitDemo.makeLabeledRow("borderWidth", control: borderSlider),
                UIKitDemo.makeLabeledRow("cornerRadius", control: radiusSlider),
                UIKitDemo.makeLabeledRow("borderColor", control: colorControl),
                layerButton,
                viewStatusLabel,
            ]
        )
    }

    private func toggleHighlightLayer() {
        let layer = decoratedView.layer

        if layer.isExistLayer(name: Metrics.highlightLayerName) {
            layer.removeLayer(name: Metrics.highlightLayerName)
        } else {
            let highlight = CALayer()
            highlight.name = Metrics.highlightLayerName
            highlight.backgroundColor = UIColor(hex: "#F368E0", alpha: 0.4).cgColor
            highlight.frame = decoratedView.bounds.insetBy(dx: Metrics.boxInsetStep, dy: Metrics.boxInsetStep)
            layer.addSublayer(highlight)
        }
        updateViewStatus()
    }

    private func updateViewStatus() {
        let origin = decoratedView.convert(to: view)
        let hasLayer = decoratedView.layer.isExistLayer(name: Metrics.highlightLayerName)
        let hex = decoratedView.borderColor?.toHexString() ?? "없음"

        viewStatusLabel.text = """
        isHidden: \(decoratedView.isHidden)
        alpha: \(decoratedView.alpha)
        borderWidth: \(Int(decoratedView.borderWidth))
        cornerRadius: \(Int(decoratedView.cornerRadius))
        borderColor: \(hex)
        레이어 존재: \(hasLayer)
        화면 좌표 원점: (\(Int(origin.x)),: \(Int(origin.y)))
        """
    }

    // MARK: - 스택 섹션

    private func makeStackSection() -> UIView {
        previewStack.snp.makeConstraints {
            $0.height.greaterThanOrEqualTo(Metrics.stackPreviewMinHeight)
        }

        let addButton = UIKitDemo.makeButton("추가")
        let removeButton = UIKitDemo.makeButton("마지막 제거")
        let clearButton = UIKitDemo.makeButton("모두 제거")

        addButton.touchUpInsidePublisher
            .sink { [weak self] in self?.addTiles() }
            .store(in: &cancellables)
        removeButton.touchUpInsidePublisher
            .sink { [weak self] in self?.previewStack.removeSubview(self?.previewStack.arrangedSubviews.last) }
            .store(in: &cancellables)
        clearButton.touchUpInsidePublisher
            .sink { [weak self] in self?.previewStack.removeAllSubviews() }
            .store(in: &cancellables)
        Publishers.Merge3(
            axisControl.controlEventPublisher(for: .valueChanged),
            distributionControl.controlEventPublisher(for: .valueChanged),
            paddingControl.controlEventPublisher(for: .valueChanged)
        )
        .sink { [weak self] in self?.applyStackOptions() }
        .store(in: &cancellables)

        addTiles()

        return UIKitDemo.makeSection(
            title: "UIStackView",
            footer: """
            init(axis:spacing:alignment:distribution:padding:subviews:)로 만든 스택에 \
            addArrangedSubviews로 두 개씩 추가한다.
            """,
            content: [
                previewStack,
                UIKitDemo.makeLabeledRow("axis", control: axisControl),
                UIKitDemo.makeLabeledRow("distribution", control: distributionControl),
                UIKitDemo.makeLabeledRow("padding", control: paddingControl),
                UIKitDemo.makeButtonRow([addButton, removeButton, clearButton]),
            ]
        )
    }

    private func addTiles() {
        let count = previewStack.arrangedSubviews.count

        previewStack.addArrangedSubviews(makeTile(index: count), makeTile(index: count + 1))
    }

    private func makeTile(index: Int) -> UIView {
        let hex = Metrics.palette[index % Metrics.palette.count]
        let tile = UILabel().then {
            $0.text = "\(index + 1)"
            $0.textAlignment = .center
            $0.textColor = .white
            $0.backgroundColor = UIColor(hex: hex)
            $0.cornerRadius = 6
        }
        tile.snp.makeConstraints {
            $0.width.greaterThanOrEqualTo(Metrics.tileSize)
            $0.height.greaterThanOrEqualTo(Metrics.tileSize)
        }
        return tile
    }

    private func applyStackOptions() {
        let distributions: [UIStackView.Distribution] = [.fill, .fillEqually, .equalSpacing]

        previewStack.axis = axisControl.selectedSegmentIndex == 0 ? .horizontal : .vertical
        previewStack.distribution = distributions[safe: distributionControl.selectedSegmentIndex] ?? .fill
        previewStack.directionalLayoutMargins = stackPadding
        UIView.animate(withDuration: 0.25) {
            self.contentStack.layoutIfNeeded()
        }
    }

    private var stackPadding: NSDirectionalEdgeInsets {
        let inset = UIKitDemo.itemSpacing * 2

        switch paddingControl.selectedSegmentIndex {
        case 1: return NSDirectionalEdgeInsets(horizontal: inset)
        case 2: return NSDirectionalEdgeInsets(vertical: inset)
        case 3: return NSDirectionalEdgeInsets(horizontal: inset * 2, vertical: inset / 2)
        default: return NSDirectionalEdgeInsets(all: UIKitDemo.itemSpacing)
        }
    }

    // MARK: - 텍스트 섹션

    private func makeAttributedTextSection() -> UIView {
        Publishers.Merge3(
            underlineSwitch.controlEventPublisher(for: .valueChanged),
            strikethroughSwitch.controlEventPublisher(for: .valueChanged),
            kerningSlider.controlEventPublisher(for: .valueChanged)
        )
        .sink { [weak self] in self?.renderAttributedText() }
        .store(in: &cancellables)

        return UIKitDemo.makeSection(
            title: "AttributedStringBuilder · UIFont.custom",
            footer: """
            기본 속성 위에 조각별 속성을 덮어쓴다. 번들 폰트가 등록되지 않았으면 시스템 폰트로 대체된다. \
            styledText는 AttributedString 그대로, 이중 밑줄 조각은 toMutable로 변환해 추가한다.
            """,
            content: [
                attributedLabel,
                UIKitDemo.makeLabeledRow("밑줄", control: underlineSwitch),
                UIKitDemo.makeLabeledRow("취소선", control: strikethroughSwitch),
                UIKitDemo.makeLabeledRow("자간", control: kerningSlider),
            ]
        )
    }

    private func renderAttributedText() {
        let kerning = CGFloat(kerningSlider.value)
        let styled = AttributedString.styledText(
            "styledText",
            fontType: .IBMPlexMedium,
            fontSize: 14,
            fontColor: .systemTeal
        )
        let mutable = styled.toMutable
        let underlineRange = NSRange(location: 0, length: 6)

        // `toMutable`로 변환한 문자열에 범위 속성을 추가한다.
        mutable.addAttribute(.underlineStyle, value: NSUnderlineStyle.double.rawValue, range: underlineRange)

        let text: NSMutableAttributedString? = AttributedStringBuilder
            .factory(default: [.customFont(.pretendardRegular, size: 16), .foregroundColor(.label), .lineSpacing(4)])
            .text("SoyBean", attributes: [
                .font(.custom(type: .nanumSquareRoundExtraBold, size: 22)),
                .foregroundColor(UIColor(hex: "#10AC84")),
                .kerning(kerning),
            ])
            .space()
            .text("2.2.0", attributes: [.backgroundColor(.systemYellow), .baselineOffset(6)])
            .newLine()
            .text("밑줄과 취소선", attributes: [
                .underline(underlineSwitch.isOn, color: .systemBlue),
                .strikethrough(strikethroughSwitch.isOn, color: .systemRed),
            ])
            .tab()
            .text("외곽선", attributes: [.stroke(.systemOrange, lineWidth: -2), .foregroundColor(.systemBackground)])
            .newLine()
            .text("spaces(4)")
            .spaces(4, attributes: [.backgroundColor(.systemGray4)])
            .text("tabs(2)")
            .tabs(2, attributes: [.backgroundColor(.systemGray5)])
            .text("끝")
            .newLine()
            .attributedText(styled)
            .space()
            .attributedText(mutable)
            .newLines(2)
            .text("가운데 정렬 문단, tracking 2", attributes: [
                .textAlignment(.center),
                .tracking(2),
                .customFont(.IBMPlexLight, size: 14),
            ])
            .newLine()
            .text("한 줄로 자르는 매우 긴 문단입니다. 문단 스타일과 줄 바꿈 모드를 함께 지정합니다.", attributes: [
                .paragraphStyle(NSParagraphStyle.default),
                .lineBreakMode(.byTruncatingMiddle, strategy: .hangulWordPriority),
            ])
            .build()

        attributedLabel.attributedText = text
    }
}
