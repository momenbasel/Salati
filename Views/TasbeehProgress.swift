import Foundation
import Observation

@Observable
final class TasbeehProgress {
    private let defaults: UserDefaults
    private var counts: [String: Int]
    private(set) var today: Int
    private(set) var lifetime: Int
    private var lastTap: Date?

    init(defaults: UserDefaults = .standard, now: Date = .now) {
        self.defaults = defaults
        counts = defaults.dictionary(forKey: "tasbeehRounds") as? [String: Int] ?? [:]
        today = defaults.integer(forKey: "tasbeehToday")
        lifetime = defaults.integer(forKey: "tasbeehTotalAllTime")
        lastTap = defaults.object(forKey: "tasbeehLastTap") as? Date
        refreshDay(now: now)
    }

    func count(for preset: String) -> Int {
        counts[preset, default: 0]
    }

    func refreshDay(now: Date = .now) {
        guard let lastTap, !Calendar.current.isDate(lastTap, inSameDayAs: now) else { return }
        today = 0
        defaults.set(today, forKey: "tasbeehToday")
    }

    func increment(_ preset: String, target: Int, now: Date = .now) -> Bool {
        guard target > 0 else { return false }
        refreshDay(now: now)
        let next = count(for: preset) + 1
        let completed = next >= target
        counts[preset] = completed ? 0 : next
        today += 1
        lifetime += 1
        lastTap = now
        defaults.set(counts, forKey: "tasbeehRounds")
        defaults.set(today, forKey: "tasbeehToday")
        defaults.set(lifetime, forKey: "tasbeehTotalAllTime")
        defaults.set(now, forKey: "tasbeehLastTap")
        return completed
    }

    func reset(_ preset: String) {
        counts.removeValue(forKey: preset)
        defaults.set(counts, forKey: "tasbeehRounds")
    }
}
