import SoyBean
import SwiftUI
import UIKit

/// 공유 시트와 캘린더 내보내기를 입력값을 바꾸어 실행한다.
struct SystemSheetDemoView: View {
    @StateObject private var calendarManager = CalendarExportManager()
    @State private var shareRequest = ShareRequest()

    var body: some View {
        CommonDemoPage {
            CommonDemoListCard {
                CommonDemoLink("공유 시트", symbol: "square.and.arrow.up") {
                    CommonDemoPage {
                        ShareSection(request: $shareRequest)
                        CommonDemoCodeCard(code: #"ShareSheet(items: shareRequest.items, activities: shareRequest.activities)"#)
                    }
                        .navigationTitle("공유 시트")
                        .shareSheet(
                            isPresented: $shareRequest.isModifierPresented,
                            items: shareRequest.items,
                            activities: shareRequest.activities
                        )
                        .sheet(isPresented: $shareRequest.isDirectPresented) {
                            ShareSheet(items: shareRequest.items, activities: shareRequest.activities)
                        }
                }
                CommonDemoLink("캘린더 내보내기", symbol: "calendar") {
                    CommonDemoPage {
                        CalendarExportSection(manager: calendarManager)
                        CommonDemoCodeCard(code: #"""
                            let event = CalendarExportEvent(title: title, notes: notes, location: location,
                                                            startDate: startDate, endDate: endDate, isAllDay: isAllDay)
                            manager.export(event)
                            """#)
                    }
                        .navigationTitle("캘린더 내보내기")
                        .calendarExport(using: calendarManager)
                }
            }
        }
        .navigationTitle("공유·캘린더")
    }
}

// MARK: - 공유 시트

/// `shareSheet(isPresented:items:activities:)`와 `ShareSheet`를 비교한다.
private struct ShareSection: View {
    @Binding var request: ShareRequest

    var body: some View {
        CommonDemoCard("공유 시트", footer: "사용자 정의 활동은 공유 문구를 클립보드에 복사한다.") {
            CommonTextField("공유할 문구", text: $request.text)
            Toggle("URL 포함", isOn: $request.includesURL)
            Toggle("이미지 포함", isOn: $request.includesImage)
            Toggle("사용자 정의 활동 추가", isOn: $request.includesCustomActivity)
            CommonDemoActions {
                Button("모디파이어로 공유") { request.isModifierPresented = true }
                Button("뷰로 공유") { request.isDirectPresented = true }
            }
        }
    }
}

/// 공유 시트에 전달할 항목과 표시 상태다.
private struct ShareRequest {
    var text = "SoyBean 데모에서 공유합니다."
    var includesURL = true
    var includesImage = false
    var includesCustomActivity = true
    var isModifierPresented = false
    var isDirectPresented = false

    var items: [Any] {
        var items: [Any] = [text]

        if includesURL, let url = URL(string: "https://github.com") { items.append(url) }
        if includesImage, let image = UIImage(systemName: "leaf.fill") { items.append(image) }

        return items
    }

    var activities: [UIActivity]? {
        includesCustomActivity ? [CopyTextActivity()] : nil
    }
}

/// 공유 항목 중 문자열을 클립보드에 복사하는 활동이다.
private final class CopyTextActivity: UIActivity {
    private var text: String?

    override var activityTitle: String? { "문구 복사" }

    override var activityImage: UIImage? { UIImage(systemName: "doc.on.doc") }

    override var activityType: UIActivity.ActivityType? {
        UIActivity.ActivityType("com.example.soybean.demo.copyText")
    }

    override func canPerform(withActivityItems activityItems: [Any]) -> Bool {
        activityItems.contains { $0 is String }
    }

    override func prepare(withActivityItems activityItems: [Any]) {
        text = activityItems.compactMap { $0 as? String }.first
    }

    override func perform() {
        UIPasteboard.general.string = text
        activityDidFinish(true)
    }
}

// MARK: - 캘린더 내보내기

/// `CalendarExportManager`로 Apple 캘린더 편집 화면을 표시한다.
private struct CalendarExportSection: View {
    private enum Metrics {
        static let defaultEventDuration: TimeInterval = 60 * 60
    }

    let manager: CalendarExportManager
    @State private var title = "SoyBean 데모 일정"
    @State private var notes = ""
    @State private var location = ""
    @State private var startDate = Date()
    @State private var endDate = Date().addingTimeInterval(Metrics.defaultEventDuration)
    @State private var isAllDay = false

    var body: some View {
        CommonDemoCard("캘린더 내보내기", footer: "종료가 시작보다 빠르면 시작 1시간 뒤로 보정한다. iOS 17 미만에서는 캘린더 접근 권한을 요청한다.", runButton: .init(title: "캘린더에 추가", isDisabled: title.trimmingCharacters(in: .whitespaces).isEmpty, action: exportEvent)) {
            CommonTextField("제목", text: $title)
            CommonTextField("메모 (선택)", text: $notes)
            CommonTextField("장소 (선택)", text: $location)
            Toggle("종일", isOn: $isAllDay)
            DatePicker("시작", selection: $startDate, displayedComponents: dateComponents)
                .datePickerStyle(.compact)
            DatePicker("종료", selection: $endDate, displayedComponents: dateComponents)
                .datePickerStyle(.compact)

        }
    }

    private func exportEvent() {
        manager.export(event)
    }

    private var dateComponents: DatePickerComponents {
        isAllDay ? [.date] : [.date, .hourAndMinute]
    }

    private var event: CalendarExportEvent {
        CalendarExportEvent(
            title: title,
            notes: notes.isEmpty ? nil : notes,
            location: location.isEmpty ? nil : location,
            startDate: startDate,
            endDate: endDate,
            isAllDay: isAllDay
        )
    }
}
