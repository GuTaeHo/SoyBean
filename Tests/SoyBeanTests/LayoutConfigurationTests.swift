import Foundation
import SoyBeanCore
import SoyBeanUI
import XCTest

#if os(iOS)
import UIKit
private typealias TestView = UIView
#elseif os(macOS)
import AppKit
private typealias TestView = NSView
#endif

final class LayoutConfigurationTests: XCTestCase {
    func testThenConfiguresSameObjectAndPropagatesError() {
        let object = NSMutableString(string: "")
        let configured = object.then { $0.append("SoyBean") }
        XCTAssertTrue(configured === object)
        XCTAssertEqual(configured as String, "SoyBean")

        struct ConfigurationError: Error {}
        XCTAssertThrowsError(try object.then { _ in throw ConfigurationError() }) {
            XCTAssertTrue($0 is ConfigurationError)
        }
    }

    func testWithCopiesValuesAndDoPropagatesErrors() {
        let original = CGRect(x: 2, y: 3, width: 4, height: 5)
        let changed = original.with { $0.size.width = 20 }
        XCTAssertEqual(original.width, 4)
        XCTAssertEqual(changed.width, 20)

        let items = [1, 2]
        XCTAssertEqual(items.with { $0.append(3) }, [1, 2, 3])
        var calls = 0
        items.do {
            calls += 1
            XCTAssertEqual($0, items)
        }
        XCTAssertEqual(calls, 1)
        struct Failure: Error {}
        XCTAssertThrowsError(try items.do { _ in throw Failure() })
        XCTAssertThrowsError(try items.with { _ in throw Failure() })
    }

    #if os(iOS) || os(macOS)
    @MainActor
    func testEdgesPinToGuideWithInwardInsets() {
        let parent = TestView()
        let child = TestView()
        parent.addSubview(child)

        let guide = parent.safeAreaLayoutGuide
        let constraints = child.snp.makeConstraints {
            $0.edges.equalTo(guide, inset: 12)
        }

        XCTAssertFalse(child.translatesAutoresizingMaskIntoConstraints)
        XCTAssertEqual(constraints.count, 4)
        for constraint in constraints {
            XCTAssertTrue(constraint.isActive)
            XCTAssertTrue(constraint.firstItem === child)
            XCTAssertTrue(constraint.secondItem === guide)
            XCTAssertEqual(constraint.firstAttribute, constraint.secondAttribute)
        }
        let constants = Dictionary(uniqueKeysWithValues: constraints.map { ($0.firstAttribute, $0.constant) })
        XCTAssertEqual(constants, [.top: 12, .leading: 12, .bottom: -12, .trailing: -12])
    }

    @MainActor
    func testSuperviewSiblingAndFixedDimensionReturnEditableConstraints() throws {
        let parent = TestView()
        let sibling = TestView()
        let child = TestView()
        parent.addSubview(sibling)
        parent.addSubview(child)

        let constraints = child.snp.makeConstraints {
            $0.top.equalTo(sibling.bottomAnchor, offset: 8)
            $0.centerX.equalToSuperview()
            $0.width.equalTo(sibling.widthAnchor)
            $0.height.equalTo(44)
        }
        XCTAssertEqual(constraints.count, 4)
        let top = try XCTUnwrap(constraints.first { $0.firstAttribute == .top })
        XCTAssertTrue(top.secondItem === sibling)
        XCTAssertEqual(top.secondAttribute, .bottom)
        XCTAssertEqual(top.constant, 8)
        let center = try XCTUnwrap(constraints.first { $0.firstAttribute == .centerX })
        XCTAssertTrue(center.secondItem === parent)
        let width = try XCTUnwrap(constraints.first { $0.firstAttribute == .width })
        XCTAssertTrue(width.secondItem === sibling)
        let height = try XCTUnwrap(constraints.first { $0.firstAttribute == .height })
        XCTAssertNil(height.secondItem)
        XCTAssertEqual(height.constant, 44)
        height.constant = 48
        XCTAssertTrue(child.constraints.contains { $0 === height && $0.constant == 48 })
        NSLayoutConstraint.deactivate(constraints)
        XCTAssertTrue(constraints.allSatisfy { !$0.isActive })
    }

    @MainActor
    func testUpdateKeepsIdentityAndRemakePreservesForeignConstraints() throws {
        let parent = TestView()
        let child = TestView()
        parent.addSubview(child)
        let foreign = child.widthAnchor.constraint(lessThanOrEqualToConstant: 300)
        foreign.isActive = true

        let initial = child.snp.updateConstraints {
            $0.width.lessThanOrEqualTo(parent.widthAnchor, multiplier: 0.5, offset: -8).priority(750)
            $0.height.greaterThanOrEqualTo(44)
            $0.top.greaterThanOrEqualToSuperview(offset: 12)
        }
        let width = try XCTUnwrap(initial.first)
        XCTAssertEqual(width.multiplier, 0.5)
        XCTAssertEqual(width.relation, .lessThanOrEqual)
        XCTAssertEqual(width.constant, -8)
        XCTAssertEqual(width.priority.rawValue, 750)
        let updated = child.snp.updateConstraints {
            $0.width.lessThanOrEqualTo(parent.widthAnchor, multiplier: 0.5, offset: -16).priority(750)
        }
        XCTAssertTrue(updated.first === width)
        XCTAssertEqual(width.constant, -16)
        let unmatched = child.snp.updateConstraints {
            $0.width.lessThanOrEqualTo(parent.widthAnchor, multiplier: 0.5, offset: 10).priority(750)
            $0.height.equalTo(10)
        }
        XCTAssertTrue(unmatched.isEmpty)
        XCTAssertEqual(width.constant, -16)
        let replacement = child.snp.remakeConstraints {
            $0.height.equalTo(parent.widthAnchor, multiplier: 0.25)
        }
        XCTAssertTrue(initial.allSatisfy { !$0.isActive })
        XCTAssertTrue(try XCTUnwrap(replacement.first).isActive)
        XCTAssertTrue(foreign.isActive)
        child.snp.removeConstraints()
        XCTAssertTrue(replacement.allSatisfy { !$0.isActive })
        XCTAssertTrue(foreign.isActive)
    }
    #endif
}
