import CoreGraphics
import Foundation
#if os(iOS)
import UIKit.UIGeometry
#endif

/// 클로저를 사용해 인스턴스를 설정하거나 작업을 실행합니다.
public protocol Then {}

extension Then {
    /// 값을 복사한 뒤 클로저에서 수정한 결과를 반환합니다.
    /// - Note: 참조 타입은 같은 인스턴스를 참조합니다.
    public func with(_ configure: (inout Self) throws -> Void) rethrows -> Self {
        var result = self
        try configure(&result)
        return result
    }

    /// 현재 인스턴스를 전달해 클로저를 한 번 실행합니다.
    public func `do`(_ perform: (Self) throws -> Void) rethrows {
        try perform(self)
    }
}

extension Then where Self: AnyObject {
    /// 클로저를 한 번 실행한 뒤 같은 인스턴스를 반환합니다.
    @discardableResult
    public func then(_ configure: (Self) throws -> Void) rethrows -> Self {
        try configure(self)
        return self
    }
}

extension NSObject: Then {}
extension Array: Then {}
extension Dictionary: Then {}
extension Set: Then {}
extension CGPoint: Then {}
extension CGSize: Then {}
extension CGRect: Then {}
extension CGVector: Then {}
extension JSONEncoder: Then {}
extension JSONDecoder: Then {}

#if os(iOS)
extension UIEdgeInsets: Then {}
extension UIOffset: Then {}
extension UIRectEdge: Then {}
#endif
