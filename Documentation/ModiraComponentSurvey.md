# 모디라 공통 UI 조사

2026년 12월 3일 기준 `modira.client-ios`의 로컬 작업본(HEAD `1fbc24c`)을 조사했습니다. `Modira/Presentation/Shared/Views`의 Swift 파일 54개 중 이름이 `Common`으로 시작하는 파일은 26개입니다. 아래 사용처 수는 정의 파일을 제외한 `Modira` 소스에서 해당 컴포넌트를 직접 호출하는 서로 다른 Swift 파일 수입니다.

## 버튼 동작과 전환

| 모디라 구현 | 동작 | SoyBeanUI와의 관계 |
| --- | --- | --- |
| `CommonKeyboardDismissButton.swift` | 현재 입력란의 포커스를 해제합니다. 키보드 위에 버튼만 나타나며 확대·페이드로 전환합니다. | `keyboardDismissButton(isPresented:dismiss:)`으로 제공합니다. 폼이나 시트 단위로 현재 포커스를 연결합니다. |
| `Authentication/Views/LoginView.swift`의 `AuthLinkButtonLabel` | 비밀번호 찾기와 회원가입이 작은 캡슐을 공유합니다. iPad에서는 버튼으로 시트를 열고 iPhone에서는 내비게이션 링크로 이동합니다. | 액션에는 `CommonGlassButton(..., style: .compactLink)`, 화면 이동에는 `CommonGlassLinkButtonLabel`을 사용합니다. |
| `CommonButton.swift` | 로그인·가입 등 8개 파일에서 사용합니다. 로딩 시 제목 자리에 진행 표시를 띄우고 연속 탭을 막습니다. 비활성처럼 표시하면서 탭하면 검증 안내를 실행하는 `onDisabledTap`도 제공합니다. 눌림 효과는 버튼을 잠시 확대합니다. | 글래스 버튼 두 형태 모두 `isLoading`과 SwiftUI의 `.disabled(_:)`를 지원합니다. 비활성 상태에서 액션을 차단합니다. 모디라의 입력 검증용 비활성 탭은 앱 특유의 동작입니다. |
| `CommonLoadingView.swift`, `PopupTransition.swift` | 화면 전체 로딩은 배경을 페이드하고 카드는 흐림·축소 상태에서 선명하게 표시합니다. ‘동작 줄이기’가 켜지면 크기와 흐림 변화를 생략합니다. | SoyBeanUI에는 화면 단위 로딩을 처리하는 `indicator(isLoading:…)`가 있습니다. 버튼 자체의 로딩은 `CommonGlassButton`이 담당합니다. |
| `CommonCooldownIndicator.swift`, `Shared/ViewModels/CommonActionCooldown.swift` | 인증번호 재요청 등에서 액션별 대기 시간과 남은 시간을 관리합니다. 회전 표시는 비밀번호 찾기·회원가입·모임 목록에서 사용합니다. | 요청이 끝난 뒤에도 재요청을 제한하는 기능입니다. SoyBeanCore의 `EventLimiter`와 목적이 일부 겹치며, 남은 시간 표시와 조기 해제가 추가 요구사항입니다. |

## 다른 앱에서도 재사용할 수 있는 컴포넌트

| 컴포넌트 | 확인한 사용처와 동작 | 패키지로 옮길 때 고려할 점 |
| --- | --- | --- |
| `CommonCopyButton` | 모임 상세·초대 수락 등 7개 파일. 복사 후 아이콘을 1.5초간 체크 표시로 바꾸고 햅틱을 줍니다. | 복사 완료 피드백까지 한 컨트롤로 제공할 수 있습니다. UI 모듈에서 Util 모듈을 참조하지 않도록 클립보드 접근 경계를 유지해야 합니다. |
| `CommonTextField`, `CommonTextView`, `CommonPlainTextField` | 한 줄 입력은 10개, 여러 줄 입력은 5개 파일에서 사용합니다. 글자 수·최대 길이·지우기·검증 표시·키보드 닫기를 공유합니다. 한 줄 비밀번호 입력은 보안 표시를 전환하고, 테두리 없는 편집형은 마이페이지에서 사용합니다. | SoyBeanUI의 `ValidationFeedback`, `shake(amount:)`, 키보드 닫기를 조합할 수 있습니다. 모디라 테마와 앱 폰트는 분리해야 합니다. |
| `CommonCheckBoxLabel`, `CheckboxToggleStyle` | 약관 동의·투표 작성·달력 사이드바 등 4개 파일. 여러 줄 문구에서도 체크 상자를 첫 줄에 맞춥니다. | 시스템 `Toggle`의 상태와 접근성을 유지하면서 체크박스 표현을 재사용할 수 있습니다. |
| `EmailDomainSuggestionChips` | 로그인·비밀번호 찾기·회원가입 3개 파일. 입력한 도메인 접두어에 맞는 후보를 보여 주고 선택 시 최대 길이를 적용합니다. | 도메인 목록과 입력 길이를 호출자가 지정하면 인증 정책이 다른 앱에도 쓸 수 있습니다. |
| `CommonConfirmationPopover`, `CommonDestructiveConfirmation`, `CommonInfoBottomSheet` | 일반 확인 말풍선, 삭제 등 파괴적 동작 확인, 안내용 시스템 시트입니다. 확인 말풍선은 모임 목록·모임 일정 상세·모임 상세에서 사용합니다. | 표시 내용·액션·전환은 공유할 수 있습니다. 안내 시트에는 iOS 15용 높이 대체 처리도 있습니다. |
| `CommonDashedDivider`, `CommonCenteredScrollView` | 점선 구분선은 장소 검색·투표 작성 등 4개 파일에서 사용합니다. 스크롤 컨테이너는 로그인·개인정보 동의에서 iPad의 짧은 내용을 화면 중앙보다 위에 배치합니다. | 각각 독립된 작은 레이아웃 컴포넌트로 옮길 수 있습니다. |
| `CommonAttentionFlash`, `CommonWaveText`, `CommonPullToRefresh` | 특정 영역의 테두리 강조, 글자별 파도 효과, 당긴 거리에 따라 채워지는 새로고침 표시입니다. 테두리 강조는 모임·일정·투표 상세에서 사용합니다. | 각 효과의 ‘동작 줄이기’ 처리와 제스처를 소유하는 화면의 책임을 함께 확인해야 합니다. |

## 기존 기능과 겹치거나 앱 정책에 연결된 구현

- `CommonToast`는 이미 SoyBean의 `sbShowToast`를 호출합니다. 모디라에서 상단 표시·3초·성공/실패 타입을 선택하는 래퍼입니다. 캘린더 내보내기와 햅틱 역시 SoyBeanUI에 대응 기능이 있습니다.
- `CommonColorPicker`는 회원·모임 표시 색을 서버의 대문자 `#RRGGBB` 형식으로 전달합니다. `CommonLinkGuidePopup`과 `CommonPrivacyAgreementPopup`은 앱의 링크 안내·약관 동의 흐름에 연결됩니다.
- `CommonSpamMailboxNotice`는 Apple 비공개 이메일을 구분해 인증 안내 문구를 바꿉니다. `CommonVoteDeadlineCountdown`은 투표 마감 시각과 스크롤 위치에 따라 남은 시간 카드를 고정 캡슐로 전환합니다.
- `CommonNativeAdRow`에는 Google Mobile Ads 의존성과 모디라의 광고 배치 간격이 있습니다. SoyBean은 외부 패키지 의존성 없이 배포합니다.
- `CommonRadioButtonLabel`, `CommonDetailRow`, `CommonDetailTextRow`는 조사한 앱 Swift 소스에서 정의 외의 직접 사용처를 찾지 못했습니다.
