import Foundation

/// D53 마선생 말투(순한맛·매운맛)를 내 기기끼리 맞춘다 (iPhone 여러 대·Apple Watch).
/// iCloud 키-값 저장소에 말투 한 가지만 둔다 (2026-11-28 사람 결정 "권한 두 가지도 넣어"). 건강 정보·기록은 넣지 않는다.
/// 이 파일은 워치 타깃에도 들어간다 (Foundation만)
final class CoachToneSync {
    static let shared = CoachToneSync()

    private let cloud = NSUbiquitousKeyValueStore.default
    private let defaults = UserDefaults.standard
    private var observers: [NSObjectProtocol] = []

    /// 앱이 시작할 때 한 번. 다른 기기 값이 있으면 받아 오고, 이 기기에서 바꾸면 올린다
    func start() {
        guard observers.isEmpty else { return }
        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification, object: cloud, queue: .main) { [weak self] _ in
            self?.pull()
        })
        observers.append(center.addObserver(forName: UserDefaults.didChangeNotification, object: defaults, queue: .main) { [weak self] _ in
            self?.push()
        })
        cloud.synchronize()
        pull()
        push()
    }

    private func pull() {
        if let value = Self.incoming(remote: cloud.string(forKey: CoachTone.key), local: defaults.string(forKey: CoachTone.key)) {
            defaults.set(value, forKey: CoachTone.key)
        }
    }

    private func push() {
        guard let local = defaults.string(forKey: CoachTone.key), cloud.string(forKey: CoachTone.key) != local else { return }
        cloud.set(local, forKey: CoachTone.key)
    }

    /// 전체 삭제 때: iCloud에 올려 둔 말투와 이 기기 설정을 지운다
    func clear() {
        cloud.removeObject(forKey: CoachTone.key)
        defaults.removeObject(forKey: CoachTone.key)
    }

    /// 다른 기기에서 온 값을 이 기기에 쓸지. 알 수 없는 값이거나 같으면 nil
    static func incoming(remote: String?, local: String?) -> String? {
        guard let remote, CoachTone(rawValue: remote) != nil, remote != local else { return nil }
        return remote
    }
}
