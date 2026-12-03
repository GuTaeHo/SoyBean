import Combine

public protocol CancellableBag: AnyObject {
    var cancellables: Set<AnyCancellable> { get set }
}
