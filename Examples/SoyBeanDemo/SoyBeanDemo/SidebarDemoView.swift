import SoyBean
import SwiftUI

/// `sidebar(isPresented:)`의 가장자리와 스와이프 옵션을 고른 뒤 전체 화면에서 사이드바를 확인한다.
struct SidebarDemoView: View {
    @State private var edge = HorizontalEdge.leading
    @State private var allowsContentDrag = true
    @State private var showsSidebarScreen = false

    var body: some View {
        CommonDemoPage {
            CommonDemoCard(
                "사이드바 옵션",
                footer: "닫힌 상태에서는 사이드바가 붙은 가장자리 24pt에서 시작한 스와이프만 사이드바를 엽니다."
            ) {
                Picker("가장자리", selection: $edge) {
                    Text("왼쪽").tag(HorizontalEdge.leading)
                    Text("오른쪽").tag(HorizontalEdge.trailing)
                }
                .demoPickerStyle()

                Toggle("화면 스와이프로 여닫기", isOn: $allowsContentDrag)

                Button {
                    showsSidebarScreen = true
                } label: {
                    Label("사이드바 화면 열기", systemImage: edge == .leading ? "sidebar.left" : "sidebar.right")
                }
                .demoGlassAction()
            }
        }
        .navigationTitle("사이드바")
        .fullScreenCover(isPresented: $showsSidebarScreen) {
            SidebarDemoScreen(edge: edge, allowsContentDrag: allowsContentDrag)
        }
    }
}

/// 내비게이션 막대까지 함께 밀려나도록 `NavigationView` 바깥에 사이드바를 적용한 화면.
private struct SidebarDemoScreen: View {
    private static let chipTitles = (1...12).map { "견본 \($0)" }

    @Environment(\.dismiss) private var dismiss
    let edge: HorizontalEdge
    let allowsContentDrag: Bool

    @State private var isPresented = false
    @State private var isRevealed = false
    @State private var selectedItem = 1

    var body: some View {
        NavigationView {
            CommonDemoPage {
                CommonDemoCard("상태") {
                    LabeledValueRow(title: "열림", value: isPresented ? "예" : "아니요")
                    LabeledValueRow(title: "드러남 (onRevealChange)", value: isRevealed ? "예" : "아니요")
                    LabeledValueRow(title: "선택한 항목", value: "항목 \(selectedItem)")
                }

                CommonDemoCard(
                    "스와이프 제외 영역",
                    footer: "이 줄에서 시작한 가로 드래그는 사이드바 대신 가로 스크롤로 동작합니다."
                ) {
                    chipRow
                        .sidebarDragExcluded()
                }
            }
            .navigationTitle("사이드바 화면")
            .toolbar {
                ToolbarItem(placement: edge == .leading ? .navigationBarLeading : .navigationBarTrailing) {
                    Button {
                        isPresented.toggle()
                    } label: {
                        Label("사이드바", systemImage: edge == .leading ? "sidebar.left" : "sidebar.right")
                    }
                }
                ToolbarItem(placement: edge == .leading ? .navigationBarTrailing : .navigationBarLeading) {
                    Button("닫기") { dismiss() }
                }
            }
        }
        .navigationViewStyle(.stack)
        .sidebar(
            isPresented: $isPresented,
            edge: edge,
            allowsContentDrag: allowsContentDrag,
            background: Color(uiColor: .systemBackground),
            onRevealChange: { isRevealed = $0 }
        ) {
            sidebarContent
        }
    }

    private var chipRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Self.chipTitles, id: \.self) { title in
                    Text(title)
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color(uiColor: .tertiarySystemFill), in: Capsule())
                }
            }
        }
    }

    private var sidebarContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("사이드바")
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
                .padding(16)

            List(1...30, id: \.self) { item in
                Button {
                    selectedItem = item
                    isPresented = false
                } label: {
                    HStack {
                        Text("항목 \(item)")
                        Spacer()
                        if item == selectedItem {
                            Image(systemName: "checkmark")
                                .accessibilityLabel("선택됨")
                        }
                    }
                }
                .foregroundColor(.primary)
            }
            .listStyle(.plain)
            .sidebarScrollAxisLocked()
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color(uiColor: .systemBackground))
    }
}
