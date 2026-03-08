import Foundation
import Carbon

final class LockController {
    private(set) var isLocked = false
    private(set) var lockedSource: InputSource?
    private var isReverting = false

    var onStateChanged: (() -> Void)?

    func lock(to source: InputSource) {
        lockedSource = source
        isLocked = true
        InputSourceManager.select(source)
        startMonitoring()
        onStateChanged?()
    }

    func unlock() {
        isLocked = false
        stopMonitoring()
        onStateChanged?()
    }

    func toggle() {
        if isLocked {
            unlock()
        } else if let current = InputSourceManager.currentInputSource() {
            lock(to: current)
        }
    }

    func setLockedSource(_ source: InputSource) {
        InputSourceManager.select(source)
        lockedSource = source
        if isLocked {
            // Already monitoring, just update the target
        }
        onStateChanged?()
    }

    // MARK: - Notification monitoring

    private func startMonitoring() {
        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(inputSourceChanged),
            name: NSNotification.Name(kTISNotifySelectedKeyboardInputSourceChanged as String),
            object: nil
        )
    }

    private func stopMonitoring() {
        DistributedNotificationCenter.default().removeObserver(self)
    }

    @objc private func inputSourceChanged(_ notification: Notification) {
        guard isLocked, !isReverting, let target = lockedSource else { return }

        guard let current = InputSourceManager.currentInputSource(), current.id != target.id else {
            return
        }

        isReverting = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            InputSourceManager.select(target)
            self?.isReverting = false
        }
    }

    deinit {
        stopMonitoring()
    }
}
