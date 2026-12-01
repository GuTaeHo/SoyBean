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
    #endif
}
