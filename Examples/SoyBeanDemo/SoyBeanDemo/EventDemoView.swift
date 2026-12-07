import Combine
import OSLog
import SoyBean
import SwiftUI

/// 이벤트 제한, Combine 구독, 키보드 및 로그 출력을 테스트한다.
struct EventDemoView: View {
    private enum Example: String, CaseIterable {
        case limiter = "연속 탭"
        case stream = "Combine"
        case console = "로그"
    }

    @State private var example = Example.limiter
    @StateObject private var stream = DemoStream()
    @State private var limiter = EventLimiter()
    @State private var attempts = 0
    @State private var executions = 0
    @State private var delay = 1.0
    @State private var isDebounced = true
    @State private var message = "테스트 이벤트"
    @State private var keyboardHeight: CGFloat = 0
    @State private var animation = ""
    @State private var logLevel = "info"
    @State private var category = "Demo"
    @State private var customLevel = "notice"
    @State private var logResult: DemoResult?

    private let customLevels: [String: OSLogType] = [
        "debug": .debug, "info": .info, "notice": .default, "error": .error, "fault": .fault
    ]

    var body: some View {
        CommonDemoPage {
            Picker("이벤트 예제", selection: $example) {
                ForEach(Example.allCases, id: \.self) { example in
                    Text(example.rawValue).tag(example)
                }
            }
            .demoPickerStyle()

            switch example {
            case .limiter:
                limiterCard
                CommonDemoCodeCard(code: #"""
                    limiter.execute(type: isDebounced ? .debounce : .throttle, duration: delay) {
                        await MainActor.run { executions += 1 }
                    }
                    """#)
            case .stream:
                streamCard
                CommonDemoCodeCard(code: #"""
                    subject.main.sink(with: self) { owner, value in
                        print(value)
                    }.store(in: &cancellables)
                    """#)
            case .console:
                consoleCard
                CommonDemoCodeCard(code: #"""
                    Log.info(message)
                    Log.debug(message)
                    Log.error(message)
                    """#)
            }
        }
        .navigationTitle("이벤트와 로그")
        .onReceive(Publishers.keyboardHeightPublisher) { keyboardHeight = $0 }
        .onReceive(Publishers.keyboardInfoPublisher) { info in
            animation = "\(info.duration)초 (곡선: \(info.curve.rawValue >> 16))"
        }
        .onDisappear { Task { await limiter.cancel() } }
    }

    private var limiterCard: some View {
        CommonDemoCard("연속 탭 제한", footer: "debounce는 연속 입력의 마지막 탭을, throttle은 첫 탭을 실행합니다.", runButton: .init(title: "이벤트 보내기", action: sendEvent)) {
            Picker("방식", selection: $isDebounced) {
                Text("debounce").tag(true)
                Text("throttle").tag(false)
            }
            .demoPickerStyle()
            .onChange(of: isDebounced) { _ in
                let previous = limiter
                limiter = EventLimiter()
                attempts = 0
                executions = 0
                Task { await previous.cancel() }
            }
            Stepper("간격 · \(delay, specifier: "%.1f")초", value: $delay, in: 0.5...5, step: 0.5)
            CommonDemoActions {
                Button("대기 취소") { Task { await limiter.cancel() } }
            }
            CommonDemoResultRow(result: DemoResult("탭", "\(attempts)회"))
            CommonDemoResultRow(result: DemoResult("실행", "\(executions)회"))
        }
    }

    private func sendEvent() {
        attempts += 1
        let current = limiter
        current.execute(type: isDebounced ? .debounce : .throttle, duration: delay) {
            await MainActor.run {
                if current === limiter { executions += 1 }
            }
        }
    }

    private var streamCard: some View {
        CommonDemoCard("Combine과 키보드") {
            CommonTextField("보낼 메시지", text: $message)
            CommonDemoResultRow(result: DemoResult("키보드 높이", "\(Int(keyboardHeight))pt"))
            if !animation.isEmpty {
                CommonDemoResultRow(result: DemoResult("애니메이션", animation))
            }
            CommonDemoActions {
                // 구독 전에는 발행해도 수신되지 않으므로 구독 시작을 먼저 노출한다.
                if stream.isSubscribed {
                    Button("메시지 발행") { stream.subject.send(message) }
                    Menu("구독 관리") {
                        Button("발행 완료") { stream.subject.send(completion: .finished) }
                        Button("구독 취소") { stream.stop() }
                    }
                } else {
                    Button("구독 시작") { stream.subscribe() }
                }
            }
            CommonDemoResultRow(result: stream.last)
        }
    }

    private var consoleCard: some View {
        CommonDemoCard("디버그 콘솔", runButton: .init(title: "입력한 메시지 기록", action: recordMessage)) {
            CommonTextField("기록할 메시지", text: $message)
            Picker("로그 수준", selection: $logLevel) {
                ForEach(["info", "error", "debug", "custom"], id: \.self) { Text($0) }
            }
            .demoPickerStyle()
            if logLevel == "custom" {
                CommonTextField("카테고리", text: $category)
                Picker("사용자 정의 수준", selection: $customLevel) {
                    ForEach(["debug", "info", "notice", "error", "fault"], id: \.self) { Text($0) }
                }
                .pickerStyle(.menu)
            }
            if let logResult { CommonDemoResultRow(result: logResult) }
        }
    }

    private func recordMessage() {
        switch logLevel {
        case "info": Log.info(message)
        case "error": Log.error(message)
        case "debug": Log.debug(message)
        default: Log.custom(category: category, level: customLevels[customLevel] ?? .default, message)
        }
        logResult = DemoResult("\(logLevel) 호출", message)
    }
}

/// 화면에 표시할 이벤트를 약한 참조 구독으로 수신한다.
private final class DemoStream: ObservableObject, CancellableBag {
    var cancellables = Set<AnyCancellable>()
    private(set) var subject = PassthroughSubject<String, Never>()
    @Published private(set) var last = DemoResult(nil, "구독 대기")
    @Published private(set) var isSubscribed = false

    func subscribe() {
        cancellables.removeAll()
        subject = PassthroughSubject()
        isSubscribed = true
        Just("구독 시작").sink(with: self) { $0.last = DemoResult(nil, $1) }.store(in: &cancellables)
        subject.main.sink(with: self) { owner, _ in
            owner.last = DemoResult(nil, "발행 완료")
            owner.isSubscribed = false
        } receiveValue: { owner, value in
            owner.last = DemoResult("수신", value)
        }
        .store(in: &cancellables)
    }

    func stop() {
        cancellables.removeAll()
        isSubscribed = false
        last = DemoResult(nil, "구독 취소")
    }
}
