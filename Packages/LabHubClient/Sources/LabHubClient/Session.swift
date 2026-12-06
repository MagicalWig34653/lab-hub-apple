import Foundation
import Synchronization

/// Hub module a device token is bound to. Raw values are the hub's internal module names (`APP-DMS.md`: the module `dms`
/// is shown as "docs").
public enum HubModule: String, Sendable, CaseIterable {
    case docs = "dms"
    case invoice
}

/// Revocable device token of one module app on one hub (issued by the hub's device login).
public struct DeviceSession: Equatable, Sendable, CustomStringConvertible, CustomDebugStringConvertible {
    public let hub: HubAddress
    public let module: HubModule
    public let token: String

    public init(hub: HubAddress, module: HubModule, token: String) {
        self.hub = hub
        self.module = module
        self.token = token
    }

    // The token never appears in logs or crash reports.
    public var description: String { "DeviceSession(\(module.rawValue) @ \(hub.baseURL.absoluteString), token: <redacted>)" }
    public var debugDescription: String { description }
}

/// Where the device token lives. The apps use the keychain (added with the sign-in in APP-M1); tests and previews use memory.
public protocol TokenStore: Sendable {
    func save(_ session: DeviceSession) throws
    func load(module: HubModule) throws -> DeviceSession?
    func delete(module: HubModule) throws
}

public final class InMemoryTokenStore: TokenStore {
    private let sessions = Mutex<[HubModule: DeviceSession]>([:])

    public init() {}

    public func save(_ session: DeviceSession) throws { sessions.withLock { $0[session.module] = session } }
    public func load(module: HubModule) throws -> DeviceSession? { sessions.withLock { $0[module] } }
    public func delete(module: HubModule) throws { sessions.withLock { $0[module] = nil } }
}

public enum SignInState: Equatable, Sendable {
    case signedOut
    case signedIn(HubAddress)

    /// A store that cannot be read counts as signed out; the user signs in again.
    public init(store: any TokenStore, module: HubModule) {
        if let session = try? store.load(module: module) { self = .signedIn(session.hub) } else { self = .signedOut }
    }
}
