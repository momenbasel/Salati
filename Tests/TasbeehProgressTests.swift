#if os(macOS)
import Foundation

@main
struct TasbeehProgressTests {
    static func main() throws {
        let suite = "Salati.Tasbeeh.tests.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else { throw CocoaError(.fileWriteUnknown) }
        defer { defaults.removePersistentDomain(forName: suite) }
        let day = Calendar.current.startOfDay(for: .now)
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: day)!
        defaults.set(66, forKey: "tasbeehTotalAllTime")

        let first = TasbeehProgress(defaults: defaults, now: day)
        precondition(first.lifetime == 66 && first.today == 0)
        precondition(!first.increment("A", target: 2, now: day))
        precondition(!first.increment("B", target: 3, now: day))
        precondition(first.today == 2 && first.lifetime == 68)

        let restored = TasbeehProgress(defaults: defaults, now: day)
        precondition(restored.count(for: "A") == 1 && restored.count(for: "B") == 1)
        precondition(restored.today == 2 && restored.lifetime == 68)
        precondition(restored.increment("A", target: 2, now: day))
        precondition(restored.count(for: "A") == 0 && restored.count(for: "B") == 1)
        precondition(restored.today == 3 && restored.lifetime == 69)
        restored.refreshDay(now: tomorrow)
        precondition(restored.today == 0 && restored.lifetime == 69)
        precondition(!restored.increment("B", target: 3, now: tomorrow))
        precondition(restored.count(for: "B") == 2 && restored.today == 1)
        restored.reset("B")

        let final = TasbeehProgress(defaults: defaults, now: tomorrow)
        precondition(final.count(for: "B") == 0 && final.today == 1 && final.lifetime == 70)
        precondition(!final.increment("B", target: 0, now: tomorrow))
        precondition(final.today == 1 && final.lifetime == 70)
        print("Tasbeeh progress checks passed")
    }
}
#endif
