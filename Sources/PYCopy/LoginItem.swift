import Foundation
import ServiceManagement

/// Launch at login (macOS 13+ via SMAppService).
enum LoginItem {

    static var isAvailable: Bool {
        if #available(macOS 13.0, *) { return true }
        return false
    }

    static var isEnabled: Bool {
        if #available(macOS 13.0, *) {
            return SMAppService.mainApp.status == .enabled
        }
        return false
    }

    static func set(_ on: Bool) {
        if #available(macOS 13.0, *) {
            do {
                if on { try SMAppService.mainApp.register() }
                else  { try SMAppService.mainApp.unregister() }
            } catch {
                NSLog("PY-Copy: login item error: \(error)")
            }
        }
    }
}
