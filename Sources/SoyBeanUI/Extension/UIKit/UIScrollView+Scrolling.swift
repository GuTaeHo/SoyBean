#if os(iOS)
import UIKit

public extension UIScrollView {
    /// 세로 스크롤의 목적지를 지정합니다.
    enum VerticalScrollDestination {
        /// 콘텐츠 상단으로 이동합니다.
        case top
        /// 콘텐츠 하단으로 이동합니다.
        case bottom
        /// 하위 뷰의 상단을 표시 영역 상단에 정렬합니다.
        case view(UIView)
    }

    /// 가로 위치를 유지하며 인셋을 반영한 세로 범위 안에서 이동합니다.
    /// - Note: 대상이 하위 뷰가 아니면 현재 위치를 유지합니다. 하단 위치는 레이아웃 시점의 콘텐츠 높이를 기준으로 계산합니다.
    func scroll(to destination: VerticalScrollDestination, animated: Bool = true) {
        layoutIfNeeded()
        let top = -adjustedContentInset.top
        let bottom = max(top, contentSize.height - bounds.height + adjustedContentInset.bottom)
        let y: CGFloat
        switch destination {
        case .top:
            y = top
        case .bottom:
            y = bottom
        case .view(let view):
            guard view !== self, view.isDescendant(of: self) else { return }

            let viewTop = view.convert(view.bounds, to: self).minY + top
            y = min(max(viewTop, top), bottom)
        }

        setContentOffset(CGPoint(x: contentOffset.x, y: y), animated: animated)
    }
}
#endif
