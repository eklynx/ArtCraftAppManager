import Foundation

/// Limits how often progress reaches the UI (REQ-INS-18). Forwards at most one value per `interval`,
/// but always forwards the first value and any value >= 1.0, so start and finish are never dropped.
/// Safe to call from any thread.
final class ProgressThrottle: @unchecked Sendable {
    private let interval: TimeInterval
    private let deliver: @Sendable (Double) -> Void
    private let lock = NSLock()
    private var lastDelivery: Date?
    private let now: () -> Date

    init(interval: TimeInterval = 0.1, now: @escaping () -> Date = Date.init, deliver: @escaping @Sendable (Double) -> Void) {
        self.interval = interval
        self.now = now
        self.deliver = deliver
    }

    func callAsFunction(_ value: Double) {
        lock.lock()
        let time = now()
        let due = lastDelivery.map { time.timeIntervalSince($0) >= interval } ?? true
        let send = due || value >= 1.0
        if send { lastDelivery = time }
        lock.unlock()
        if send { deliver(value) }
    }
}
