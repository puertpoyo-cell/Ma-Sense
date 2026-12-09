import SwiftData
import SwiftUI
import UserNotifications
import WatchKit

/// D50 Apple Watch 앱 (0.7, 2026-11-09 사람 결정 "워치 앱도 같이 진행, iCloud 기반, 가벼운 알림 및 마선생 대화").
/// iPhone과 같은 iCloud(CloudKit 비공개 DB)로 처방·투약·컨디션만 주고받는다. 건강 앱 데이터는 다루지 않는다 (D49).
/// 알림은 iPhone이 보낸 것이 워치에 그대로 오고, 워치에서 누르면 이 앱이 투약 기록으로 연다.
@main
struct MasenseWatchApp: App {
    @WKApplicationDelegateAdaptor private var delegate: WatchAppDelegate
    private let container = WatchStore.shared

    var body: some Scene {
        WindowGroup {
            WatchRootView()
        }
        .modelContainer(container)
    }
}

/// 워치 저장소: 처방·투약·컨디션·쉬는 기간(D54)만, iPhone과 같은 iCloud 컨테이너. 실패하면 이 워치에만
enum WatchStore {
    static let models: [any PersistentModel.Type] = [Prescription.self, Dose.self, ConditionCheck.self, TreatmentPause.self]
    /// 앱 화면과 백그라운드 새로 고침(D52)이 같은 저장소를 쓴다
    static let shared = make()

    static func make() -> ModelContainer {
        #if DEBUG
        // 스토어 스크린샷: iCloud를 열지 않고 예시 데이터로 (WatchSampleData)
        if WatchScreenshotRoute.seedsSampleData, let sample = WatchSampleData.container(models: models) { return sample }
        #endif
        let schema = Schema(models)
        let cloud = ModelConfiguration("MasenseWatch", schema: schema, cloudKitDatabase: .private(AppConfig.cloudKitContainer))
        if let container = try? ModelContainer(for: schema, configurations: cloud) { return container }
        let local = ModelConfiguration("MasenseWatchLocal", schema: schema, cloudKitDatabase: .none)
        if let container = try? ModelContainer(for: schema, configurations: local) { return container }
        do {
            return try ModelContainer(for: schema, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        } catch {
            fatalError("워치 저장소를 열 수 없습니다: \(error)")
        }
    }
}

/// 첫 화면에서 미는 화면. 한 번에 하나라 `navigationDestination(item:)` 하나로 받는다
/// (같은 화면에 `isPresented` 목적지를 여러 개 두었을 때 시뮬레이터에서 마지막 것만 열렸다. 알림의 "투약 기록"도 같은 길이었다)
enum WatchDestination: Hashable {
    case doseLog
    /// D51 컨디션 알림에서
    case condition
    /// 스토어 스크린샷 `-route watch.coach` (DEBUG)
    case coach
}

/// 알림에서 들어온 곳
@Observable
final class WatchRouter {
    static let shared = WatchRouter()
    var destination: WatchDestination?

    #if DEBUG
    /// 스토어 스크린샷 `-route watch.*`: 첫 화면이 그려진 뒤 그 화면으로 민다
    @MainActor func applyScreenshotRoute() async {
        guard let route = WatchScreenshotRoute.current, route != .root else { return }
        try? await Task.sleep(for: .seconds(1))
        switch route {
        case .doseLog: destination = .doseLog
        case .condition: destination = .condition
        case .coach: destination = .coach
        case .root: break
        }
    }
    #endif
}

final class WatchAppDelegate: NSObject, WKApplicationDelegate, UNUserNotificationCenterDelegate {
    func applicationDidFinishLaunching() {
        UNUserNotificationCenter.current().delegate = self
        WatchComplicationRefresh.scheduleNext()
        CoachToneSync.shared.start()
    }

    /// D52 워치 앱을 열지 않아도 시계 화면의 "다음 투약"이 맞게: 시스템이 깨워 줄 때 iCloud로 들어온 기록으로 요약을 다시 쓴다
    func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
        for task in backgroundTasks {
            guard task is WKApplicationRefreshBackgroundTask else {
                task.setTaskCompletedWithSnapshot(false)
                continue
            }
            Task { @MainActor in
                await WatchComplicationRefresh.run()
                WatchComplicationRefresh.scheduleNext()
                task.setTaskCompletedWithSnapshot(false)
            }
        }
    }

    /// 워치에 떠 있는 동안 온 알림도 짧게 보인다
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    /// 투약 알림(본문·"기록하기")을 누르면 투약 기록으로
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        let category = response.notification.request.content.categoryIdentifier
        let action = response.actionIdentifier == UNNotificationDefaultActionIdentifier ? NotificationActions.defaultAction : response.actionIdentifier
        switch NotificationActions.response(action: action, category: category) {
        case .open(.logDose)?:
            await MainActor.run { WatchRouter.shared.destination = .doseLog }
        case .open(.conditionCheck)?:
            await MainActor.run { WatchRouter.shared.destination = .condition }
        default:
            break
        }
    }
}
