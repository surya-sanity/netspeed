import Cocoa

final class NetMonitor: NSObject, NSApplicationDelegate {
    private var item: NSStatusItem!
    private var prevIn: UInt64 = 0
    private var prevOut: UInt64 = 0
    private var seeded = false

    func applicationDidFinishLaunching(_ note: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let btn = item.button {
            btn.font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .regular)
            btn.title = "↓ … ↑ …"
        }
        tick()
        Timer.scheduledTimer(timeInterval: 1, target: self,
                             selector: #selector(tick), userInfo: nil, repeats: true)
    }

    private func netBytes() -> (UInt64, UInt64) {
        var inB: UInt64 = 0, outB: UInt64 = 0
        var head: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&head) == 0, head != nil else { return (0, 0) }
        defer { freeifaddrs(head) }
        var p = head
        while let ifa = p {
            defer { p = ifa.pointee.ifa_next }
            guard ifa.pointee.ifa_addr.pointee.sa_family == UInt8(AF_LINK) else { continue }
            let name = String(cString: ifa.pointee.ifa_name)
            guard !name.hasPrefix("lo"),
                  !name.hasPrefix("awdl"),
                  !name.hasPrefix("llw") else { continue }
            guard let raw = ifa.pointee.ifa_data else { continue }
            let d = raw.assumingMemoryBound(to: if_data.self).pointee
            inB  += UInt64(d.ifi_ibytes)
            outB += UInt64(d.ifi_obytes)
        }
        return (inB, outB)
    }

    private func fmt(_ n: UInt64) -> String {
        if n < 1_024     { return "\(n)B/s" }
        if n < 1_048_576 { return "\(n / 1_024)K/s" }
        return String(format: "%.1fM/s", Double(n) / 1_048_576)
    }

    @objc private func tick() {
        let (inB, outB) = netBytes()
        defer { prevIn = inB; prevOut = outB }
        guard seeded else { seeded = true; return }
        let down = inB  >= prevIn  ? inB  - prevIn  : 0
        let up   = outB >= prevOut ? outB - prevOut : 0
        item.button?.title = "↓\(fmt(down)) ↑\(fmt(up))"
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = NetMonitor()
app.delegate = delegate
app.run()
