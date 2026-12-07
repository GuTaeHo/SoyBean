#if os(iOS)
import UIKit

/// 같은 창과 표시 위치의 무한 토스트를 순환하고 앞 카드 뒤에 최대 두 장의 윤곽을 표시한다.
final class InfiniteToastStack: UIView {
    private final class CardSwipeGestureRecognizer: UISwipeGestureRecognizer {}

    private enum Metrics {
        static let depthInset: CGFloat = 10
        static let depthScale: CGFloat = 0.055
        static let depthShade: CGFloat = 0.08
        static let exitDuration = 0.155
        static let entryDuration = 0.28
        static let dismissDuration = 0.22
    }

    private let atTop: Bool
    private var cards: [ToastView] = []
    private var backingConstraints: [NSLayoutConstraint] = []
    private var isFlipping = false
    private var transitionID = 0
    private let backings = [UIView(), UIView()]

    private init(atTop: Bool) {
        self.atTop = atTop
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        isUserInteractionEnabled = false
        accessibilityElementsHidden = true
        for (index, backing) in backings.enumerated().reversed() {
            let shade = UIView()
            shade.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            shade.backgroundColor = UIColor.black.withAlphaComponent(CGFloat(index + 1) * Metrics.depthShade)
            backing.clipsToBounds = true
            backing.addSubview(shade)
            addSubview(backing)
        }
    }

    required init?(coder: NSCoder) { nil }

    static func attach(_ toast: ToastView, in window: UIWindow, atTop: Bool) {
        let stack = window.subviews.compactMap { $0 as? InfiniteToastStack }.first { $0.atTop == atTop }
            ?? InfiniteToastStack(atTop: atTop)
        stack.cancelFlip()
        stack.cards.insert(toast, at: 0)
        toast.infiniteStack = stack
        for direction: UISwipeGestureRecognizer.Direction in [.up, .down, .left, .right] {
            let swipe = CardSwipeGestureRecognizer(target: stack, action: #selector(swiped(_:)))
            swipe.direction = direction
            toast.addGestureRecognizer(swipe)
        }
        stack.displayFront()
    }

    /// 창에서 직접 제거하거나 닫기 버튼으로 제거한 카드를 목록에서도 정리한다.
    func remove(_ toast: ToastView) {
        let wasFront = cards.first === toast
        if wasFront || cards.count == 2 { cancelFlip() }
        cards.removeAll { $0 === toast }
        toast.infiniteStack = nil
        if cards.isEmpty {
            removeFromSuperview()
        } else {
            displayFront()
        }
    }

    private func displayFront() {
        guard let front = cards.first, let window = front.superview else { return }
        NSLayoutConstraint.deactivate(backingConstraints)
        window.insertSubview(self, belowSubview: front)
        backingConstraints = [
            centerXAnchor.constraint(equalTo: front.centerXAnchor),
            centerYAnchor.constraint(equalTo: front.centerYAnchor),
            widthAnchor.constraint(equalTo: front.widthAnchor),
            heightAnchor.constraint(equalTo: front.heightAnchor)
        ]
        NSLayoutConstraint.activate(backingConstraints)
        for card in cards {
            card.isHidden = card !== front
            // 카드가 한 장일 때만 기존 상단 토스트의 스와이프 닫기를 허용한다.
            card.setSingleToastPanEnabled(cards.count == 1)
            for case let gesture as CardSwipeGestureRecognizer in card.gestureRecognizers ?? [] {
                let isHorizontal = gesture.direction == .left || gesture.direction == .right
                gesture.isEnabled = isHorizontal || cards.count > 1
            }
        }
        setNeedsLayout()
        window.layoutIfNeeded()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard let front = cards.first else { return }
        for (index, backing) in backings.enumerated() {
            let depth = CGFloat(index + 1)
            backing.isHidden = cards.count <= index + 1
            backing.transform = .identity
            backing.frame = bounds.offsetBy(dx: 0, dy: -depth * Metrics.depthInset)
            let scale = 1 - depth * Metrics.depthScale
            backing.transform = CGAffineTransform(scaleX: scale, y: scale)
            backing.layer.cornerRadius = front.layer.cornerRadius
            backing.backgroundColor = front.stackCardColor
        }
    }

    /// 여러 장일 때는 현재 카드만 제거하고 뒤 카드를 앞으로 펼친다.
    func dismissFront(_ toast: ToastView) -> Bool {
        guard cards.count > 1, cards.first === toast else { return false }
        toast.removeFromSuperview()
        isFlipping = true
        animateEntry(direction: -1, reduceMotion: UIAccessibility.isReduceMotionEnabled, id: transitionID)
        return true
    }

    @objc private func swiped(_ gesture: UISwipeGestureRecognizer) {
        guard gesture.view === cards.first else { return }
        if gesture.direction == .left || gesture.direction == .right {
            dismissSideways(toRight: gesture.direction == .right)
        } else {
            flip(up: gesture.direction == .up)
        }
    }

    /// 현재 카드가 밀린 방향으로 빠져나간 뒤 다음 카드를 펼친다.
    @discardableResult
    func dismissSideways(toRight: Bool) -> Bool {
        guard !isFlipping, let front = cards.first, let window = front.window else { return false }
        isFlipping = true
        let reduceMotion = UIAccessibility.isReduceMotionEnabled
        let frame = front.convert(front.bounds, to: window)
        let distance = toRight ? window.bounds.maxX - frame.minX : window.bounds.minX - frame.maxX
        UIView.animate(withDuration: Metrics.dismissDuration, delay: 0, options: [.curveEaseIn, .beginFromCurrentState]) {
            front.alpha = 0
            if !reduceMotion { front.transform = CGAffineTransform(translationX: distance, y: 0) }
        } completion: { [weak self] _ in
            guard let self, front.infiniteStack === self else { return }
            let wasFront = self.cards.first === front
            front.removeFromSuperview()
            if wasFront, !self.cards.isEmpty {
                self.isFlipping = true
                self.animateEntry(direction: -1, reduceMotion: reduceMotion, id: self.transitionID)
            }
        }
        return true
    }

    @discardableResult
    func flip(up: Bool) -> Bool {
        guard cards.count > 1, !isFlipping, let front = cards.first else { return false }
        isFlipping = true
        let id = transitionID
        let direction: CGFloat = up ? -1 : 1
        let reduceMotion = UIAccessibility.isReduceMotionEnabled
        UIView.animate(withDuration: Metrics.exitDuration, delay: 0, options: [.curveEaseIn, .beginFromCurrentState]) {
            front.alpha = 0.1
            if !reduceMotion {
                front.layer.transform = Self.pose(offset: 32 * direction, angle: -70 * direction, scale: 0.94)
            }
        } completion: { [weak self] _ in
            guard let self, self.transitionID == id else { return }
            front.alpha = 1
            front.layer.transform = CATransform3DIdentity
            if up {
                self.cards.append(self.cards.removeFirst())
            } else {
                self.cards.insert(self.cards.removeLast(), at: 0)
            }
            self.displayFront()
            self.animateEntry(direction: direction, reduceMotion: reduceMotion, id: id)
        }
        return true
    }

    private func animateEntry(direction: CGFloat, reduceMotion: Bool, id: Int) {
        guard let front = cards.first else { return }
        front.alpha = 0.7
        if !reduceMotion {
            front.layer.transform = Self.pose(offset: -13 * direction, angle: 12, scale: 0.945)
        }
        UIView.animate(withDuration: Metrics.entryDuration, delay: 0, usingSpringWithDamping: 0.7,
                       initialSpringVelocity: 0, options: [.beginFromCurrentState]) {
            front.alpha = 1
            front.layer.transform = CATransform3DIdentity
        } completion: { [weak self] _ in
            guard let self, self.transitionID == id else { return }
            self.isFlipping = false
            UIAccessibility.post(notification: .layoutChanged, argument: front)
        }
    }

    private func cancelFlip() {
        guard isFlipping else { return }
        transitionID += 1
        isFlipping = false
        cards.first?.layer.removeAllAnimations()
        cards.first?.layer.transform = CATransform3DIdentity
        cards.first?.alpha = 1
    }

    private static func pose(offset: CGFloat, angle: CGFloat, scale: CGFloat) -> CATransform3D {
        var pose = CATransform3DIdentity
        pose.m34 = -1 / 450
        pose = CATransform3DTranslate(pose, 0, offset, 0)
        pose = CATransform3DRotate(pose, angle * .pi / 180, 1, 0, 0)
        return CATransform3DScale(pose, scale, scale, 1)
    }
}
#endif
