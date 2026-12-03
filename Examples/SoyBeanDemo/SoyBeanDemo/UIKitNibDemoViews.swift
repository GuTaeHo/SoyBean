import UIKit

// nib 등록 API는 클래스 이름과 같은 XIB를 찾으므로 각 타입은 같은 이름의 XIB와 짝을 이룬다.

/// `NibDemoTableCell.xib`에서 생성하는 테이블 셀이다.
final class NibDemoTableCell: UITableViewCell {
    @IBOutlet private weak var titleLabel: UILabel?

    func configure(title: String) {
        titleLabel?.text = title
    }
}

/// `NibDemoTableHeaderView.xib`에서 생성하는 테이블 헤더다.
final class NibDemoTableHeaderView: UITableViewHeaderFooterView {
    @IBOutlet private weak var titleLabel: UILabel?

    func configure(title: String) {
        titleLabel?.text = title
    }
}

/// `NibDemoCollectionCell.xib`에서 생성하는 컬렉션 셀이다.
final class NibDemoCollectionCell: UICollectionViewCell {
    @IBOutlet private weak var numberLabel: UILabel?

    func configure(number: Int) {
        numberLabel?.text = "\(number)"
    }
}

/// `NibDemoCollectionHeaderView.xib`에서 생성하는 컬렉션 헤더다.
final class NibDemoCollectionHeaderView: UICollectionReusableView {
    @IBOutlet private weak var titleLabel: UILabel?

    func configure(title: String) {
        titleLabel?.text = title
    }
}
