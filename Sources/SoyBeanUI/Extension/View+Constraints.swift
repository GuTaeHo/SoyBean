#if os(iOS)
import UIKit
private typealias LayoutView = UIView
private typealias LayoutGuide = UILayoutGuide
#elseif os(macOS)
import AppKit
private typealias LayoutView = NSView
private typealias LayoutGuide = NSLayoutGuide
#endif

#if os(iOS) || os(macOS)
extension LayoutView {
    /// Auto Layout 제약을 구성합니다.
    public var snp: SoyLayout {
        SoyLayout(view: self)
    }
}

/// 뷰에 제약을 일괄 적용하는 진입점입니다.
@MainActor
public struct SoyLayout {
    fileprivate let view: LayoutView

    /// 구성한 제약을 활성화하고 이후 수정하거나 해제할 수 있도록 반환합니다.
    /// - Important: 다른 뷰와 연결할 때는 먼저 두 뷰를 같은 뷰 계층에 추가해야 합니다.
    @discardableResult
    public func makeConstraints(_ configure: (SoyConstraintMaker) -> Void) -> [NSLayoutConstraint] {
        let maker = SoyConstraintMaker(view: view)
        configure(maker)
        view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate(maker.constraints)
        return maker.constraints
    }
}

/// 뷰 또는 레이아웃 가이드의 가장자리 앵커를 제공합니다.
@MainActor
public protocol SoyLayoutEdges: AnyObject {
    /// 위쪽 앵커입니다.
    var topAnchor: NSLayoutYAxisAnchor { get }
    /// 아래쪽 앵커입니다.
    var bottomAnchor: NSLayoutYAxisAnchor { get }
    /// 읽기 방향의 시작 앵커입니다.
    var leadingAnchor: NSLayoutXAxisAnchor { get }
    /// 읽기 방향의 끝 앵커입니다.
    var trailingAnchor: NSLayoutXAxisAnchor { get }
}

extension LayoutView: SoyLayoutEdges {}
extension LayoutGuide: SoyLayoutEdges {}

/// `makeConstraints` 클로저에서 뷰의 위치와 크기 제약을 구성합니다.
@MainActor
public final class SoyConstraintMaker {
    fileprivate let view: LayoutView
    fileprivate var constraints: [NSLayoutConstraint] = []

    fileprivate init(view: LayoutView) {
        self.view = view
    }

    /// 위쪽 위치입니다.
    public var top: SoyConstraintAnchor<NSLayoutYAxisAnchor> { anchor(\.topAnchor) }
    /// 아래쪽 위치입니다.
    public var bottom: SoyConstraintAnchor<NSLayoutYAxisAnchor> { anchor(\.bottomAnchor) }
    /// 읽기 방향의 시작 위치입니다.
    public var leading: SoyConstraintAnchor<NSLayoutXAxisAnchor> { anchor(\.leadingAnchor) }
    /// 읽기 방향의 끝 위치입니다.
    public var trailing: SoyConstraintAnchor<NSLayoutXAxisAnchor> { anchor(\.trailingAnchor) }
    /// 수평 중심입니다.
    public var centerX: SoyConstraintAnchor<NSLayoutXAxisAnchor> { anchor(\.centerXAnchor) }
    /// 수직 중심입니다.
    public var centerY: SoyConstraintAnchor<NSLayoutYAxisAnchor> { anchor(\.centerYAnchor) }
    /// 너비입니다.
    public var width: SoyConstraintAnchor<NSLayoutDimension> { anchor(\.widthAnchor) }
    /// 높이입니다.
    public var height: SoyConstraintAnchor<NSLayoutDimension> { anchor(\.heightAnchor) }

    /// 네 가장자리를 함께 구성합니다.
    public var edges: SoyEdgeConstraints { SoyEdgeConstraints(maker: self) }

    fileprivate var superview: LayoutView {
        guard let superview = view.superview else {
            preconditionFailure("equalToSuperview를 호출하기 전에 뷰를 상위 뷰에 추가해야 합니다.")
        }
        return superview
    }

    private func anchor<A>(_ keyPath: KeyPath<LayoutView, A>) -> SoyConstraintAnchor<A> {
        SoyConstraintAnchor(keyPath: keyPath, maker: self)
    }

    fileprivate func add(_ constraint: NSLayoutConstraint) -> NSLayoutConstraint {
        constraints.append(constraint)
        return constraint
    }
}

/// 뷰의 네 가장자리에 동일한 여백을 적용합니다.
@MainActor
public struct SoyEdgeConstraints {
    fileprivate let maker: SoyConstraintMaker

    /// 상위 뷰의 가장자리에서 안쪽으로 여백을 적용합니다.
    /// - Important: 먼저 뷰를 상위 뷰에 추가해야 합니다.
    public func equalToSuperview(inset: CGFloat = 0) {
        equalTo(maker.superview, inset: inset)
    }

    /// 네 가장자리를 대상의 안쪽으로 지정한 거리만큼 배치합니다.
    public func equalTo(_ target: any SoyLayoutEdges, inset: CGFloat = 0) {
        maker.top.equalTo(target.topAnchor, offset: inset)
        maker.leading.equalTo(target.leadingAnchor, offset: inset)
        maker.bottom.equalTo(target.bottomAnchor, offset: -inset)
        maker.trailing.equalTo(target.trailingAnchor, offset: -inset)
    }
}

/// 같은 축의 앵커끼리 연결하거나 크기를 고정합니다.
@MainActor
public struct SoyConstraintAnchor<A: NSLayoutAnchor<A>> {
    fileprivate let keyPath: KeyPath<LayoutView, A>
    fileprivate let maker: SoyConstraintMaker

    fileprivate var value: A { maker.view[keyPath: keyPath] }

    /// 상위 뷰의 같은 앵커를 기준으로 간격을 지정합니다.
    /// - Important: 먼저 뷰를 상위 뷰에 추가해야 합니다.
    @discardableResult
    public func equalToSuperview(offset: CGFloat = 0) -> NSLayoutConstraint {
        equalTo(maker.superview[keyPath: keyPath], offset: offset)
    }

    /// 같은 축의 대상 앵커를 기준으로 간격을 지정합니다.
    @discardableResult
    public func equalTo(_ other: A, offset: CGFloat = 0) -> NSLayoutConstraint {
        maker.add(value.constraint(equalTo: other, constant: offset))
    }
}

extension SoyConstraintAnchor where A == NSLayoutDimension {
    /// 너비 또는 높이를 포인트 단위로 고정합니다.
    @discardableResult
    public func equalTo(_ constant: CGFloat) -> NSLayoutConstraint {
        maker.add(value.constraint(equalToConstant: constant))
    }
}
#endif
