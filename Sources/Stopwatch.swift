import AppKit

// MARK: - Stopwatch

final class Stopwatch {
    private(set) var running = false
    private var startAt = Date()
    private var acc: TimeInterval = 0
    private(set) var lapAt: TimeInterval = 0
    private(set) var laps: [TimeInterval] = []
    private let d = UserDefaults.standard

    var elapsed: TimeInterval { acc + (running ? Date().timeIntervalSince(startAt) : 0) }
    var current: TimeInterval { elapsed - lapAt }

    init() {
        running = d.bool(forKey: "running")
        startAt = Date(timeIntervalSince1970: d.double(forKey: "startAt"))
        acc = d.double(forKey: "acc")
        lapAt = d.double(forKey: "lapAt")
        laps = (d.array(forKey: "laps") as? [Double]) ?? []
    }

    private func save() {
        d.set(running, forKey: "running")
        d.set(startAt.timeIntervalSince1970, forKey: "startAt")
        d.set(acc, forKey: "acc")
        d.set(lapAt, forKey: "lapAt")
        d.set(laps, forKey: "laps")
    }

    private func start() { if !running { startAt = Date(); running = true } }

    func toggle() {
        if running { acc = elapsed; running = false } else { start() }
        save()
    }

    /// Records the running lap (if at least a second long) and starts the next one.
    func lap() {
        let e = elapsed
        if e - lapAt >= 1 { laps.append(e - lapAt); lapAt = e }
        start()
        save()
    }

    func reset() {
        running = false; acc = 0; lapAt = 0; laps = []
        save()
    }
}

func fmt(_ t: TimeInterval) -> String {
    let s = max(0, Int(t)), h = s / 3600, m = s / 60 % 60, r = s % 60
    return h > 0 ? String(format: "%d:%02d:%02d", h, m, r) : String(format: "%d:%02d", m, r)
}
