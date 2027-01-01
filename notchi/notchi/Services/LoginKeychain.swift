import Foundation
import Security

/// The older keychain calls Apple deprecated without a replacement, reached through a protocol because
/// calling them directly warns.
nonisolated protocol LoginKeychainCalls {
    /// For the whole app, and the only setting that works: the login keychain ignores `kSecUseAuthenticationUI`.
    static func turnOffPasswordDialogs()
}

nonisolated enum LoginKeychain: LoginKeychainCalls {
    static let calls: any LoginKeychainCalls.Type = LoginKeychain.self

    @available(macOS, deprecated: 10.10)
    static func turnOffPasswordDialogs() {
        SecKeychainSetUserInteractionAllowed(false)
    }
}
