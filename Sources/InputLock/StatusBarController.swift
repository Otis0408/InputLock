import AppKit

final class StatusBarController: NSObject, NSMenuDelegate {
    private let statusItem: NSStatusItem
    private let lockController: LockController

    init(lockController: LockController) {
        self.lockController = lockController
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        super.init()

        if let button = statusItem.button {
            updateIcon(button: button)
        }

        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        lockController.onStateChanged = { [weak self] in
            guard let self, let button = self.statusItem.button else { return }
            self.updateIcon(button: button)
        }
    }

    private func updateIcon(button: NSStatusBarButton) {
        let symbolName = lockController.isLocked ? "keyboard.badge.ellipsis" : "keyboard"
        if let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: "InputLock") {
            image.isTemplate = true
            button.image = image
        }
        button.toolTip = lockController.isLocked ? "输入法已锁定" : "输入法未锁定"
    }

    // MARK: - NSMenuDelegate

    func menuWillOpen(_ menu: NSMenu) {
        menu.removeAllItems()

        // Status info
        let statusText = lockController.isLocked ? "🔒 已锁定" : "🔓 未锁定"
        let statusItem = NSMenuItem(title: "状态: \(statusText)", action: nil, keyEquivalent: "")
        statusItem.isEnabled = false
        menu.addItem(statusItem)

        if let current = InputSourceManager.currentInputSource() {
            let currentItem = NSMenuItem(title: "当前: \(current.localizedName)", action: nil, keyEquivalent: "")
            currentItem.isEnabled = false
            menu.addItem(currentItem)
        }

        menu.addItem(.separator())

        // Lock/Unlock toggle
        let toggleTitle = lockController.isLocked ? "解锁输入法" : "锁定当前输入法"
        let toggleItem = NSMenuItem(title: toggleTitle, action: #selector(toggleLock), keyEquivalent: "l")
        toggleItem.target = self
        menu.addItem(toggleItem)

        menu.addItem(.separator())

        // Input source list
        let headerItem = NSMenuItem(title: "选择并锁定输入法:", action: nil, keyEquivalent: "")
        headerItem.isEnabled = false
        menu.addItem(headerItem)

        let sources = InputSourceManager.availableInputSources()
        for source in sources {
            let item = NSMenuItem(title: source.localizedName, action: #selector(selectInputSource(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = source.id
            if lockController.lockedSource?.id == source.id {
                item.state = .on
            }
            menu.addItem(item)
        }

        menu.addItem(.separator())

        // Quit
        let quitItem = NSMenuItem(title: "退出", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
    }

    // MARK: - Actions

    @objc private func toggleLock() {
        lockController.toggle()
    }

    @objc private func selectInputSource(_ sender: NSMenuItem) {
        guard let sourceId = sender.representedObject as? String else { return }
        let sources = InputSourceManager.availableInputSources()
        if let source = sources.first(where: { $0.id == sourceId }) {
            lockController.lock(to: source)
        }
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
