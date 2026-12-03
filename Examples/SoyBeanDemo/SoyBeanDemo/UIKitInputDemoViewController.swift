import Combine
import SoyBean
import UIKit

/// 키보드 툴바, 클로저 바 버튼, UIKit Combine Publisher, 스크롤 이동, 화면 계층 조회를 조작한다.
final class UIKitInputDemoViewController: UIKitDemoScrollViewController {
    private enum Metrics {
        static let tapAreaHeight: CGFloat = 72
        static let refreshDelayNanoseconds: UInt64 = 1_500_000_000
    }

    private let scrollTargetLabel = UIKitDemo.makeCaption("▶︎ 스크롤 대상 섹션")
    private let textField = DemoUIKitTextField().then {
        $0.placeholder = "입력하면 textPublisher가 전달한다"
        $0.text = "초기값"
    }
    private let textStatusLabel = UIKitDemo.makeCaption("")
    private let toolbarModeControl = UIKitDemo.makeSegmentedControl(["기본 닫기", "클로저"])
    private let chainedFields = ["이름", "이메일", "메모"].map { placeholder in
        DemoUIKitTextField().then {
            $0.placeholder = placeholder
        }
    }
    private let eventLogLabel = UIKitDemo.makeCaption("이벤트 기록이 여기에 표시된다.")
    private let refreshStatusLabel = UIKitDemo.makeCaption("")
    private let hierarchyLabel = UIKitDemo.makeCaption("")
    private var tapCount = 0

    override func viewDidLoad() {
        super.viewDidLoad()

        // 포커스한 입력란은 키보드 위로 스크롤하고 본문은 투명한 툴바 뒤까지 표시한다.
        scrollView.clipsToBounds = false
        view.clipsToBounds = true

        contentStack.addArrangedSubviews(
            makeScrollSection(),
            makeTextFieldSection(),
            makeChainedFieldSection(),
            makeBarButtonSection(),
            makePublisherSection(),
            makeRefreshSection(),
            makeHierarchySection()
        )
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        updateHierarchyStatus()
    }

    // MARK: - 스크롤 이동

    private func makeScrollSection() -> UIView {
        let destinations: [(String, UIScrollView.VerticalScrollDestination)] = [
            ("상단", .top),
            ("하단", .bottom),
            ("대상 섹션", .view(scrollTargetLabel)),
            ("계층 밖 뷰", .view(UIView())),
        ]
        let menuButton = UIKitDemo.makeButton("이동할 위치 선택")
        menuButton.menu = UIMenu(children: destinations.map { title, destination in
            UIAction(title: title) { [weak self] _ in
                self?.scrollView.scroll(to: destination)
            }
        })
        menuButton.showsMenuAsPrimaryAction = true

        return UIKitDemo.makeSection(
            title: "UIScrollView.scroll(to:)",
            footer: "스크롤 뷰의 하위 뷰가 아닌 대상은 현재 위치를 유지한다.",
            content: [menuButton]
        )
    }

    // MARK: - 텍스트 필드

    private func makeTextFieldSection() -> UIView {
        textField.textPublisher
            .sink { [weak self] text in
                self?.textStatusLabel.text = "textPublisher: \"\(text ?? "")\" (\(text?.count ?? 0)자)"
            }
            .store(in: &cancellables)
        Publishers.ControlProperty(control: toolbarModeControl, event: .valueChanged, keyPath: \.selectedSegmentIndex)
            .sink { [weak self] in self?.installDoneToolbar(usesClosure: $0 == 1) }
            .store(in: &cancellables)

        return UIKitDemo.makeSection(
            title: "addDoneButtonOnKeyboard · textPublisher",
            footer: "기본 닫기는 doneButtonAction으로 키보드를 내리고, 클로저 모드는 전달한 클로저만 실행한다.",
            content: [
                textField,
                UIKitDemo.makeLabeledRow("툴바", control: toolbarModeControl),
                textStatusLabel,
            ]
        )
    }

    private func installDoneToolbar(usesClosure: Bool) {
        guard usesClosure else {
            textField.addDoneButtonOnKeyboard()
            textField.reloadInputViews()
            return
        }

        textField.addDoneButtonOnKeyboard(title: "지우고 닫기") { [weak self] _ in
            self?.textField.text = ""
            self?.textField.sendActions(for: .editingChanged)
            self?.textField.resignFirstResponder()
        }
        textField.reloadInputViews()
    }

    private func makeChainedFieldSection() -> UIView {
        for (index, field) in chainedFields.enumerated() {
            field.addPreviousNextDoneOnKeyboard(
                isPreviousEnabled: index > 0,
                isNextEnabled: index < chainedFields.count - 1,
                previousClosure: { [weak self] _ in self?.focusChainedField(at: index - 1) },
                nextClosure: { [weak self] _ in self?.focusChainedField(at: index + 1) }
            )
        }

        return UIKitDemo.makeSection(
            title: "addPreviousNextDoneOnKeyboard",
            footer: "첫 항목은 이전, 마지막 항목은 다음 버튼을 비활성화한다.",
            content: chainedFields
        )
    }

    private func focusChainedField(at index: Int) {
        chainedFields[safe: index]?.becomeFirstResponder()
    }

    // MARK: - 바 버튼

    private func makeBarButtonSection() -> UIView {
        let toolbar = UIToolbar()
        let titleItem = UIBarButtonItem(title: "제목 버튼", style: .plain) { [weak self] _ in
            self?.appendEvent("UIBarButtonItem(title:) 클로저 실행")
        }
        let starImage = UIImage(systemName: "star.fill") ?? UIImage()
        let imageItem = UIBarButtonItem(image: starImage, style: .plain) { [weak self] item in
            item.tintColor = item.tintColor == .systemYellow ? nil : .systemYellow
            self?.appendEvent("UIBarButtonItem(image:) 클로저 실행")
        }
        toolbar.setItems([titleItem, .flexibleSpace(), imageItem], animated: false)

        return UIKitDemo.makeSection(
            title: "UIBarButtonItem 클로저",
            content: [toolbar]
        )
    }

    // MARK: - Publisher

    private func makePublisherSection() -> UIView {
        let tapArea = UILabel().then {
            $0.text = "한 번 또는 두 번 탭"
            $0.textAlignment = .center
            $0.backgroundColor = .secondarySystemBackground
            $0.cornerRadius = UIKitDemo.cornerRadius
            $0.isUserInteractionEnabled = true
        }
        tapArea.snp.makeConstraints {
            $0.height.equalTo(Metrics.tapAreaHeight)
        }
        let doubleTapRecognizer = UITapGestureRecognizer().then {
            $0.numberOfTapsRequired = 2
        }
        let stepper = UIStepper()
        let toggle = UISwitch()
        let datePicker = UIDatePicker().then {
            $0.datePickerMode = .date
            $0.preferredDatePickerStyle = .compact
        }

        tapArea.tapPublisher
            .sink { [weak self] recognizer in
                guard let self else { return }

                self.tapCount += 1
                let location = recognizer.location(in: recognizer.view)
                self.appendEvent("tapPublisher \(self.tapCount)회 · (\(Int(location.x)), \(Int(location.y)))")
            }
            .store(in: &cancellables)
        UITapGestureRecognizer.GesturePublisher(recognizer: doubleTapRecognizer, view: tapArea)
            .sink { [weak self] _ in self?.appendEvent("GesturePublisher 두 번 탭") }
            .store(in: &cancellables)
        Publishers.ControlProperty(control: stepper, event: .valueChanged, keyPath: \.value)
            .dropFirst()
            .sink { [weak self] in self?.appendEvent("UIStepper 값 \(Int($0))") }
            .store(in: &cancellables)
        Publishers.ControlEvent(control: toggle, event: .valueChanged)
            .sink { [weak self] in self?.appendEvent("UISwitch valueChanged → \(toggle.isOn)") }
            .store(in: &cancellables)
        Publishers.ControlProperty(control: datePicker, event: .defaultValueEvents, keyPath: \.date)
            .dropFirst()
            .map { $0.formatted(date: .abbreviated, time: .omitted) }
            .sink { [weak self] in self?.appendEvent("UIDatePicker \($0)") }
            .store(in: &cancellables)

        return UIKitDemo.makeSection(
            title: "tapPublisher · ControlEvent · ControlProperty",
            footer: """
            tapPublisher는 한 번 탭을, 직접 만든 GesturePublisher는 두 번 탭 인식기를 사용한다. \
            UISwitch는 Publishers.ControlEvent를 직접 생성한다. \
            ControlProperty는 구독 시점의 현재 값을 먼저 전달하므로 dropFirst로 초기값을 제외했다.
            """,
            content: [
                tapArea,
                UIKitDemo.makeLabeledRow("UIStepper", control: stepper),
                UIKitDemo.makeLabeledRow("UISwitch", control: toggle),
                UIKitDemo.makeLabeledRow("UIDatePicker", control: datePicker),
                eventLogLabel,
            ]
        )
    }

    private func appendEvent(_ event: String) {
        eventLogLabel.text = event
    }

    // MARK: - 새로고침

    private func makeRefreshSection() -> UIView {
        let refreshControl = UIRefreshControl()
        scrollView.refreshControl = refreshControl

        refreshControl.isRefreshingPublisher
            .sink { [weak self] isRefreshing in
                let time = Date().formatted(date: .omitted, time: .standard)
                self?.refreshStatusLabel.text = "isRefreshingPublisher: \(isRefreshing) · \(time)"
            }
            .store(in: &cancellables)
        refreshControl.controlEventPublisher(for: .valueChanged)
            .sink { [weak refreshControl] in
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: Metrics.refreshDelayNanoseconds)
                    refreshControl?.endRefreshing()
                }
            }
            .store(in: &cancellables)

        return UIKitDemo.makeSection(
            title: "UIRefreshControl.isRefreshingPublisher",
            footer: "화면을 아래로 당겨 새로고침한다. endRefreshing은 컨트롤 이벤트를 보내지 않으므로 종료 시점의 false는 전달되지 않는다.",
            content: [scrollTargetLabel, refreshStatusLabel]
        )
    }

    // MARK: - 화면 계층

    private func makeHierarchySection() -> UIView {
        let refreshButton = UIKitDemo.makeButton("다시 조회")
        refreshButton.touchUpInsidePublisher
            .sink { [weak self] in self?.updateHierarchyStatus() }
            .store(in: &cancellables)

        return UIKitDemo.makeSection(
            title: "UIApplication · UIWindow",
            content: [hierarchyLabel, refreshButton]
        )
    }

    private func updateHierarchyStatus() {
        let application = UIApplication.shared
        let topName = application.topViewController.map { String(describing: type(of: $0)) } ?? "없음"
        let visibleName = view.window?.visibleViewController.map { String(describing: type(of: $0)) } ?? "없음"
        let rootSearchName = UIWindow.topViewController(view.window?.rootViewController)
            .map { String(describing: type(of: $0)) } ?? "없음"

        hierarchyLabel.text = """
        currentWindow: \(application.currentWindow == nil ? "없음" : "있음")
        bottomSafeArea: \(application.bottomSafeArea)
        topViewController: \(topName)
        visibleViewController: \(visibleName)
        UIWindow.topViewController(root): \(rootSearchName)
        """
    }
}

/// UIKit 입력 확장 데모에서도 모디라 입력란의 캡슐과 포커스 테두리를 사용한다.
private final class DemoUIKitTextField: UITextField {
    override init(frame: CGRect) {
        super.init(frame: frame)

        font = .preferredFont(forTextStyle: .body)
        adjustsFontForContentSizeCategory = true
        backgroundColor = .systemBackground
        leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 1))
        leftViewMode = .always
        clearButtonMode = .whileEditing
        addTarget(self, action: #selector(updateBorder), for: [.editingDidBegin, .editingDidEnd])
        heightAnchor.constraint(greaterThanOrEqualToConstant: DemoMetrics.cornerRadius * 2).isActive = true
    }

    required init?(coder: NSCoder) { super.init(coder: coder) }

    override func layoutSubviews() {
        super.layoutSubviews()

        layer.cornerCurve = .continuous
        layer.cornerRadius = bounds.height / 2
        updateBorder()
    }

    @objc private func updateBorder() {
        let color = isFirstResponder ? UIColor.label : UIColor.secondaryLabel.withAlphaComponent(0.35)
        layer.borderColor = color.resolvedColor(with: traitCollection).cgColor
        layer.borderWidth = isFirstResponder ? 2 : 1
    }
}
