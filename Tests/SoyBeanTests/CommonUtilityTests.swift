import SoyBeanCore
import SoyBeanUI
import SoyBeanUtil
import XCTest

#if os(iOS)
import UIKit
#endif

final class CommonUtilityTests: XCTestCase {
    func testDuplicatesKeepFirstOccurrence() {
        XCTAssertEqual(["B", "A", "B", "C", "A"].removeDuplicates(), ["B", "A", "C"])
    }

    func testKoreanNumberFormats() {
        for (input, expected) in [
            ("02-123-4567", "02-123-4567"),
            ("0212345678", "02-1234-5678"),
            ("01012345678", "010-1234-5678"),
            ("15881234", "1588-1234"),
            ("050512345678", "0505-1234-5678"),
            ("0101", "010-1"),
            ("010123456789", "010123456789"),
            ("010-A", "010-A"),
            ("0311234567", "031-123-4567"),
            ("05051234567", "0505-123-4567"),
            ("010-1234-56789", "010-1234-56789"),
            ("158812345", "158812345"),
            ("---", "---"),
            (" ", " ")
        ] {
            XCTAssertEqual(FormatUtil.formatKoreanNumber(input, as: .phone), expected)
        }

        XCTAssertEqual(FormatUtil.formatKoreanNumber("12345678901", as: .businessRegistration), "12345678901")
        XCTAssertEqual(FormatUtil.formatKoreanNumber("123456", as: .businessRegistration), "123-45-6")
        XCTAssertEqual(FormatUtil.formatKoreanNumber("123-45-67890", as: .businessRegistration), "123-45-67890")
    }

    #if os(iOS)
    @MainActor
    func testScrollDestinationsRespectInsetsAndHierarchy() {
        let scroll = UIScrollView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        scroll.contentInsetAdjustmentBehavior = .never
        scroll.contentSize = CGSize(width: 200, height: 400)
        scroll.contentInset = UIEdgeInsets(top: 10, left: 0, bottom: 20, right: 0)
        scroll.contentOffset.x = 12
        let section = UIView(frame: CGRect(x: 0, y: 60, width: 80, height: 80))
        let field = UITextField(frame: CGRect(x: 0, y: 25, width: 80, height: 40))
        scroll.addSubview(section)
        section.addSubview(field)
        scroll.scroll(to: .view(field), animated: false)
        XCTAssertEqual(scroll.contentOffset, CGPoint(x: 12, y: 75))
        scroll.scroll(to: .view(UIView()), animated: false)
        XCTAssertEqual(scroll.contentOffset.y, 75)
        scroll.scroll(to: .bottom, animated: false)
        XCTAssertEqual(scroll.contentOffset.y, 320)
        scroll.contentSize.height = 20
        scroll.scroll(to: .bottom, animated: false)
        XCTAssertEqual(scroll.contentOffset.y, -10)
    }

    @MainActor
    func testTextPublisherSendsCurrentAndEditedTextUntilCancelled() {
        let field = UITextField()
        field.text = "처음"
        var received: [String?] = []
        let subscription = field.textPublisher.sink { received.append($0) }
        field.text = "변경"
        XCTAssertEqual(received, ["처음"])
        field.sendActions(for: .editingChanged)
        subscription.cancel()
        field.sendActions(for: .editingChanged)
        XCTAssertEqual(received, ["처음", "변경"])
    }

    @MainActor
    func testListHeightReflectsSafeAreaChanges() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let controller = UIViewController()
        window.rootViewController = controller
        window.isHidden = false
        defer { window.isHidden = true }

        let list = CommonContentSizedTableView(frame: controller.view.bounds, style: .plain)
        list.contentInsetAdjustmentBehavior = .always
        controller.view.addSubview(list)
        window.layoutIfNeeded()
        let previousTop = list.adjustedContentInset.top
        controller.additionalSafeAreaInsets.top = 32
        window.layoutIfNeeded()
        XCTAssertGreaterThan(list.adjustedContentInset.top, previousTop)
        let expected = list.contentSize.height + list.adjustedContentInset.top + list.adjustedContentInset.bottom
        XCTAssertEqual(list.intrinsicContentSize.height, expected)
    }

    @MainActor
    func testListsIncludeVerticalInsetsInIntrinsicHeight() {
        let table = CommonContentSizedTableView(frame: .zero, style: .plain)
        let collection = CommonContentSizedCollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        for list: UIScrollView in [table, collection] {
            list.contentSize.height = 50
            list.contentInset = UIEdgeInsets(top: 8, left: 0, bottom: 12, right: 0)
            XCTAssertEqual(list.intrinsicContentSize, CGSize(width: UIView.noIntrinsicMetric, height: 70))
        }
    }
    #endif
}
