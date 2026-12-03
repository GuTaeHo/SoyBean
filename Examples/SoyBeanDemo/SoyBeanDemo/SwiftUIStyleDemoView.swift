import SoyBean
import SwiftUI
import UIKit

/// 공용 색상의 용도와 모드별 실제 값을 비교합니다.
struct PaletteDemoView: View {
    private enum Metrics {
        static let swatchSize: CGFloat = 20
    }

    var body: some View {
        List {
            Section("버튼과 탐색") {
                row(.primaryAction, title: "주요 버튼", usage: "확인·저장처럼 화면의 주된 실행 버튼 배경에 사용합니다.",
                    pastel: (.primaryActionPastel, "주요 작업을 안내하는 카드의 배경에 사용합니다."))
                row(.onPrimaryAction, title: "주요 버튼 글자", usage: "주요 버튼 위의 제목과 아이콘에 사용합니다.")
                row(.selectedControl, title: "선택 상태", usage: "선택된 탭의 표시선이나 켜진 스위치에 사용합니다.",
                    pastel: (.selectedControlPastel, "선택된 칩이나 목록 행의 배경에 사용합니다."))
                row(.link, title: "링크", usage: "다른 화면이나 상세 정보로 이동하는 링크에 사용합니다.",
                    pastel: (.linkPastel, "상세 화면으로 이동하는 링크 카드의 배경에 사용합니다."))
            }
            Section("강조와 피드백") {
                row(.highlightBackground, title: "혜택 강조", usage: "쿠폰이나 혜택 배지 배경에 사용합니다.",
                    pastel: (.highlightPastel, "쿠폰과 혜택 안내 영역의 배경에 사용합니다."))
                row(.premiumAccent, title: "구독 강조", usage: "구독 상품이나 유료 기능을 구분하는 배지에 사용합니다.",
                    pastel: (.premiumPastel, "구독 혜택 카드와 유료 기능 안내의 배경에 사용합니다."))
                row(.warningBackground, title: "주의", usage: "진행하기 전에 확인이 필요한 상태의 배경에 사용합니다.",
                    pastel: (.warningPastel, "주의 문구가 포함된 안내 영역의 배경에 사용합니다."))
                row(.onHighlight, title: "강조 배경 글자", usage: "주황·시안·보라·노랑 강조 배경과 파스텔 배경의 글자와 아이콘에 사용합니다.")
                row(.positiveAccent, title: "완료 강조", usage: "저장·처리 완료를 알리는 체크 아이콘과 상태 표시에 사용합니다.")
                row(.positiveBackground, title: "완료 배경", usage: "저장·처리 완료 토스트의 배경에 검정 글자와 함께 사용합니다.")
                row(.negativeAccent, title: "오류 강조", usage: "입력 오류 아이콘과 실패 상태의 테두리에 사용합니다.")
                row(.negativeBackground, title: "오류 배경", usage: "실패·오류 토스트의 배경에 검정 글자와 함께 사용합니다.")
            }
            Section("본문과 표면") {
                row(.primaryText, title: "본문", usage: "제목과 본문처럼 먼저 읽어야 하는 내용에 사용합니다.")
                row(.secondaryText, title: "보조 글자", usage: "날짜·단위·보충 설명에 사용합니다.")
                row(.pageBackground, title: "화면 배경", usage: "목록이나 카드 뒤의 화면 전체 배경에 사용합니다.")
                row(.surface, title: "카드 배경", usage: "화면 배경 위에 놓이는 카드와 시트에 사용합니다.")
                row(.border, title: "경계선", usage: "카드 외곽과 입력 영역의 테두리에 사용합니다.")
            }
        }
        .navigationTitle("공용 색상표")
    }

    private func row(
        _ role: SoyBeanColor,
        title: String,
        usage: String,
        pastel: (color: SoyBeanColor, usage: String)? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            Text(role.rawValue).font(.caption.monospaced())
            Text(usage).font(.subheadline)

            if role.hex(for: .light) == role.hex(for: .dark) {
                swatch(role, scheme: .light, label: "공통")
            } else {
                swatch(role, scheme: .light, label: "라이트")
                swatch(role, scheme: .dark, label: "다크")
            }

            if let pastel {
                swatch(pastel.color, scheme: .light, label: "파스텔")
                Text(pastel.color.rawValue).font(.caption.monospaced())
                Text(pastel.usage).font(.subheadline)
            }
        }
        .padding(.vertical, 4)
    }

    private func swatch(_ role: SoyBeanColor, scheme: ColorScheme, label: String) -> some View {
        HStack {
            Circle()
                .fill(role.color(for: scheme))
                .overlay(Circle().strokeBorder(Color.secondary.opacity(0.4)))
                .frame(width: Metrics.swatchSize, height: Metrics.swatchSize)
                .accessibilityHidden(true)
            Text(label)
            Text(role.hex(for: scheme)).monospacedDigit()
        }
        .font(.caption)
    }
}
