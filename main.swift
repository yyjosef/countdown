// Countdown: a small floating countdown. Rebuild and install with ./build.sh
import AppKit

final class CardView: NSVisualEffectView {
    override var mouseDownCanMoveWindow: Bool { true }
    // Treat the whole card as one draggable, right-clickable surface.
    override func hitTest(_ point: NSPoint) -> NSView? { frame.contains(point) ? self : nil }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    let defaults = UserDefaults.standard
    var panel: NSPanel!
    let title = NSTextField(labelWithString: "")
    let clock = NSTextField(labelWithString: "")
    let sub = NSTextField(labelWithString: "")
    let topItem = NSMenuItem(title: "Keep on Top", action: #selector(toggleTop), keyEquivalent: "")
    var target = Date()
    var label = "Leave the office"
    var alarmed = false

    func next(hour: Int, minute: Int) -> Date {
        Calendar.current.nextDate(after: Date(), matching: DateComponents(hour: hour, minute: minute, second: 0),
                                  matchingPolicy: .nextTime)!
    }

    func applicationDidFinishLaunching(_ n: Notification) {
        defaults.register(defaults: ["hour": 18, "minute": 0, "label": "Leave the office", "onTop": true])
        label = defaults.string(forKey: "label")!
        target = next(hour: defaults.integer(forKey: "hour"), minute: defaults.integer(forKey: "minute"))
        // Optional: --in <seconds> starts a one-off countdown without saving it.
        let args = CommandLine.arguments
        if let i = args.firstIndex(of: "--in"), i + 1 < args.count, let s = Double(args[i + 1]) {
            target = Date().addingTimeInterval(s)
        }
        buildPanel()
        tick()
        let t = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
    }

    func buildPanel() {
        let size = NSSize(width: 230, height: 112)
        panel = NSPanel(contentRect: NSRect(origin: .zero, size: size),
                        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.isMovableByWindowBackground = true

        let card = CardView(frame: NSRect(origin: .zero, size: size))
        card.material = .hudWindow
        card.state = .active
        card.wantsLayer = true
        card.layer?.cornerRadius = 18
        card.layer?.masksToBounds = true

        title.font = .systemFont(ofSize: 13, weight: .medium)
        title.textColor = .secondaryLabelColor
        title.lineBreakMode = .byTruncatingTail
        clock.font = .monospacedDigitSystemFont(ofSize: 42, weight: .semibold)
        sub.font = .systemFont(ofSize: 12)
        sub.textColor = .secondaryLabelColor
        let stack = NSStackView(views: [title, clock, sub])
        stack.orientation = .vertical
        stack.spacing = 1
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            title.widthAnchor.constraint(lessThanOrEqualToConstant: size.width - 28),
        ])

        let menu = NSMenu()
        menu.addItem(withTitle: "Set Countdown…", action: #selector(edit), keyEquivalent: "").target = self
        topItem.target = self
        menu.addItem(topItem)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Countdown", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "")
        card.menu = menu
        panel.contentView = card

        if let v = NSScreen.main?.visibleFrame {
            // Default spot: bottom right corner of the screen.
            panel.setFrameOrigin(NSPoint(x: v.maxX - size.width - 20, y: v.minY + 20))
        }
        panel.setFrameUsingName("CountdownPanel")
        panel.setFrameAutosaveName("CountdownPanel")
        applyLevel()
        panel.orderFrontRegardless()
    }

    func applyLevel() {
        let on = defaults.bool(forKey: "onTop")
        panel.level = on ? .floating : .normal
        // On top: show on every desktop and over full screen apps.
        // Off: act like a normal window that stays on one desktop.
        panel.collectionBehavior = on ? [.canJoinAllSpaces, .fullScreenAuxiliary] : [.managed]
        topItem.state = on ? .on : .off
    }

    @objc func toggleTop() {
        let on = !defaults.bool(forKey: "onTop")
        defaults.set(on, forKey: "onTop")
        applyLevel()
        // Go behind the other windows right away, not only after switching apps.
        if !on { panel.orderBack(nil) }
    }

    func tick() {
        let left = Int(target.timeIntervalSinceNow.rounded(.up))
        title.stringValue = label
        let s = abs(left)
        let hms = String(format: "%d:%02d:%02d", s / 3600, s / 60 % 60, s % 60)
        let at = DateFormatter.localizedString(from: target, dateStyle: .none, timeStyle: .short)
        if left > 0 {
            clock.stringValue = hms
            clock.textColor = left <= 300 ? .systemRed : left <= 900 ? .systemOrange : .labelColor
            sub.stringValue = "until \(at)"
        } else {
            clock.stringValue = "Time’s up"
            clock.textColor = .systemRed
            sub.stringValue = "\(at) was \(hms) ago"
            if !alarmed {
                alarmed = true
                panel.orderFrontRegardless()
                for i in 0..<3 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 1.5) {
                        (NSSound(named: "Glass")?.copy() as? NSSound)?.play()
                    }
                }
            }
        }
    }

    @objc func edit() {
        let name = NSTextField(string: label)
        name.frame = NSRect(x: 0, y: 34, width: 220, height: 24)
        let picker = NSDatePicker(frame: NSRect(x: 0, y: 0, width: 110, height: 26))
        picker.datePickerElements = .hourMinute
        picker.datePickerStyle = .textFieldAndStepper
        picker.dateValue = target
        let box = NSView(frame: NSRect(x: 0, y: 0, width: 220, height: 60))
        box.addSubview(name)
        box.addSubview(picker)
        let alert = NSAlert()
        alert.messageText = "Set Countdown"
        alert.informativeText = "If the time has already passed today, it counts down to tomorrow."
        alert.accessoryView = box
        alert.addButton(withTitle: "Start")
        alert.addButton(withTitle: "Cancel")
        NSApp.activate(ignoringOtherApps: true)
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        let c = Calendar.current.dateComponents([.hour, .minute], from: picker.dateValue)
        label = name.stringValue
        target = next(hour: c.hour!, minute: c.minute!)
        alarmed = false
        defaults.set(label, forKey: "label")
        defaults.set(c.hour!, forKey: "hour")
        defaults.set(c.minute!, forKey: "minute")
        tick()
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
