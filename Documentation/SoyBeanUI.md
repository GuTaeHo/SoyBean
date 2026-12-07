# SoyBeanUI

`SoyBeanUI`는 SwiftUI 공통 기능, 패키지 폰트, Toast 및 UIKit·AppKit 확장을 제공합니다. 플랫폼 전용 API는 표에 별도로 표시합니다.

정확한 매개변수, 반환값 및 실패 조건은 각 공개 선언의 `///` 문서 주석을 기준으로 합니다.

## SwiftUI 컴포넌트와 modifier

| API | 설명 | 플랫폼 |
| --- | --- | --- |
| `CommonGlassButton` | 기본형과 작은 링크형 버튼의 눌림, 로딩, 비활성 상태를 표시합니다. | 전체 |
| `CommonGlassLinkButtonLabel` | 내비게이션 링크에도 작은 링크형 버튼과 같은 라벨을 표시합니다. | 전체 |
| `View.keyboardDismissButton(isPresented:dismiss:)` | 키보드 오른쪽 위에 닫기 버튼을 배치합니다. | iOS |
| `NumberAnimationTextView` | 숫자 변경 애니메이션을 제공하며 구버전 OS에서는 일반 텍스트로 표시합니다. | 전체 |
| `View.shake(amount:)` | 값이 애니메이션되는 동안 뷰를 좌우로 흔듭니다. | 전체 |
| `View.textStyle(...)` | 패키지 폰트, 크기, 색상 및 정렬을 한 번에 적용합니다. | 전체 |
| `View.indicator(isLoading:...)` | 로딩 중 입력을 막고 기본 원형, 흐림만, 상단 진행선, 스켈레톤, 중앙 캡슐 중 선택한 유형을 표시합니다. | 전체 |
| `ValidationFeedback` | 검증 실패 입력 항목의 흔들림 횟수와 스크롤 대상을 관리합니다. | 전체 |
| `View.validationFieldID(_:)` | 입력 항목에 검증용 스크롤 식별자를 지정합니다. | 전체 |
| `View.scrollsToValidationField(_:proxy:)` | 실패한 입력 항목으로 스크롤하고 대상을 초기화합니다. | 전체 |
| `Animation.validationShake` | 입력 검증 실패에 사용하는 흔들림 애니메이션입니다. | 전체 |
| `View.contentMaxWidth(_:)` | iOS regular 너비 또는 macOS에서 콘텐츠 최대 너비를 제한합니다. | iOS, macOS |
| `View.sidebar(isPresented:width:edge:...)` | 화면 뒤에 사이드바를 두고 화면을 밀어 드러냅니다. 가장자리 스와이프, 탭으로 닫기를 지원합니다. | iOS |
| `View.sidebarDragExcluded()` | 이 영역에서 시작한 드래그를 사이드바 스와이프에서 제외합니다. | iOS |
| `View.sidebarScrollAxisLocked()` | 사이드바 안의 스크롤이 처음 판정한 축을 유지하게 합니다. | iOS |
| `View.keyboardAdaptive(_:isIgnoreSafeArea:)` | 키보드와 겹치는 만큼 하단 여백을 변경합니다. | iOS |
| `View.alertPresentationHaptics(isPresented:)` | 얼럿이 나타날 때 경고 햅틱을 실행합니다. | iOS |
| `View.controlValueHaptics(value:)` | 전달한 값이 바뀔 때 선택 햅틱을 실행합니다. | iOS |
| `View.loadCustomFontsForXcodePreviews()` | Xcode Preview에서 패키지 폰트를 등록합니다. | 전체 |

```swift
@State private var shakeAmount = 0.0

Text("입력값을 확인하세요")
    .shake(amount: shakeAmount)

Button("검증") {
    withAnimation(.linear(duration: 0.45)) {
        shakeAmount = shakeAmount == 0 ? 6 : 0
    }
}
```

로딩 화면은 앱 전용 이미지나 색상을 요구하지 않습니다.

```swift
Form {
    // 입력 화면
}
.indicator(isLoading: viewModel.isLoading)
.keyboardAdaptive()
.contentMaxWidth()
```

### 사이드바

`sidebar(isPresented:)`는 사이드바를 화면 뒤에 깔고, 위 화면을 반대 방향으로 밀어 드러냅니다. 밀려난 화면은 드러난 비율만큼 모서리가 둥글어지고 그림자가 짙어지며, iOS 26 이상에서는 기기 디스플레이 곡률을 따릅니다. 내비게이션 막대까지 함께 밀려나도록 `NavigationView` 바깥에 적용합니다.

- 닫힌 상태에서는 사이드바가 붙은 가장자리 24pt에서 시작한 가로 스와이프만 사이드바를 엽니다. 열린 상태에서는 화면 어디서든 닫는 방향으로 스와이프하거나 밀려난 화면을 누르면 닫힙니다.
- 사이드바 폭은 기본 288pt이며 화면 폭의 80%를 넘지 않습니다.
- 처음 판정한 가로·세로 축을 손을 뗄 때까지 유지해 목록 스크롤과 겹치지 않습니다. 손을 뗄 때는 관성을 반영해 열림 여부를 정합니다.
- 화면 안에 자체 가로 제스처가 있으면 `\.sidebarEdgeActivation` 값의 `capturesDrag(startingAt:)`로 사이드바 몫의 드래그를 양보합니다. 위치는 `SidebarMetrics.contentCoordinateSpace` 좌표 공간 기준입니다.
- 함께 밀리지 않는 고정 층(예: 탭 바 위 버튼)은 `onRevealChange`로 드러남 여부를 받아 숨깁니다.

```swift
@State private var showsSidebar = false

NavigationView {
    CalendarView()
        .toolbar {
            Button { showsSidebar.toggle() } label: { Image(systemName: "sidebar.left") }
        }
}
.sidebar(isPresented: $showsSidebar, background: surfaceColor) {
    FilterList()
        .sidebarScrollAxisLocked()
}
```

### 글래스 버튼과 키보드 닫기

`CommonGlassButton` 기본형은 시스템 글래스 버튼 스타일을 사용합니다. `.compactLink`는 텍스트에 가로 8pt, 세로 4pt 여백을 둔 캡슐에 글래스 효과를 적용합니다. 두 형태 모두 `isLoading`이 참이면 버튼 크기를 유지하면서 진행 표시로 전환하고 탭을 차단합니다. VoiceOver는 이 상태를 ‘처리 중’으로 읽습니다. 입력 조건에 따른 비활성화는 SwiftUI의 `.disabled(_:)`로 지정합니다. 기본형의 글래스는 시스템 눌림 효과를 사용합니다. 작은 링크형과 대체 캡슐은 탭하는 동안 살짝 작아지며, ‘동작 줄이기’가 켜진 경우 투명도만 바뀝니다.

```swift
CommonGlassButton("저장", isLoading: isSaving) { save() }
    .disabled(!canSave)

CommonGlassButton("비밀번호 찾기", style: .compactLink) { showsPasswordReset = true }

NavigationLink(destination: SignUpView()) {
    CommonGlassLinkButtonLabel("회원가입")
}
.buttonStyle(.plain)
```

Xcode 26 이상으로 빌드하면 iOS·macOS·watchOS 26 이상에서 Liquid Glass를 사용합니다. 이전 OS 또는 이전 SDK에서는 기본형은 반투명 캡슐, 작은 링크형은 밑줄 텍스트로 표시합니다. watchOS 8·9의 기본형은 반투명 단색 캡슐을 사용합니다.

iOS에서는 화면이나 시트의 남는 공간을 채우는 컨테이너에 닫기 동작을 한 번 연결합니다. 여러 입력란이 같은 포커스 상태를 공유하면 현재 입력란의 포커스를 해제합니다. 키보드의 표시 위치에 맞춰 닫기 버튼이 나타나며, 하드웨어 키보드만 사용하는 경우처럼 소프트웨어 키보드 영역이 없으면 숨깁니다.

```swift
struct AccountForm: View {
    private enum Field { case email, password }

    @State private var email = ""
    @State private var password = ""
    @FocusState private var field: Field?

    var body: some View {
        Form {
            TextField("이메일", text: $email).focused($field, equals: .email)
            SecureField("비밀번호", text: $password).focused($field, equals: .password)
        }
        .keyboardDismissButton(isPresented: field != nil) { field = nil }
    }
}
```

## 공용 색상표

`SoyBeanColor`는 iOS·macOS·watchOS에서 사용하는 불투명 sRGB 색상표입니다. 라이트와 다크 값이 같은 항목은 두 모드에서 같은 색을 유지합니다.

| 이름 | 라이트 | 다크 | 사용 규칙 |
| --- | --- | --- | --- |
| `primaryAction` | `#8B5B34` | `#C49364` | 확인·저장처럼 화면의 주된 실행 버튼 배경에 사용합니다. |
| `primaryActionPastel` | `#E4D2BF` | `#E4D2BF` | `primaryAction`와 짝을 이루며 주요 작업을 안내하는 카드의 배경에 사용합니다. |
| `onPrimaryAction` | `#FFFCF6` | `#1F1C18` | 주요 버튼 위의 제목과 아이콘에 사용합니다. |
| `selectedControl` | `#F37B32` | `#F37B32` | 선택된 탭의 표시선이나 켜진 스위치에 사용합니다. |
| `selectedControlPastel` | `#F5CBAE` | `#F5CBAE` | `selectedControl`와 짝을 이루며 선택된 칩이나 목록 행의 배경에 사용합니다. |
| `link` | `#006CE2` | `#609CFF` | 다른 화면이나 상세 정보로 이동하는 링크에 사용합니다. |
| `linkPastel` | `#BCD6F5` | `#BCD6F5` | `link`와 짝을 이루며 상세 화면으로 이동하는 링크 카드의 배경에 사용합니다. |
| `highlightBackground` | `#01CAFF` | `#01CAFF` | 쿠폰이나 혜택 배지 배경에 사용합니다. |
| `highlightPastel` | `#BCE9F3` | `#BCE9F3` | `highlightBackground`와 짝을 이루며 쿠폰과 혜택 안내 영역의 배경에 사용합니다. |
| `premiumAccent` | `#9B84EE` | `#9B84EE` | 구독 상품이나 유료 기능을 구분하는 배지에 사용합니다. |
| `premiumPastel` | `#D9CFF1` | `#D9CFF1` | `premiumAccent`와 짝을 이루며 구독 혜택 카드와 유료 기능 안내의 배경에 사용합니다. |
| `warningBackground` | `#FAA61A` | `#FAA61A` | 진행하기 전에 확인이 필요한 상태의 배경에 사용합니다. |
| `warningPastel` | `#F5DFB5` | `#F5DFB5` | `warningBackground`와 짝을 이루며 주의 문구가 포함된 안내 영역의 배경에 사용합니다. |
| `onHighlight` | `#212121` | `#212121` | 주황·시안·보라·노랑 강조 배경과 파스텔 배경의 글자와 아이콘에 사용합니다. |
| `positiveAccent` | `#1E865C` | `#1E865C` | 저장·처리 완료를 알리는 체크 아이콘과 상태 표시에 사용합니다. |
| `positiveBackground` | `#9BECC4` | `#9BECC4` | 저장·처리 완료 토스트의 배경에 검정 글자와 함께 사용합니다. |
| `negativeAccent` | `#CE4252` | `#CE4252` | 입력 오류 아이콘과 실패 상태의 테두리에 사용합니다. |
| `negativeBackground` | `#FFBCC2` | `#FFBCC2` | 실패·오류 토스트의 배경에 검정 글자와 함께 사용합니다. |
| `primaryText` | `#212121` | `#E0E0E0` | 제목과 본문처럼 먼저 읽어야 하는 내용에 사용합니다. |
| `secondaryText` | `#666666` | `#B0B0B0` | 날짜·단위·보충 설명에 사용합니다. |
| `pageBackground` | `#F9F9F9` | `#121212` | 목록이나 카드 뒤의 화면 전체 배경에 사용합니다. |
| `surface` | `#FFFFFF` | `#2F3136` | 화면 배경 위에 놓이는 카드와 시트에 사용합니다. |
| `border` | `#E6E6E6` | `#404044` | 카드 외곽과 입력 영역의 테두리에 사용합니다. |

파스텔 배경 위의 글자와 아이콘에는 라이트·다크 모드 모두 짙은 `onHighlight`를 사용합니다. 주요 실행 버튼에는 `primaryAction`과 `onPrimaryAction`을 짝지어 사용합니다. 선택 상태는 `selectedControl`과 체크 표시로 표현하고, 처리 결과는 `positiveBackground` 또는 `negativeBackground`와 결과 문구로 표현합니다. 작은 본문과 보충 설명에는 각각 `primaryText`와 `secondaryText`를 사용합니다.

| 참고 앱 | 색상 선정에 반영한 사례 |
| --- | --- |
| 모디라 | 테마의 갈색 강조와 종이색 전경, 구독 카드의 밝은 갈색, 다크 카드 경계선 |
| 블라섬 | 선택 탭의 주황색, 구독 버튼의 보라색, 노란색 견본, 강조 표면의 짙은 회색 |
| 찌익 | 토글과 체크박스의 주황색, 기본·보조 본문과 화면 배경의 명암 쌍 |
| 대구로 배달 | 브랜드 시안, 블루 800, 배경·테두리·본문으로 구분한 회색 단계 |

SwiftUI에서는 뷰의 `@Environment(\.colorScheme)`을 전달합니다. UIKit과 AppKit의 `uiColor`·`nsColor`는 표시 중인 뷰의 외관을 따릅니다.

```swift
import SoyBeanUI
import SwiftUI

struct StatusLabel: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Text("저장 완료")
            .foregroundStyle(SoyBeanColor.primaryText.color(for: scheme))
    }
}
```

```swift
// UIKit
button.backgroundColor = SoyBeanColor.primaryAction.uiColor
button.setTitleColor(SoyBeanColor.onPrimaryAction.uiColor, for: .normal)

// AppKit
label.textColor = SoyBeanColor.secondaryText.nsColor
```

## 폰트

포함된 폰트는 앱 진입 시 `Font.registerFonts()`로 등록합니다.

| 글꼴 | `FontType` |
| --- | --- |
| Pretendard | `pretendardRegular`, `pretendardMedium`, `pretendardSemiBold`, `pretendardBold` |
| IBM Plex Sans KR | `IBMPlexThin`, `IBMPlexLight`, `IBMPlexRegular`, `IBMPlexMedium`, `IBMPlexSemiBold`, `IBMPlexBold` |
| NanumSquareRound | `nanumSquareRoundLight`, `nanumSquareRoundRegular`, `nanumSquareRoundBold`, `nanumSquareRoundExtraBold` |

| API | 설명 | 플랫폼 |
| --- | --- | --- |
| `Font.custom(_:size:)` | `FontType`으로 SwiftUI 폰트를 생성합니다. | 전체 |
| `Font.registerFonts()` | 번들 OTF 파일을 프로세스에 등록하고 성공한 이름을 반환합니다. | 전체 |
| `UIFont.custom(type:size:)` | 패키지 폰트 또는 대체 시스템 폰트를 반환합니다. | iOS |
| `UIFont.fontNames()` | 등록된 UIKit 폰트 이름을 반환합니다. | iOS |
| `NSFont.custom(type:size:)` | 패키지 폰트 또는 대체 시스템 폰트를 반환합니다. | macOS |
| `NSFont.fontNames()` | 등록된 AppKit 폰트 이름을 반환합니다. | macOS |

## 색상, 문자열 및 여백

| API | 설명 | 플랫폼 |
| --- | --- | --- |
| `Color.init(red:green:blue:alpha:)` | 0...1 RGB 값으로 색상을 생성하고 범위를 제한합니다. | 전체 |
| `Color.init(hex:alpha:)` | 3자리 또는 6자리 HEX 문자열로 색상을 생성합니다. | 전체 |
| `ColorConvertible` | SwiftUI `Color` 변환 속성을 요구합니다. | 전체 |
| `Color.toSwiftUIColor` | 현재 SwiftUI 색상을 반환합니다. | 전체 |
| `Color.toUIColor` | SwiftUI 색상을 UIKit 색상으로 변환합니다. | iOS |
| `Comparable.clamped(to:)` | 값을 닫힌 범위 안으로 제한합니다. | 전체 |
| `AttributedString.styledText(...)` | 패키지 폰트, 색상 및 정렬을 적용합니다. | iOS, macOS |
| `AttributedString.toMutable` | `NSMutableAttributedString`으로 변환합니다. | 전체 |
| `AttributedStringBuilder` | 속성이 다른 문자열 조각을 체이닝으로 이어 붙여 `NSAttributedString` 또는 `AttributedString`을 만듭니다. | iOS, macOS |
| `EdgeInsets` 편의 생성자 | 전체·가로·세로 여백을 간단히 생성합니다. | 전체 |
| `NSDirectionalEdgeInsets` 편의 생성자 | 전체·가로·세로 여백을 간단히 생성합니다. | 전체 |

## Toast

| API | 설명 | 플랫폼 |
| --- | --- | --- |
| `ToastDuration.short` | 3초 동안 표시합니다. | iOS, macOS |
| `ToastDuration.long` | 6초 동안 표시합니다. | iOS, macOS |
| `ToastDuration.custom(초)` | 지정한 시간 동안 표시합니다. 음수나 유한하지 않은 값에는 3초를 적용합니다. | iOS, macOS |
| `ToastDuration.infinity` | 닫기 버튼을 누를 때까지 표시합니다. iOS 상단 토스트는 위로 밀어서도 닫을 수 있습니다. | iOS, macOS |
| `ToastTheme.light` | 밝은 시스템 블러와 어두운 글자를 사용합니다. | iOS, macOS |
| `ToastTheme.dark` | 어두운 시스템 블러와 밝은 글자를 사용합니다. | iOS, macOS |
| `ToastTheme.system` | 다크 모드에서는 라이트 테마, 라이트 모드에서는 다크 테마를 적용합니다. 기본값입니다. | iOS, macOS |
| `ToastType.normal` | 기본 유형입니다. 선택한 테마를 적용하며 별도 햅틱이나 흔들림이 없습니다. | iOS, macOS |
| `ToastType.positive` | 파스텔 민트 배경과 검정 글자·닫기 아이콘을 표시합니다. iOS에서는 성공 햅틱이 발생합니다. | iOS, macOS |
| `ToastType.negative` | 파스텔 로즈 배경과 검정 글자·닫기 아이콘을 표시합니다. iOS 상단 낙하·중앙 펼침 모션에서도 등장 직후 좌우로 흔들립니다. iOS에서는 오류 햅틱도 발생합니다. | iOS, macOS |
| `ToastView.init(message:font:theme:)` | 일반 토스트 뷰를 직접 생성합니다. | iOS, macOS |
| `ToastView.init(message:type:font:theme:)` | 지정한 유형의 토스트 뷰를 생성합니다. 테마는 일반 유형에 적용합니다. | iOS, macOS |
| `sbShowToast(message:duration:isShowTop:type:font:theme:)` | 중앙 또는 상단 Toast를 표시합니다. | iOS, macOS |
| `UIWindow.sbShowToast(message:motion:duration:type:font:theme:)` | 지정한 창에 Toast를 표시하고 해당 `ToastView`를 반환합니다. | iOS |
| `ToastMotion.dropFromTop` | 안전 영역 상단에 낙하해 안착하고, 등장 동작을 역재생해 퇴장합니다. | iOS |
| `ToastMotion.foldAtCenter` | 화면 중앙에서 펼쳐지고 본문을 먼저 흐리며 같은 중심으로 접힙니다. | iOS |
| `ToastView.textColor` | 일반 토스트의 글자와 닫기 버튼 색상을 지정합니다. `nil`은 선택한 테마의 글자색을 적용합니다. | iOS |

`sbShowToast`는 다음 타입에서 제공됩니다.

- iOS: `UIView`, `UIViewController`, SwiftUI `View` 및 `UIWindow`의 모션 지정 오버로드
- macOS: `NSView`, `NSViewController`, SwiftUI `View`

`font`에는 iOS에서 `UIFont`, macOS에서 `NSFont`를 전달합니다. 토스트를 표시하거나 `ToastView`를 직접 생성할 때 `font`를 생략하면 14pt Medium 시스템 폰트를 사용합니다.

토스트 너비는 가장 긴 줄과 닫기 버튼, 좌우 여백에 맞춰 조절합니다. 가용 너비에서 줄바꿈하고, iPad에서는 400pt를 상한으로 적용합니다. 모서리 반경은 줄 수와 관계없이 26pt입니다.

`.infinity`의 14pt 닫기 아이콘은 메시지 줄 수에 관계없이 토스트의 세로 중앙에 맞추며, 클릭 영역은 36×36pt입니다. iOS에서는 무한 토스트를 왼쪽이나 오른쪽으로 밀어 현재 카드만 닫을 수 있습니다.

`UIWindow`에서 모션을 지정한 경우 동작 줄이기에 따라 페이드로 표시합니다. 활성 창에서 선택한 모션이 끝날 때 `ToastType`에 해당하는 햅틱이 발생합니다.

SwiftUI API는 새 View를 반환하는 modifier가 아니라 표시 동작을 실행하는 메서드이므로 버튼 액션 등의 실행 시점에 호출합니다.

## UIKit 확장

다음 API는 iOS에서만 사용할 수 있습니다.

| 대상 | API | 설명 |
| --- | --- | --- |
| `HapticManager` | `shared` | 공용 햅틱 관리자입니다. |
| `HapticManager` | `notificationGenerator`·`selectionGenerator` | 재사용되는 UIKit feedback generator입니다. |
| `HapticManager` | `HapticType`·`start(_:)` | impact, notification 및 selection 햅틱을 표현하고 실행합니다. |
| `UIBarButtonItem` | `UIBarButtonItemTargetClosure` | 버튼과 함께 호출되는 closure 타입입니다. |
| `UIBarButtonItem` | closure 생성자 | title 또는 image 버튼 액션을 closure로 받습니다. |
| `UIApplication` | `currentWindow` | 연결된 모든 씬에서 키 윈도우를 찾습니다. 앱 익스텐션에서는 사용할 수 없습니다. |
| `UIApplication` | `bottomSafeArea` | 키 윈도우의 하단 안전 영역 높이를 반환합니다. |
| `UIApplication` | `topViewController` | 키 윈도우에서 화면에 보이는 최상위 뷰 컨트롤러를 반환합니다. |
| `UIWindow` | `visibleViewController` | 이 윈도우에서 화면에 보이는 최상위 뷰 컨트롤러를 반환합니다. |
| `UIWindow` | `topViewController(_:)` | 모달, 내비게이션, 탭 계층을 따라 최상위 뷰 컨트롤러를 찾습니다. |
| `UITableView` | `registerCell(fromNib:bundle:)`·`registerCell(fromClass:)` | 클래스 이름을 재사용 식별자로 셀을 등록합니다. |
| `UITableView` | `registerHeaderFooterNib(fromNib:bundle:)`·`registerHeaderFooterView(fromClass:)` | 클래스 이름을 재사용 식별자로 헤더·푸터 뷰를 등록합니다. |
| `UITableView` | `dequeueCell(_:for:)`·`dequeueHeaderFooterView(from:)` | 타입으로 캐스팅해 꺼냅니다. 실패하면 디버그 빌드에서 중단합니다. |
| `UICollectionView` | `registerCell(_:)`·`registerCellFromNib(_:bundle:)` | 클래스 이름을 재사용 식별자로 셀을 등록합니다. |
| `UICollectionView` | `registerSupplementaryView(_:ofKind:)`·`registerSupplementaryViewFromNib(_:ofKind:bundle:)` | 클래스 이름을 재사용 식별자로 보충 뷰를 등록합니다. |
| `UICollectionView` | `dequeueCell(_:for:)`·`dequeueSupplementaryView(_:ofKind:for:)` | 타입으로 캐스팅해 꺼냅니다. 실패하면 디버그 빌드에서 중단합니다. |
| `UICollectionView` | `scroll(to:alignment:animated:)`·`scrollToTopWithContentInsets(animated:)` | 아이템 위치 또는 인셋을 포함한 최상단으로 스크롤합니다. |
| `UIColor` | RGB·HEX 생성자 | 정수 RGB 또는 HEX 문자열로 색상을 생성합니다. |
| `UIColor` | `toHexString()` | 색상을 6자리 HEX 문자열로 변환합니다. |
| `UIColor` | `toSwiftUIColor` | SwiftUI 색상으로 변환합니다. |
| `UIStackView` | 편의 생성자 | 축, 간격, 정렬, 배치, 여백 및 하위 뷰를 설정합니다. |
| `UIStackView` | `addArrangedSubviews` | 여러 arranged subview를 추가합니다. |
| `UIStackView` | `removeSubview` | arranged subview와 실제 뷰를 함께 제거합니다. |
| `UIStackView` | `removeAllSubviews` | 모든 arranged subview를 제거합니다. |
| `UITextField` | `addDoneButtonOnKeyboard` | 키보드 위에 닫기 버튼을 추가합니다. |
| `UITextField` | `addPreviousNextDoneOnKeyboard` | 이전·다음·완료 툴바를 추가합니다. |
| `UITextField` | `doneButtonAction` | 현재 텍스트필드의 입력을 종료합니다. |
| `UIViewController` | `addChilds(_:to:)` | 자식 뷰 컨트롤러를 컨테이너 뷰에 꽉 차게 추가하고 `didMove(toParent:)`까지 호출합니다. |
| `UIViewController` | `removeChilds(_:)` | 자식 뷰 컨트롤러를 제거합니다. 이 뷰 컨트롤러의 자식이 아니면 무시합니다. |
| `UIView` | `convert(to:)` | 뷰 원점을 대상 좌표계로 변환합니다. |
| `UIView` | `hidden`·`display` | 선택적으로 애니메이션하며 표시 상태를 바꿉니다. |
| `UIView` | `shake` | 좌우 흔들림과 오류 햅틱을 실행합니다. |
| `UIView` | `addSubviews` | 여러 하위 뷰를 추가합니다. |
| `UIView` | `borderWidth`·`borderColor`·`cornerRadius` | Interface Builder에서 사용할 수 있는 레이어 속성입니다. 테두리 색이 없으면 `borderColor`는 `nil`입니다. |

### UIKit Combine Publisher

| 대상 | API | 설명 |
| --- | --- | --- |
| `UIControl` | `controlEventPublisher(for:)` | 지정한 control event를 `Void` 값으로 전달합니다. |
| `UIControl.Event` | `defaultValueEvents` | editing event와 value changed를 묶은 기본 이벤트입니다. |
| `UIButton` | `touchUpInsidePublisher` | 버튼 탭을 전달합니다. |
| `UIRefreshControl` | `isRefreshingPublisher` | 현재 값부터 새로고침 상태를 전달합니다. |
| `UIView` | `tapPublisher` | 새 탭 제스처를 뷰에 연결하고 recognizer를 전달합니다. |

구독을 취소하면 패키지가 추가한 action 또는 gesture recognizer도 제거됩니다.

## 시스템 화면 연결

다음 API는 iOS에서만 사용할 수 있습니다.

| API | 설명 |
| --- | --- |
| `ShareSheet` | `UIActivityViewController`를 SwiftUI sheet로 감쌉니다. |
| `View.shareSheet(isPresented:items:activities:)` | 문자열, URL, 이미지 등을 시스템 공유 화면으로 전달합니다. |
| `CalendarExportEvent` | 캘린더 편집 화면에 전달할 제목, 메모, 위치와 기간을 표현합니다. |
| `CalendarExportManager.export(_:)` | OS 버전과 권한 상태를 확인하고 캘린더 편집 화면을 준비합니다. |
| `View.calendarExport(using:)` | 캘린더 편집 화면과 접근 실패 안내를 표시합니다. |

```swift
@StateObject private var calendarExport = CalendarExportManager()

var body: some View {
    Button("캘린더에 추가") {
        calendarExport.export(
            CalendarExportEvent(
                title: "일정",
                startDate: startDate,
                endDate: endDate
            )
        )
    }
    .calendarExport(using: calendarExport)
}
```

iOS 16 이하에서는 캘린더 권한을 요청하므로 앱의 `Info.plist`에 `NSCalendarsUsageDescription`을 추가해야 합니다. `CalendarExportManager`는 일정을 바로 저장하지 않고 사용자가 내용을 확인하거나 수정할 수 있는 시스템 편집 화면을 표시합니다.

## Core Animation

| API | 설명 | 플랫폼 |
| --- | --- | --- |
| `CALayer.isExistLayer(name:)` | 이름이 같은 하위 레이어가 있는지 확인합니다. | iOS, macOS |
| `CALayer.removeLayer(name:)` | 이름이 같은 하위 레이어와 애니메이션을 제거합니다. | iOS, macOS |

`CALayer`는 watchOS에서 제공되지 않으므로 이 확장은 iOS와 macOS에서만 컴파일됩니다.

## 관련 문서

- [SoyBeanCore](SoyBeanCore.md)
- [SoyBeanUtil](SoyBeanUtil.md)
- [플랫폼 지원](PlatformSupport.md)
