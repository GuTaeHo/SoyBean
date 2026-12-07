import SwiftUI
import XCTest
@testable import SoyBeanUI

final class ShakeEffectTests: XCTestCase {
    func testBothTransitionsFollowTheSamePath() {
        for amount: CGFloat in [2, 6, 9.5, 20] {
            var forward = ShakeEffect(amount: amount)
            var backward = ShakeEffect(amount: 0)
            let start = backward.animatableData
            let end = forward.animatableData

            for frame in 0...60 {
                let time = Double(frame) / 60
                forward.animatableData = start + (end - start).scaled(by: time)
                backward.animatableData = end + (start - end).scaled(by: time)
                let offset = forward.effectValue(size: .zero).m31
                XCTAssertEqual(offset, backward.effectValue(size: .zero).m31, accuracy: 1e-10)
                if frame == 5 { XCTAssertGreaterThan(offset, 0) }
                if frame == 15 { XCTAssertLessThan(offset, 0) }
                if frame == 0 || frame == 60 { XCTAssertEqual(offset, 0) }
            }
        }
    }
}
