import Foundation
#if os(iOS) && !targetEnvironment(macCatalyst)
import MarketplaceKit
#endif

public extension Bundle {
    /// 실행 중인 앱의 설치 환경을 나타낸다.
    enum AppInstallEnvironment {
        case direct
        case testFlight
        case appStore
        /// 현재 분류에 포함되지 않는 설치 경로.
        case other
        
        public var name: String {
            switch self {
            case .direct:
                return "직접설치"
            case .testFlight:
                return "테스트플라이트"
            case .appStore:
                return "앱스토어"
            case .other:
                return "기타"
            }
        }
    }
    
    #if os(iOS) && !targetEnvironment(macCatalyst)
    /// 시스템에서 현재 앱의 설치 경로를 비동기로 조회한다.
    /// - Throws: 설치 경로를 확인할 수 없으면 시스템 오류를 전달한다.
    @available(iOS 17.4, *)
    var appInstallEnvironment: AppInstallEnvironment {
        get async throws {
            switch try await AppDistributor.current {
            case .testFlight:
                return .testFlight
            case .appStore:
                return .appStore
            default:
                return .other
            }
        }
    }
    #else
    /// 앱 설치 환경 반환
    /// - Important: `Mac Catalyst` 를 지원하는 앱에서는 동작하지않음
    var appInstallEnvironment: AppInstallEnvironment {
        #if DEBUG
        return .direct
        #else
        if Bundle.main.appStoreReceiptURL?.lastPathComponent == "sandboxReceipt" {
            return .testFlight
        } else {
            return .appStore
        }
        #endif
    }
    #endif
    
    var appBundleID: String { Bundle.main.bundleIdentifier ?? "" }
    
    var appName: String { Bundle.main.infoDictionary?["CFBundleDisplayName"] as? String ?? "" }
    
    var appVersion: String { Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "" }
    
    var appBuildNumber: String { Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "" }
}
