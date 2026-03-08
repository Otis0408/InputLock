import Carbon
import Foundation

struct InputSource: Identifiable, Hashable {
    let id: String
    let localizedName: String
    let tisRef: TISInputSource

    static func == (lhs: InputSource, rhs: InputSource) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

enum InputSourceManager {

    static func currentInputSource() -> InputSource? {
        guard let source = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue() else {
            return nil
        }
        return inputSource(from: source)
    }

    static func availableInputSources() -> [InputSource] {
        guard let cfArray = TISCreateInputSourceList(nil, false)?.takeRetainedValue() else {
            return []
        }
        let sources = cfArray as [AnyObject] as! [TISInputSource]
        return sources.compactMap { source in
            // Filter to selectable keyboard input sources only
            guard let categoryPtr = TISGetInputSourceProperty(source, kTISPropertyInputSourceCategory) else {
                return nil
            }
            let category = Unmanaged<CFString>.fromOpaque(categoryPtr).takeUnretainedValue() as String
            guard category == (kTISCategoryKeyboardInputSource as String) else {
                return nil
            }

            guard let selectablePtr = TISGetInputSourceProperty(source, kTISPropertyInputSourceIsSelectCapable) else {
                return nil
            }
            let selectable = Unmanaged<CFBoolean>.fromOpaque(selectablePtr).takeUnretainedValue()
            guard CFBooleanGetValue(selectable) else {
                return nil
            }

            return inputSource(from: source)
        }
    }

    @discardableResult
    static func select(_ source: InputSource) -> OSStatus {
        return TISSelectInputSource(source.tisRef)
    }

    private static func inputSource(from source: TISInputSource) -> InputSource? {
        guard let idPtr = TISGetInputSourceProperty(source, kTISPropertyInputSourceID) else {
            return nil
        }
        let id = Unmanaged<CFString>.fromOpaque(idPtr).takeUnretainedValue() as String

        guard let namePtr = TISGetInputSourceProperty(source, kTISPropertyLocalizedName) else {
            return nil
        }
        let name = Unmanaged<CFString>.fromOpaque(namePtr).takeUnretainedValue() as String

        return InputSource(id: id, localizedName: name, tisRef: source)
    }
}
