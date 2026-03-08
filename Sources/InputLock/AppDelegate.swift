import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var lockController: LockController!
    private var statusBarController: StatusBarController!

    func applicationDidFinishLaunching(_ notification: Notification) {
        lockController = LockController()
        statusBarController = StatusBarController(lockController: lockController)
    }
}
