#if os(iOS)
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
#endif
