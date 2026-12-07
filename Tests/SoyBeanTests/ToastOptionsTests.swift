import Foundation
import XCTest
@testable import SoyBeanUI
#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

final class ToastOptionsTests: XCTestCase {
    func testToastDurationResolvesSeconds() {
        XCTAssertEqual(ToastDuration.short.seconds, 3)
        XCTAssertEqual(ToastDuration.long.seconds, 6)
        XCTAssertEqual(ToastDuration.custom(4.5).seconds, 4.5)
        XCTAssertEqual(ToastDuration.custom(0).seconds, 0)
        XCTAssertNil(ToastDuration.infinity.seconds)
    }

    func testInvalidCustomDurationUsesShortDuration() {
        for seconds in [-1, .infinity, -.infinity, .nan] as [TimeInterval] {
            XCTAssertEqual(ToastDuration.custom(seconds).seconds, ToastDuration.short.seconds)
        }
    }

    func testSystemThemeInvertsAppearanceAndExplicitThemesRemainFixed() {
        XCTAssertTrue(ToastTheme.system.usesLightAppearance(systemIsDark: true))
        XCTAssertFalse(ToastTheme.system.usesLightAppearance(systemIsDark: false))
        for systemIsDark in [false, true] {
            XCTAssertTrue(ToastTheme.light.usesLightAppearance(systemIsDark: systemIsDark))
            XCTAssertFalse(ToastTheme.dark.usesLightAppearance(systemIsDark: systemIsDark))
        }
    }

    #if os(iOS) || os(macOS)
    private let feedbackColors: [(ToastType, [Int])] = [
        (.positive, [0x9B, 0xEC, 0xC4]),
        (.negative, [0xFF, 0xBC, 0xC2])
    ]

    private func assertBackground(_ background: CGColor?, equals rgb: [Int]) throws {
        let space = try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB))
        let color = try XCTUnwrap(background?.converted(to: space, intent: .defaultIntent, options: nil))
        let components = try XCTUnwrap(color.components)
        XCTAssertEqual(components.map { Int(($0 * 255).rounded()) }, rgb + [255])
    }
    #endif

    #if os(iOS)
    @MainActor
    func testTwoLineToastCentersCloseButton() throws {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
        let toast = window.sbShowToast(message: "저장할 수 없어요.\n다시 시도해 주세요.", motion: .foldAtCenter, duration: .infinity)
        window.layoutIfNeeded()

        let surface = try XCTUnwrap(toast.subviews.compactMap { $0 as? UIVisualEffectView }.first)
        let button = try XCTUnwrap(surface.contentView.subviews.compactMap { $0 as? UIButton }.first)
        XCTAssertGreaterThan(button.bounds.height, 0)
        XCTAssertEqual(button.convert(button.bounds, to: toast).midY, toast.bounds.midY, accuracy: 0.5)
    }

    @MainActor
    func testNegativeToastShakesAfterEachEntranceMotion() async throws {
        try XCTSkipIf(UIAccessibility.isReduceMotionEnabled)
        let window = ToastTestKeyWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
        window.isHidden = false
        defer { window.isHidden = true }

        for motion in [ToastMotion.dropFromTop, .foldAtCenter] {
            let toast = window.sbShowToast(message: "오류", motion: motion, duration: .infinity, type: .negative)
            defer { toast.removeFromSuperview() }

            let deadline = CACurrentMediaTime() + 2
            while toast.layer.animation(forKey: "shake") == nil && CACurrentMediaTime() < deadline {
                try await Task.sleep(nanoseconds: 10_000_000)
            }

            let shake = toast.layer.animation(forKey: "shake") as? CAKeyframeAnimation
            XCTAssertEqual(shake?.keyPath, "transform.translation.x", "\(motion)")
        }
    }

    @MainActor
    func testWindowToastDefaultsToNormalAndFeedbackColorsOverrideTheme() throws {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
        let normal = window.sbShowToast(message: "일반", motion: .foldAtCenter, theme: .light)
        let surface = try XCTUnwrap(normal.subviews.compactMap { $0 as? UIVisualEffectView }.first)
        XCTAssertNotNil(surface.effect)
        XCTAssertEqual(surface.contentView.subviews.compactMap { $0 as? UILabel }.first?.textColor, .black)

        for (type, rgb) in feedbackColors {
            for theme in [ToastTheme.light, .dark, .system] {
                let toast = window.sbShowToast(
                    message: "피드백", motion: .foldAtCenter, duration: .infinity, type: type, theme: theme
                )
                toast.textColor = .purple
                try assertBackground(toast.backgroundColor?.cgColor, equals: rgb)
                let surface = try XCTUnwrap(toast.subviews.compactMap { $0 as? UIVisualEffectView }.first)
                XCTAssertNil(surface.effect)
                XCTAssertEqual(surface.contentView.subviews.compactMap { $0 as? UILabel }.first?.textColor, .black)
                XCTAssertEqual(surface.contentView.subviews.compactMap { $0 as? UIButton }.first?.tintColor, .black)
                toast.removeFromSuperview()
            }
        }
    }
    #elseif os(macOS)
    @MainActor
    func testMacToastDefaultsToBlurAndFeedbackColorsOverrideTheme() throws {
        let normal = ToastView(message: "일반", theme: .light)
        let surface = try XCTUnwrap(normal.subviews.compactMap { $0 as? NSVisualEffectView }.first)
        XCTAssertFalse(surface.isHidden)
        XCTAssertEqual(surface.subviews.compactMap { $0 as? NSTextField }.first?.textColor, .black)

        for (type, rgb) in feedbackColors {
            for theme in [ToastTheme.light, .dark, .system] {
                let toast = ToastView(message: "피드백", type: type, theme: theme)
                try assertBackground(toast.layer?.backgroundColor, equals: rgb)
                XCTAssertEqual(toast.subviews.compactMap { $0 as? NSTextField }.first?.textColor, .black)
            }
        }
    }
    #endif
}

#if os(iOS)
/// 테스트 호스트의 활성 창을 교체하지 않고 모션 토스트의 키 윈도우 조건을 충족합니다.
private final class ToastTestKeyWindow: UIWindow {
    override var isKeyWindow: Bool { true }
}
#endif
