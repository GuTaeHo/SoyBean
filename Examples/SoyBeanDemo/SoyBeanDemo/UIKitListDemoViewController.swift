import Combine
import SoyBean
import UIKit

/// 콘텐츠 크기 목록, 셀 등록·꺼내기, 컬렉션 스크롤, 자식 뷰 컨트롤러 추가를 조작한다.
final class UIKitListDemoViewController: UIKitDemoScrollViewController {
    /// 셀과 보충 뷰를 등록하는 방식이다.
    private enum RegistrationSource {
        case code
        case nib
    }

    private enum Metrics {
        static let gridItemSize = CGSize(width: 56, height: 56)
        static let carouselItemSize = CGSize(width: 96, height: 64)
        static let carouselHeight: CGFloat = 96
        static let headerHeight: CGFloat = 32
        static let childContainerHeight: CGFloat = 96
        static let initialRowCount: Double = 3
        static let initialItemCount: Double = 6
        static let carouselItemCount = 20
    }

    private var rowCount = Int(Metrics.initialRowCount)
    private var itemCount = Int(Metrics.initialItemCount)
    private var childCount = 0
    private var tableSource = RegistrationSource.code
    private var gridSource = RegistrationSource.code

    private let tableView = CommonContentSizedTableView(frame: .zero, style: .insetGrouped).then {
        $0.isScrollEnabled = false
    }
    private let tableRegistrationLabel = UIKitDemo.makeCaption("")
    private let gridRegistrationLabel = UIKitDemo.makeCaption("")
    private let gridView = CommonContentSizedCollectionView(
        frame: .zero,
        collectionViewLayout: UICollectionViewFlowLayout().then {
            $0.itemSize = Metrics.gridItemSize
            $0.minimumInteritemSpacing = UIKitDemo.itemSpacing
            $0.minimumLineSpacing = UIKitDemo.itemSpacing
            $0.headerReferenceSize = CGSize(width: 0, height: Metrics.headerHeight)
        }
    ).then {
        $0.isScrollEnabled = false
        $0.backgroundColor = .clear
    }
    private let carouselView = UICollectionView(
        frame: .zero,
        collectionViewLayout: UICollectionViewFlowLayout().then {
            $0.scrollDirection = .horizontal
            $0.itemSize = Metrics.carouselItemSize
            $0.minimumLineSpacing = UIKitDemo.itemSpacing
        }
    ).then {
        $0.backgroundColor = .secondarySystemBackground
        $0.contentInset = UIEdgeInsets(top: 0, left: UIKitDemo.screenInset, bottom: 0, right: UIKitDemo.screenInset)
        $0.registerCell(GridCell.self)
    }
    private let carouselIndexLabel = UIKitDemo.makeCaption("")
    private let childContainer = UIView().then {
        $0.backgroundColor = .secondarySystemBackground
        $0.cornerRadius = UIKitDemo.cornerRadius
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.dataSource = self
        tableView.delegate = self
        gridView.dataSource = self
        carouselView.dataSource = self
        contentStack.addArrangedSubviews(
            makeTableSection(),
            makeGridSection(),
            makeCarouselSection(),
            makeChildSection(),
            UIKitDemo.makeCodeSection(#"""
                tableView.registerCell(fromClass: UITableViewCell.self)
                tableView.registerCell(fromNib: NibDemoTableCell.self)
                """#)
        )
    }

    // MARK: - 테이블

    private func makeTableSection() -> UIView {
        let stepper = UIStepper().then {
            $0.maximumValue = 12
            $0.value = Metrics.initialRowCount
        }
        let sourceControl = UIKitDemo.makeSegmentedControl(["클래스", "nib"])

        Publishers.ControlProperty(control: stepper, event: .valueChanged, keyPath: \.value)
            .dropFirst()
            .sink { [weak self] in
                self?.rowCount = Int($0)
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
        Publishers.ControlProperty(control: sourceControl, event: .valueChanged, keyPath: \.selectedSegmentIndex)
            .sink { [weak self] in self?.registerTableViews(from: $0 == 0 ? .code : .nib) }
            .store(in: &cancellables)

        return UIKitDemo.makeSection(
            title: "CommonContentSizedTableView",
            footer: """
            행 수에 맞춰 고유 높이가 변경되어 스택 안에서 스크롤 없이 모두 표시된다. \
            등록 방식을 바꾸면 해당 API로 다시 등록하고 같은 타입으로 dequeueCell·dequeueHeaderFooterView를 호출한다. \
            nib 셀은 보라색 글자로 표시된다.
            """,
            content: [
                UIKitDemo.makeLabeledRow("행 수", control: stepper),
                UIKitDemo.makeLabeledRow("등록 방식", control: sourceControl),
                tableRegistrationLabel,
                tableView,
            ]
        )
    }

    private func registerTableViews(from source: RegistrationSource) {
        switch source {
        case .code:
            tableView.registerCell(fromClass: UITableViewCell.self)
            tableView.registerHeaderFooterView(fromClass: UITableViewHeaderFooterView.self)
            tableRegistrationLabel.text = "registerCell(fromClass:)\nregisterHeaderFooterView(fromClass:)"
        case .nib:
            tableView.registerCell(fromNib: NibDemoTableCell.self)
            tableView.registerHeaderFooterNib(fromNib: NibDemoTableHeaderView.self)
            tableRegistrationLabel.text = "registerCell(fromNib:)\nregisterHeaderFooterNib(fromNib:)"
        }
        tableSource = source
        tableView.reloadData()
    }

    // MARK: - 그리드

    private func makeGridSection() -> UIView {
        let stepper = UIStepper().then {
            $0.maximumValue = 30
            $0.value = Metrics.initialItemCount
        }
        let sourceControl = UIKitDemo.makeSegmentedControl(["클래스", "nib"])

        Publishers.ControlProperty(control: stepper, event: .valueChanged, keyPath: \.value)
            .dropFirst()
            .sink { [weak self] in
                self?.itemCount = Int($0)
                self?.gridView.reloadData()
            }
            .store(in: &cancellables)
        Publishers.ControlProperty(control: sourceControl, event: .valueChanged, keyPath: \.selectedSegmentIndex)
            .sink { [weak self] in self?.registerGridViews(from: $0 == 0 ? .code : .nib) }
            .store(in: &cancellables)

        return UIKitDemo.makeSection(
            title: "CommonContentSizedCollectionView",
            footer: "등록 방식에 맞는 타입으로 dequeueCell·dequeueSupplementaryView를 호출한다. nib 셀은 보라색으로 표시된다.",
            content: [
                UIKitDemo.makeLabeledRow("아이템 수", control: stepper),
                UIKitDemo.makeLabeledRow("등록 방식", control: sourceControl),
                gridRegistrationLabel,
                gridView,
            ]
        )
    }

    private func registerGridViews(from source: RegistrationSource) {
        let headerKind = UICollectionView.elementKindSectionHeader

        switch source {
        case .code:
            gridView.registerCell(GridCell.self)
            gridView.registerSupplementaryView(GridHeaderView.self, ofKind: headerKind)
            gridRegistrationLabel.text = "registerCell(_:)\nregisterSupplementaryView(_:ofKind:)"
        case .nib:
            gridView.registerCellFromNib(NibDemoCollectionCell.self)
            gridView.registerSupplementaryViewFromNib(NibDemoCollectionHeaderView.self, ofKind: headerKind)
            gridRegistrationLabel.text = "registerCellFromNib(_:)\nregisterSupplementaryViewFromNib(_:ofKind:)"
        }
        gridSource = source
        gridView.reloadData()
    }

    // MARK: - 가로 스크롤

    private func makeCarouselSection() -> UIView {
        carouselView.snp.makeConstraints {
            $0.height.equalTo(Metrics.carouselHeight)
        }
        let indexStepper = UIStepper().then {
            $0.maximumValue = Double(Metrics.carouselItemCount - 1)
        }
        let alignmentControl = UIKitDemo.makeSegmentedControl(["left", "center", "right"], selectedIndex: 1)
        let scrollButton = UIKitDemo.makeButton("scroll(to:)")
        let topButton = UIKitDemo.makeButton("인셋 포함 처음으로")
        let alignments: [UICollectionView.ScrollPosition] = [.left, .centeredHorizontally, .right]

        Publishers.ControlProperty(control: indexStepper, event: .valueChanged, keyPath: \.value)
            .sink { [weak self] in self?.carouselIndexLabel.text = "대상 인덱스 \(Int($0))" }
            .store(in: &cancellables)
        scrollButton.touchUpInsidePublisher
            .sink { [weak self] in
                let indexPath = IndexPath(item: Int(indexStepper.value), section: 0)
                let alignment = alignments[safe: alignmentControl.selectedSegmentIndex] ?? .centeredHorizontally
                self?.carouselView.scroll(to: indexPath, alignment: alignment)
            }
            .store(in: &cancellables)
        topButton.touchUpInsidePublisher
            .sink { [weak self] in self?.carouselView.scrollToTopWithContentInsets() }
            .store(in: &cancellables)

        return UIKitDemo.makeSection(
            title: "UICollectionView 스크롤",
            footer: "scrollToTopWithContentInsets는 세로·가로 인셋을 모두 반영해 원점으로 이동한다.",
            content: [
                carouselView,
                UIKitDemo.makeLabeledRow("인덱스", control: indexStepper),
                carouselIndexLabel,
                UIKitDemo.makeLabeledRow("정렬", control: alignmentControl),
                UIKitDemo.makeButtonRow([scrollButton, topButton]),
            ]
        )
    }

    // MARK: - 자식 뷰 컨트롤러

    private func makeChildSection() -> UIView {
        childContainer.snp.makeConstraints {
            $0.height.equalTo(Metrics.childContainerHeight)
        }
        let addButton = UIKitDemo.makeButton("addChilds")
        let removeButton = UIKitDemo.makeButton("removeChilds")

        addButton.touchUpInsidePublisher
            .sink { [weak self] in self?.addChildScreen() }
            .store(in: &cancellables)
        removeButton.touchUpInsidePublisher
            .sink { [weak self] in self?.removeChildScreen() }
            .store(in: &cancellables)

        return UIKitDemo.makeSection(
            title: "addChilds · removeChilds",
            footer: "자식 화면은 컨테이너 가장자리에 맞춰 배치되며, 나중에 추가한 화면이 위에 표시된다.",
            content: [childContainer, UIKitDemo.makeButtonRow([addButton, removeButton])]
        )
    }

    private func addChildScreen() {
        childCount += 1
        let child = ChildDemoViewController(number: childCount)

        addChilds(child, to: childContainer)
    }

    private func removeChildScreen() {
        guard let child = children.last else { return }

        removeChilds(child)
    }
}

// MARK: - UITableViewDataSource·Delegate

extension UIKitListDemoViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        rowCount
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let title = "행 \(indexPath.row + 1)"

        switch tableSource {
        case .code:
            let cell = tableView.dequeueCell(UITableViewCell.self, for: indexPath)
            var content = cell.defaultContentConfiguration()
            content.text = title
            cell.contentConfiguration = content
            return cell
        case .nib:
            let cell = tableView.dequeueCell(NibDemoTableCell.self, for: indexPath)
            cell.configure(title: "\(title) · nib")
            return cell
        }
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        switch tableSource {
        case .code:
            let header = tableView.dequeueHeaderFooterView(from: UITableViewHeaderFooterView.self)
            var content = header.defaultContentConfiguration()
            content.text = "클래스 헤더"
            header.contentConfiguration = content
            return header
        case .nib:
            let header = tableView.dequeueHeaderFooterView(from: NibDemoTableHeaderView.self)
            header.configure(title: "nib 헤더")
            return header
        }
    }
}

// MARK: - UICollectionViewDataSource

extension UIKitListDemoViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        collectionView === carouselView ? Metrics.carouselItemCount : itemCount
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard collectionView === gridView, gridSource == .nib else {
            let cell = collectionView.dequeueCell(GridCell.self, for: indexPath)
            cell.configure(number: indexPath.item)
            return cell
        }

        let cell = collectionView.dequeueCell(NibDemoCollectionCell.self, for: indexPath)
        cell.configure(number: indexPath.item)
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        let title = "아이템 \(itemCount)개"

        switch gridSource {
        case .code:
            let header = collectionView.dequeueSupplementaryView(GridHeaderView.self, ofKind: kind, for: indexPath)
            header.titleLabel.text = title
            return header
        case .nib:
            let header = collectionView.dequeueSupplementaryView(
                NibDemoCollectionHeaderView.self,
                ofKind: kind,
                for: indexPath
            )
            header.configure(title: "\(title) · nib")
            return header
        }
    }
}

// MARK: - 셀·보충 뷰

/// 번호와 색상을 표시하는 컬렉션 셀이다.
private final class GridCell: UICollectionViewCell {
    private static let palette = ["#FF5733", "#2E86DE", "#10AC84", "#F368E0"]

    private let numberLabel = UILabel().then {
        $0.textAlignment = .center
        $0.textColor = .white
        $0.font = .preferredFont(forTextStyle: .headline)
    }

    override init(frame: CGRect) {
        super.init(frame: frame)

        contentView.cornerRadius = 8
        contentView.addSubview(numberLabel)
        numberLabel.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { return nil }

    func configure(number: Int) {
        numberLabel.text = "\(number)"
        contentView.backgroundColor = UIColor(hex: Self.palette[number % Self.palette.count])
    }
}

/// 섹션 제목을 표시하는 컬렉션 헤더다.
private final class GridHeaderView: UICollectionReusableView {
    let titleLabel = UILabel().then {
        $0.font = .preferredFont(forTextStyle: .subheadline)
        $0.textColor = .secondaryLabel
    }

    override init(frame: CGRect) {
        super.init(frame: frame)

        addSubview(titleLabel)
        titleLabel.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { return nil }
}

/// `addChilds`로 추가하는 자식 화면이다.
private final class ChildDemoViewController: UIViewController {
    private let number: Int

    init(number: Int) {
        self.number = number
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { return nil }

    override func viewDidLoad() {
        super.viewDidLoad()

        let hue = CGFloat(number % 6) / 6
        view.backgroundColor = UIColor(hue: hue, saturation: 0.4, brightness: 0.95, alpha: 1)
        let label = UILabel().then {
            $0.text = "자식 화면 \(number)"
            $0.font = .preferredFont(forTextStyle: .title3)
        }
        view.addSubview(label)
        label.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.centerY.equalToSuperview()
        }
    }
}
