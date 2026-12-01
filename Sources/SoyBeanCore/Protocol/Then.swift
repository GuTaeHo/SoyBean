import Foundation

/// 클로저에서 참조 타입의 인스턴스를 설정할 수 있게 합니다.
public protocol Then: AnyObject {}

extension NSObject: Then {}

extension Then {
    /// 클로저를 한 번 실행한 뒤 같은 인스턴스를 반환합니다.
    @discardableResult
    public func then(_ configure: (Self) throws -> Void) rethrows -> Self {
        try configure(self)
        return self
    }
}
