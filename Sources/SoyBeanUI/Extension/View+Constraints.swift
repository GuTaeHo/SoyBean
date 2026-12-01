#if os(iOS)
import UIKit

/// UIKit 제약의 우선순위입니다.
public typealias SoyLayoutPriority = UILayoutPriority
private typealias LayoutView = UIView
private typealias LayoutGuide = UILayoutGuide
#elseif os(macOS)
import AppKit

/// AppKit 제약의 우선순위입니다.
public typealias SoyLayoutPriority = NSLayoutConstraint.Priority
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
    private static var constraintsKey: UInt8 = 0
    fileprivate let view: LayoutView

    // 활성 제약은 뷰 계층이 소유하므로, 해제된 제약과 상대 뷰를 추가로 보관하지 않습니다.
    private var installed: NSHashTable<NSLayoutConstraint> {
        if let table = objc_getAssociatedObject(view, &Self.constraintsKey) as? NSHashTable<NSLayoutConstraint> {
            return table
        }
        let table = NSHashTable<NSLayoutConstraint>.weakObjects()
        objc_setAssociatedObject(view, &Self.constraintsKey, table, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return table
    }

    /// 구성한 제약을 활성화하고 이후 수정하거나 해제할 수 있도록 반환합니다.
    /// - Important: 다른 뷰와 연결할 때는 먼저 두 뷰를 같은 뷰 계층에 추가해야 합니다.
    @discardableResult
    public func makeConstraints(_ configure: (SoyConstraintMaker) -> Void) -> [NSLayoutConstraint] {
        let constraints = prepareConstraints(configure)
        NSLayoutConstraint.activate(constraints)
        let table = installed
        constraints.forEach(table.add)
        return constraints
    }

    /// 제약을 구성하고 비활성 상태로 반환합니다.
    public func prepareConstraints(_ configure: (SoyConstraintMaker) -> Void) -> [NSLayoutConstraint] {
        let maker = SoyConstraintMaker(view: view)
        configure(maker)
        view.translatesAutoresizingMaskIntoConstraints = false
        return maker.constraints
    }

    /// 기존 제약의 상수를 일괄 갱신합니다. 설치한 제약이 없으면 새로 설치합니다.
    /// - Returns: 갱신 또는 설치한 제약입니다. 대응하는 제약이 하나라도 없으면 변경 없이 빈 배열을 반환합니다.
    /// - Note: 두 항목과 속성, 관계, 배율, 우선순위가 같은 제약끼리 매칭합니다.
    @discardableResult
    public func updateConstraints(_ configure: (SoyConstraintMaker) -> Void) -> [NSLayoutConstraint] {
        var remaining = installed.allObjects.filter(\.isActive)
        guard !remaining.isEmpty else { return makeConstraints(configure) }

        let requested = prepareConstraints(configure)
        var matches: [NSLayoutConstraint] = []
        for constraint in requested {
            guard let index = remaining.firstIndex(where: { $0.matchesDefinition(of: constraint) }) else {
                return []
            }
            matches.append(remaining.remove(at: index))
        }
        for (existing, replacement) in zip(matches, requested) {
            existing.constant = replacement.constant
        }
        return matches
    }

    /// 이 뷰의 `snp`가 설치한 제약을 새 구성으로 교체합니다.
    @discardableResult
    public func remakeConstraints(_ configure: (SoyConstraintMaker) -> Void) -> [NSLayoutConstraint] {
        removeConstraints()
        return makeConstraints(configure)
    }

    /// 이 뷰의 `snp`가 설치한 제약을 모두 해제합니다.
    public func removeConstraints() {
        let table = installed
        NSLayoutConstraint.deactivate(table.allObjects)
        table.removeAllObjects()
    }
}

extension NSLayoutConstraint {
    /// 제약의 우선순위를 설정하고 같은 제약을 반환합니다.
    @discardableResult
    public func priority(_ value: Float) -> Self {
        priority = .init(rawValue: value)
        return self
    }

    /// 플랫폼의 우선순위로 설정하고 같은 제약을 반환합니다.
    @discardableResult
    public func priority(_ value: SoyLayoutPriority) -> Self {
        priority = value
        return self
    }

    fileprivate func matchesDefinition(of other: NSLayoutConstraint) -> Bool {
        firstItem === other.firstItem && secondItem === other.secondItem
            && firstAttribute == other.firstAttribute && secondAttribute == other.secondAttribute
            && relation == other.relation && multiplier == other.multiplier && priority == other.priority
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
    /// 물리적 왼쪽 위치입니다.
    public var left: SoyConstraintAnchor<NSLayoutXAxisAnchor> { anchor(\.leftAnchor) }
    /// 물리적 오른쪽 위치입니다.
    public var right: SoyConstraintAnchor<NSLayoutXAxisAnchor> { anchor(\.rightAnchor) }
    /// 첫 텍스트 기준선입니다.
    public var firstBaseline: SoyConstraintAnchor<NSLayoutYAxisAnchor> { anchor(\.firstBaselineAnchor) }
    /// 마지막 텍스트 기준선입니다.
    public var lastBaseline: SoyConstraintAnchor<NSLayoutYAxisAnchor> { anchor(\.lastBaselineAnchor) }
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
    /// 대상 앵커를 기준으로 상한을 지정합니다.
    @discardableResult
    public func lessThanOrEqualTo(_ other: A, offset: CGFloat = 0) -> NSLayoutConstraint {
        maker.add(value.constraint(lessThanOrEqualTo: other, constant: offset))
    }

    /// 상위 뷰의 같은 앵커를 기준으로 상한을 지정합니다.
    @discardableResult
    public func lessThanOrEqualToSuperview(offset: CGFloat = 0) -> NSLayoutConstraint {
        lessThanOrEqualTo(maker.superview[keyPath: keyPath], offset: offset)
    }

    /// 대상 앵커를 기준으로 하한을 지정합니다.
    @discardableResult
    public func greaterThanOrEqualTo(_ other: A, offset: CGFloat = 0) -> NSLayoutConstraint {
        maker.add(value.constraint(greaterThanOrEqualTo: other, constant: offset))
    }

    /// 상위 뷰의 같은 앵커를 기준으로 하한을 지정합니다.
    @discardableResult
    public func greaterThanOrEqualToSuperview(offset: CGFloat = 0) -> NSLayoutConstraint {
        greaterThanOrEqualTo(maker.superview[keyPath: keyPath], offset: offset)
    }
}

extension SoyConstraintAnchor where A == NSLayoutDimension {
    /// 너비 또는 높이를 포인트 단위로 고정합니다.
    @discardableResult
    public func equalTo(_ constant: CGFloat) -> NSLayoutConstraint {
        maker.add(value.constraint(equalToConstant: constant))
    }
    /// 대상 크기에 배율과 간격을 적용해 크기를 지정합니다.
    @discardableResult
    public func equalTo(_ other: NSLayoutDimension, multiplier: CGFloat, offset: CGFloat = 0) -> NSLayoutConstraint {
        maker.add(value.constraint(equalTo: other, multiplier: multiplier, constant: offset))
    }

    /// 최대 크기를 포인트 단위로 지정합니다.
    @discardableResult
    public func lessThanOrEqualTo(_ constant: CGFloat) -> NSLayoutConstraint {
        maker.add(value.constraint(lessThanOrEqualToConstant: constant))
    }

    /// 대상 크기에 배율과 간격을 적용해 최대 크기를 지정합니다.
    @discardableResult
    public func lessThanOrEqualTo(_ other: NSLayoutDimension, multiplier: CGFloat, offset: CGFloat = 0) -> NSLayoutConstraint {
        maker.add(value.constraint(lessThanOrEqualTo: other, multiplier: multiplier, constant: offset))
    }

    /// 최소 크기를 포인트 단위로 지정합니다.
    @discardableResult
    public func greaterThanOrEqualTo(_ constant: CGFloat) -> NSLayoutConstraint {
        maker.add(value.constraint(greaterThanOrEqualToConstant: constant))
    }

    /// 대상 크기에 배율과 간격을 적용해 최소 크기를 지정합니다.
    @discardableResult
    public func greaterThanOrEqualTo(_ other: NSLayoutDimension, multiplier: CGFloat, offset: CGFloat = 0) -> NSLayoutConstraint {
        maker.add(value.constraint(greaterThanOrEqualTo: other, multiplier: multiplier, constant: offset))
    }
}
#endif
