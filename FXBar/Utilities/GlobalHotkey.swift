import Carbon
import Cocoa

/// Manages a global keyboard shortcut (Cmd+Shift+X) using the Carbon API.
/// This approach does NOT require Accessibility permissions.
final class GlobalHotkeyManager {
    static let shared = GlobalHotkeyManager()

    private var hotkeyRef: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?

    /// Callback invoked when the hotkey is pressed
    var onHotkeyPressed: (() -> Void)?

    private init() {}

    deinit {
        unregister()
    }

    /// Register the global hotkey (Cmd+Shift+X)
    func register(handler: @escaping () -> Void) {
        onHotkeyPressed = handler

        // Define the hotkey: Cmd+Shift+X
        // Key code 7 = 'X' on US keyboard layout
        var hotkeyID = EventHotKeyID()
        hotkeyID.signature = OSType(0x4658_4272) // "FXBr" as fourcc
        hotkeyID.id = 1

        // Install event handler
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        let handlerBlock: EventHandlerUPP = { _, event, _ -> OSStatus in
            GlobalHotkeyManager.shared.onHotkeyPressed?()
            return noErr
        }

        InstallEventHandler(
            GetApplicationEventTarget(),
            handlerBlock,
            1,
            &eventType,
            nil,
            &eventHandler
        )

        // Register the hotkey: Cmd+Shift+X
        let modifiers = UInt32(cmdKey | shiftKey)
        RegisterEventHotKey(
            UInt32(kVK_ANSI_X),
            modifiers,
            hotkeyID,
            GetApplicationEventTarget(),
            0,
            &hotkeyRef
        )
    }

    /// Unregister the global hotkey
    func unregister() {
        if let ref = hotkeyRef {
            UnregisterEventHotKey(ref)
            hotkeyRef = nil
        }
        if let handler = eventHandler {
            RemoveEventHandler(handler)
            eventHandler = nil
        }
    }
}
