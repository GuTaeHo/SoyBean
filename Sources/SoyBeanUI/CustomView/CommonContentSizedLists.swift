#if os(iOS)
#if DEBUG
import SwiftUI
#endif
import UIKit

fileprivate extension UIScrollView {
    var intrinsicListSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: contentSize.height + adjustedContentInset.top + adjustedContentInset.bottom)
    }
}

/// 콘텐츠와 상하 인셋의 합을 고유 높이로 사용하는 테이블 뷰입니다.
public final class CommonContentSizedTableView: UITableView {
    public override var intrinsicContentSize: CGSize { intrinsicListSize }

    public override var contentSize: CGSize {
        didSet {
            if contentSize.height != oldValue.height { invalidateIntrinsicContentSize() }
        }
    }

    public override func adjustedContentInsetDidChange() {
        super.adjustedContentInsetDidChange()

        invalidateIntrinsicContentSize()
    }
}

/// 콘텐츠와 상하 인셋의 합을 고유 높이로 사용하는 컬렉션 뷰입니다.
public final class CommonContentSizedCollectionView: UICollectionView {
    public override var intrinsicContentSize: CGSize { intrinsicListSize }

    public override var contentSize: CGSize {
        didSet {
            if contentSize.height != oldValue.height { invalidateIntrinsicContentSize() }
        }
    }

    public override func adjustedContentInsetDidChange() {
        super.adjustedContentInsetDidChange()

        invalidateIntrinsicContentSize()
    }
}

#if DEBUG
private final class ContentSizedListsPreviewController: UIViewController, UITableViewDataSource, UICollectionViewDataSource {
    private let items = ["첫 번째", "두 번째", "세 번째"]

    override func viewDidLoad() {
        super.viewDidLoad()

        let table = CommonContentSizedTableView(frame: .zero, style: .plain)
        table.register(UITableViewCell.self, forCellReuseIdentifier: "row")
        table.isScrollEnabled = false
        table.dataSource = self

        let grid = CommonContentSizedCollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        grid.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "tile")
        grid.isScrollEnabled = false
        grid.dataSource = self

        let stack = UIStackView(arrangedSubviews: [table, grid])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            stack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
        ])
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { items.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "row", for: indexPath)
        var content = cell.defaultContentConfiguration()
        content.text = items[indexPath.row]
        cell.contentConfiguration = content
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { items.count }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "tile", for: indexPath)
        cell.backgroundColor = SoyBeanColor.selectedControlPastel.uiColor
        return cell
    }
}

@available(iOS 17, *)
#Preview("콘텐츠 높이에 맞춘 테이블과 컬렉션") {
    ContentSizedListsPreviewController()
}
#endif
#endif
