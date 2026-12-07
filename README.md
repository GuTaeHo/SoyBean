# SoyBean

SoyBean은 Apple 플랫폼 앱에서 반복적으로 사용하는 확장, 로깅, 포맷 변환, 유효성 검사, 보안 저장소 및 UI 컴포넌트를 모아 둔 Swift Package입니다. 외부 패키지 의존성 없이 필요한 모듈만 선택해서 사용할 수 있습니다.

## 요구 사항

| 항목 | 최소 사양 |
| --- | --- |
| Swift tools | 5.10 |
| iOS | 15 이상 |
| macOS | 12 이상 |
| watchOS | 8 이상 |

플랫폼은 위와 같이 선언되어 있지만 모든 API가 세 플랫폼에서 동일하게 제공되는 것은 아닙니다. UIKit API와 햅틱, 키보드 Publisher는 iOS 전용이며 AppKit API는 macOS 전용입니다. 자세한 내용은 [플랫폼 지원](Documentation/PlatformSupport.md)을 참고하세요.

## 설치

### Xcode에서 추가

1. `File > Add Package Dependencies`를 선택합니다.
2. 다음 저장소 주소를 입력합니다.

   ```text
   https://github.com/GuTaeHo/SoyBean.git
   ```

3. 사용할 제품과 적용할 타깃을 선택한 뒤 `Add Package`를 누릅니다.

![Xcode 패키지 추가 화면](./Images/img_demo_installation1.png)

### Package.swift에서 추가

```swift
dependencies: [
    .package(url: "https://github.com/GuTaeHo/SoyBean.git", from: "2.2.0")
],
targets: [
    .target(
        name: "MyApp",
        dependencies: [
            .product(name: "SoyBean", package: "SoyBean")
        ]
    )
]
```

예시는 현재 저장소의 최신 태그인 `2.2.0`를 기준으로 합니다.

## 제공 제품

| 제품 | 역할 | 상세 문서 |
| --- | --- | --- |
| `SoyBean` | 아래 세 모듈을 다시 내보내는 통합 모듈 | 이 README |
| `SoyBeanCore` | 오류, 로깅, Foundation·Swift·Combine 확장, 동시성 보조 기능 | [SoyBeanCore](Documentation/SoyBeanCore.md) |
| `SoyBeanUI` | SwiftUI 컴포넌트, 폰트, UIKit·AppKit 보조 기능 | [SoyBeanUI](Documentation/SoyBeanUI.md) |
| `SoyBeanUtil` | 포맷, 검증, 디코딩, Keychain 및 앱 유틸리티 | [SoyBeanUtil](Documentation/SoyBeanUtil.md) |

전체 기능이 필요하면 통합 제품을 사용합니다.

```swift
import SoyBean
```

필요한 기능만 사용하려면 개별 제품을 의존성에 추가한 뒤 직접 import합니다.

```swift
import SoyBeanCore
import SoyBeanUI
import SoyBeanUtil
```

## iOS 데모 실행

컴포넌트 하나만 미리 보려면 데모 프로젝트의 **Package Dependencies → SoyBean → SoyBeanUI**에서 소스 파일을 열고 Xcode의 **Editor → Canvas**를 켭니다. 예를 들어 `CommonGlassButton.swift`에서는 기본·로딩·비활성 버튼을 비교하고, `NumberAnimationTextView.swift`에서는 Live 모드로 숫자를 바꿔 볼 수 있습니다.

[SoyBeanDemo 프로젝트](Examples/SoyBeanDemo/SoyBeanDemo.xcodeproj)를 Xcode로 열고 `SoyBeanDemo` 스킴과 iPhone 또는 iPad 시뮬레이터를 선택한 뒤 ⌘R을 누릅니다. 데모는 저장소의 로컬 패키지를 참조합니다.

목록과 상세 카드는 입력란과 같은 모서리 곡률을 사용하며, 목록 항목 사이에는 좌우 여백이 있는 옅은 구분선을 표시합니다. 라이트·다크 모드에 맞춰 흑백 테마를 적용합니다. 실행 동작이 하나인 섹션은 제목 오른쪽에 재생 아이콘을 표시합니다. 여러 실행 버튼은 오른쪽에 작은 캡슐로 모으고 iOS 26 이상에서는 리퀴드 글라스로 표시합니다. SwiftUI와 UIKit의 한 줄 입력란은 모디라와 같은 48pt 높이이며, 지우기 버튼은 0.2초 동안 확대·페이드로 나타납니다. 여러 줄 입력란의 지우기 버튼도 오른쪽 위에서 같은 효과로 나타나고 사라집니다. 비밀번호는 표시·숨기기를 전환할 수 있습니다.

- **화면 구성과 피드백**에서 SwiftUI와 UIKit의 색상·폰트, 입력, 레이아웃, 햅틱, 공유와 캘린더를 확인합니다. **사이드바**에서는 가장자리와 스와이프 여부를 고른 뒤 전체 화면에서 사이드바를 열고, 가로 스크롤 영역의 스와이프 제외를 확인합니다. 토스트는 **예문** 메뉴에서 문구를 고르고 화면 오른쪽 상단의 사이드바 아이콘에서 위치·시간·스타일을 조정한 뒤 **메시지** 오른쪽의 재생 버튼으로 실행합니다. 기본 모션은 상단 낙하입니다. iPhone과 iPad 모두 오른쪽 사이드바에서 옵션을 변경하며, 오른쪽 가장자리에서 왼쪽으로 스와이프해도 열립니다. **완료**를 누르거나, 왼쪽에 남은 본문을 누르거나, 오른쪽으로 스와이프하면 닫힙니다. 색상 견본을 길게 누르면 HEX 값을 복사할 수 있습니다.
- **입력 변환과 검증**에서 문자열, 숫자, 날짜, 버전, JSON, JWT, Multipart 예문을 바꿔 실행합니다. 입력 아래에서 현재 값에 맞춘 Swift 예시 코드를 확인할 수 있습니다. 실행 결과는 `항목: 값`으로 표시하며, 한 줄에 들어가지 않는 값은 항목 아래에 배치합니다. 키보드 위에는 **닫기**가 표시됩니다. 폼 검증은 **입력** 제목 오른쪽의 재생 버튼으로 제출합니다. 화면 오른쪽 상단의 사이드바 아이콘을 누르면 레이아웃·키보드 옵션을 변경할 수 있습니다. 입력 섹션 오른쪽 위의 새로고침 버튼으로 예문을 복원할 수 있습니다. 복원 버튼 바로 오른쪽의 재생 버튼을 누르면 결과로 이동하고, 결과 카드를 길게 누르면 전체 값을 복사할 수 있습니다.
- **이벤트와 로그**에서 연속 탭으로 throttle과 debounce를 비교하고, Combine에서는 **구독 시작** 후 메시지를 발행하고, 구독 관리 메뉴에서 완료·취소를 확인합니다. 로그 출력은 Debug 빌드의 Xcode 콘솔에서 확인합니다.
- **저장소와 시스템 연동**에서 데모 키를 저장·조회하고, 더보기 메뉴에서 삭제·이전 등 저장소별 작업을 실행합니다. 클립보드, 앱 열기, 알림 이미지 다운로드도 확인할 수 있습니다.

루트의 `Package.swift`를 별도 Xcode 창에 열어 둔 상태에서 `Missing package product 'SoyBean'`이 발생하면 패키지 창을 닫고 데모 프로젝트를 다시 엽니다. 패키지 소스도 데모 창의 Package Dependencies에서 열어 수정할 수 있습니다.

## 빠른 사용법

### 공용 색상표

주요 버튼과 선택 상태에는 무채색을 사용합니다. `SoyBeanColor`에서 주요 버튼(`primaryAction`), 선택 상태(`selectedControl`), 링크(`link`), 완료·오류 강조(`positiveAccent`·`negativeAccent`), 토스트 배경(`positiveBackground`·`negativeBackground`), 본문(`primaryText`) 등 역할에 맞는 색을 선택합니다. SwiftUI에서는 `SoyBeanColor.link.color(for: colorScheme)`, UIKit에서는 `SoyBeanColor.link.uiColor`, AppKit에서는 `SoyBeanColor.link.nsColor`로 사용합니다.

주요 버튼·선택·링크·혜택·구독·주의에는 대응하는 파스텔 배경색이 있습니다. 예를 들어 선택 표시선에는 `selectedControl`, 선택된 칩 배경에는 `selectedControlPastel`을 사용합니다.

데모 앱의 **화면 구성과 피드백 → 공용 색상표**에서 라이트·다크 견본을 비교할 수 있습니다. 전체 색상값과 사용 규칙은 [SoyBeanUI 공용 색상표](Documentation/SoyBeanUI.md#공용-색상표)에 있습니다.

### 객체 설정과 Auto Layout

`SoyBeanCore`의 `.then`은 `NSObject` 하위 클래스나 `Then`을 채택한 Swift 클래스의 인스턴스를 설정하고 그대로 반환합니다. `SoyBeanUI`의 `snp.makeConstraints`는 iOS와 macOS에서 위치·중심·크기 제약을 한 번에 활성화합니다.

```swift
import SoyBean
import UIKit

let title = UILabel().then {
    $0.text = "곡 선택"
    $0.textAlignment = .center
}
view.addSubview(title)
let constraints = title.snp.makeConstraints {
    $0.top.equalTo(view.safeAreaLayoutGuide.topAnchor, offset: 16)
    $0.centerX.equalToSuperview()
    $0.height.equalTo(44)
}
```

네 가장자리를 함께 맞출 때는 `$0.edges.equalToSuperview(inset: 16)` 또는 `$0.edges.equalTo(view.safeAreaLayoutGuide, inset: 16)`을 사용합니다. 개별 제약은 반환된 `NSLayoutConstraint`의 `constant`로 조정하고, 그룹은 `NSLayoutConstraint.deactivate(constraints)`로 해제할 수 있습니다.

최대·최소 크기에는 `lessThanOrEqualTo`·`greaterThanOrEqualTo`를 사용합니다. 두 크기 사이의 비율은 `multiplier:`, 우선순위는 `priority(_:)`로 지정합니다.

```swift
title.snp.makeConstraints {
    $0.width.lessThanOrEqualTo(view.widthAnchor, multiplier: 0.8).priority(.defaultHigh)
}
```

`updateConstraints`는 같은 제약의 상수를 갱신합니다. 일치하지 않는 제약을 포함하면 빈 배열을 반환하고 기존 상수를 보존합니다. `remakeConstraints`는 해당 뷰의 `snp`로 설치한 제약을 교체합니다. `prepareConstraints`로 준비한 비활성 제약은 호출자가 직접 활성화·해제합니다.

`with`는 값을 복사해 수정한 결과를 반환하고, `do`는 인스턴스를 전달해 작업을 실행합니다.

```swift
let wideFrame = frame.with { $0.size.width = 240 }
title.do { $0.text = "곡 선택" }
```

### 로깅과 기본 확장

```swift
import SoyBeanCore

Log.info("화면 진입")

let value = ["딸기", "우유"][safe: 1]
let uniqueValues = ["B", "A", "B"].removeDuplicates() // ["B", "A"]
let digest = "SoyBean".toSHA256
```

로그는 `DEBUG` 빌드에서 OSLog로 출력됩니다.

### iOS 앱 설치 경로

iOS·iPadOS 17.4부터 비동기 코드에서 `try await Bundle.main.appInstallEnvironment`로 설치 경로를 조회합니다. TestFlight는 `.testFlight`, App Store는 `.appStore`, 그 밖의 경로는 `.other`입니다. 시스템 조회에 실패하면 오류가 전달됩니다.

iOS 15부터 지원하는 앱은 호출부를 `if #available(iOS 17.4, *)`로 감싸고, 이전 버전이거나 조회가 실패하면 설치 경로를 확인할 수 없는 상태로 처리합니다.

### 버전 비교와 Codable 저장

```swift
import SoyBean

let needsUpdate = try AppVersion(Bundle.main.appVersion) < AppVersion("2.4.0")

try UserDefaults.standard.save(profile, forKey: "profile")
let savedProfile = try UserDefaults.standard.load(Profile.self, forKey: "profile")
```

`AppVersion`은 `1.10`과 `1.9`처럼 자리수가 다른 숫자 버전을 올바르게 비교합니다. Codable 값은 JSON 데이터로 저장되며 `nil`을 저장하면 해당 키가 삭제됩니다.

### 포맷과 유효성 검사

```swift
import SoyBeanUtil

let displayDate = try FormatUtil.formatDate(
    "2026-07-21 14:30:00",
    to: .yy_Dot_MM_Dot_dd
)

let isEmail = RegExpUtil.evaluate(
    type: .email,
    compareWith: "user@example.com"
)
```

사업자등록번호와 국내 전화번호는 표시할 형식을 지정합니다.

```swift
FormatUtil.formatKoreanNumber("1234567890", as: .businessRegistration) // 123-45-67890
FormatUtil.formatKoreanNumber("0212345678", as: .phone) // 02-1234-5678
```

### UIKit 스크롤·목록과 텍스트 입력 (iOS)

```swift
scrollView.scroll(to: .top)
scrollView.scroll(to: .bottom, animated: false)
scrollView.scroll(to: .view(addressField))
let subscription = addressField.textPublisher.sink { text in print(text ?? "") }
```

세로 스크롤은 가로 위치를 유지하고 안전 영역과 인셋을 반영합니다. `textPublisher`는 구독 시 현재 텍스트를 전달하고 이후 `.editingChanged` 이벤트마다 값을 전달합니다. 코드로 텍스트를 대입한 뒤에도 구독자에게 알리려면 `sendActions(for: .editingChanged)`를 호출합니다. 스택 뷰 안의 짧은 목록에는 `CommonContentSizedTableView`와 `CommonContentSizedCollectionView`를 사용하면 콘텐츠와 상하 인셋에 맞춰 고유 높이가 갱신됩니다.

### Keychain

```swift
import SoyBeanUtil

KeychainManager.shared.save("access-token", forKey: "token")
let token = KeychainManager.shared.load(String.self, forKey: "token")
```

저장할 값은 `Codable`을 준수해야 합니다. Keychain Sharing을 사용하는 경우 `groupAt`에 타깃에 등록된 Access Group을 전달합니다.

### 커스텀 폰트

```swift
import SwiftUI
import SoyBeanUI

@main
struct MyApp: App {
    init() {
        Font.registerFonts()
    }

    var body: some Scene {
        WindowGroup {
            Text("SoyBean")
                .textStyle(
                    fontType: .pretendardSemiBold,
                    fontSize: 18,
                    color: .primary
                )
        }
    }
}
```

### Toast

```swift
import SoyBeanUI

view.sbShowToast(
    message: "저장되었습니다.",
    duration: .custom(4.5),
    isShowTop: true,
    type: .positive,
    font: .systemFont(ofSize: 17, weight: .medium)
)
```

Toast는 iOS의 `UIView`·`UIViewController`·SwiftUI `View`와 macOS의 `NSView`·`NSViewController`·SwiftUI `View`에서 사용할 수 있습니다. `.negative` 타입에는 흔들림 효과가 적용됩니다. 햅틱은 iOS에서만 발생합니다. `font`를 생략하면 14pt Medium 시스템 폰트를 사용합니다.

유형을 생략하면 일반(`.normal`) 토스트로 표시하며 별도 햅틱이나 흔들림이 없습니다. 긍정(`.positive`)은 파스텔 민트(`#9BECC4`), 부정(`.negative`)은 파스텔 로즈(`#FFBCC2`) 배경에 검정 글자와 검정 닫기 아이콘을 사용합니다. 두 색상은 시스템 모드와 테마 설정에 관계없이 고정됩니다.

`.short`는 3초, `.long`은 6초, `.custom(초)`는 지정한 시간 동안 표시합니다. `.infinity`는 토스트의 닫기 버튼을 누를 때까지 표시합니다. 닫기 버튼은 여러 줄 메시지에서도 토스트의 세로 중앙에 놓입니다. iOS에서 같은 창의 같은 위치에 무한 토스트를 여러 개 띄우면 최신 카드 뒤에 최대 두 장이 작고 어둡게 겹칩니다. 카드를 위로 밀면 다음, 아래로 밀면 이전 메시지로 탄성 플립 전환하며, 좌우로 밀면 현재 카드가 해당 방향으로 사라집니다. 닫기 버튼으로도 현재 메시지만 제거할 수 있습니다. 일반 토스트의 테마는 `.light`·`.dark`로 고정할 수 있고, 기본값인 `.system`은 현재 화면과 반대 밝기의 블러를 적용합니다. 토스트 너비는 내용에 맞춰 조절되며 iPad에서는 최대 400pt입니다.

iOS에서는 `UIWindow`에 모션을 지정할 수 있습니다. `.dropFromTop`은 물방울처럼 내려오고 등장 동작을 역재생해 위로 퇴장합니다. `.foldAtCenter`는 화면 중앙에서 펼쳐지고 같은 중심으로 접힙니다. 동작 줄이기를 켜면 페이드로 표시합니다.

ProMotion iPhone에서 토스트 모션을 60Hz보다 높은 주사율로 표시하려면 앱의 `Info.plist`에서 `CADisableMinimumFrameDurationOnPhone`을 Boolean `YES`로 설정합니다. 실제 주사율은 기기 상태에 따라 iOS가 결정합니다.

```swift
let toast = window.sbShowToast(message: "저장되었습니다.", motion: .dropFromTop, theme: .light)
```

반환된 `ToastView`는 `removeFromSuperview()`로 바로 닫을 수 있습니다. 일반 유형에서는 `textColor`로 글자와 닫기 아이콘 색상을 지정할 수 있습니다.

iOS에서는 `import SoyBeanUI` 또는 `import SoyBean` 후 `CommonTextField("이름", text: $name)`으로 데모 앱과 같은 SwiftUI 입력란을 사용할 수 있습니다. 폼에서는 `kind`로 일반·비밀번호·여러 줄 입력을 선택하고, `field`와 `focus`로 포커스를 연결하며, `isInvalid`로 검증 실패를 표시합니다.

SwiftUI의 `CommonGlassButton`은 기본형과 작은 링크형(`.compactLink`)을 제공하며 두 형태 모두 로딩(`isLoading`)과 비활성화(`.disabled(_:)`)를 지원합니다. iOS에서는 화면에 `.keyboardDismissButton(isPresented:dismiss:)`을 적용해 키보드 오른쪽 위에 닫기 버튼을 표시할 수 있습니다. [버튼 사용 예제](Documentation/SoyBeanUI.md#글래스-버튼과-키보드-닫기)

iOS에서는 `.sidebar(isPresented:)`로 화면 뒤에 사이드바를 두고 화면을 밀어 드러낼 수 있습니다. 가장자리 스와이프, 탭으로 닫기, 스와이프 제외 영역을 지원합니다. [사이드바 사용 예제](Documentation/SoyBeanUI.md#사이드바)

UIKit의 `UITextField` 키보드 툴바는 배경이 투명합니다. iOS 26 이상에서는 키보드 위 버튼에만 리퀴드 글래스가 표시됩니다.

SwiftUI의 `.shake(amount:)`는 0과 지정한 진폭을 번갈아 적용하면 매번 같은 방향과 세기로 세 번 흔들립니다.

로딩 표시는 `.indicator(isLoading: true, indicatorType: .topBar)`처럼 선택합니다. 로딩 배경과 표시색은 라이트·다크 모드에 맞춰 자동으로 변경됩니다. 기존 호출에서 `backgroundColor:`와 `tintColor:` 인자를 사용했다면 두 인자를 제거합니다. `.topBar`는 콘텐츠 상단에 높이 6pt의 이동하는 진행선을, `.skeleton`은 콘텐츠 자리에 맥동하는 자리표시자를, `.fadingDotsCapSule`은 중앙에 세 점과 ‘로딩 중’ 문구를 표시합니다. 상단 진행선과 중앙 캡슐은 흐려진 콘텐츠 위에 선명하게 표시됩니다. 전환 시 진행선은 위에서 내려오고, 스켈레톤은 콘텐츠의 실제 배치에 맞춰 표시되며, 중앙 캡슐은 살짝 커지며 나타납니다. 데모의 점선 안에서 읽기 목록 카드의 요약을 펼치거나 문서를 저장한 뒤 로딩 효과를 비교할 수 있습니다. 스켈레톤은 텍스트의 줄바꿈과 이미지 크기를 유지합니다. 내부 구조를 제공하지 않는 뷰는 원래 영역에 흐린 윤곽으로 표시합니다.

SwiftUI 로딩·키보드 대응·검증 피드백과 iOS 공유 화면·캘린더 내보내기는 [SoyBeanUI 전체 기능](Documentation/SoyBeanUI.md), multipart 본문과 알림 첨부 다운로드는 [SoyBeanUtil 전체 기능](Documentation/SoyBeanUtil.md)에서 예제를 확인할 수 있습니다.

## 문서 구성

README는 설치, 제품 선택 및 대표 사용법만 다룹니다. 전체 공개 기능 목록과 플랫폼 조건은 다음 문서에서 관리합니다.

- [SoyBeanCore 전체 기능](Documentation/SoyBeanCore.md)
- [SoyBeanUI 전체 기능](Documentation/SoyBeanUI.md)
- [SoyBeanUtil 전체 기능](Documentation/SoyBeanUtil.md)
- [플랫폼 지원](Documentation/PlatformSupport.md)

각 API의 정확한 매개변수, 반환값 및 실패 조건은 공개 선언의 `///` 문서 주석을 기준으로 합니다.

## 모듈 구조

```text
SoyBean
├── SoyBeanCore
├── SoyBeanUI ──> SoyBeanCore
└── SoyBeanUtil ─> SoyBeanCore
```

`SoyBeanCore`는 다른 하위 모듈에 의존하지 않습니다. UI와 유틸리티 모듈은 Core에만 의존합니다.

## 로컬 검증

```sh
swift build
swift test
```

플랫폼 전용 코드를 수정했다면 iOS 및 watchOS 타깃도 함께 컴파일해야 합니다. 검증 범위는 [플랫폼 지원 문서](Documentation/PlatformSupport.md)에 정리되어 있습니다.
