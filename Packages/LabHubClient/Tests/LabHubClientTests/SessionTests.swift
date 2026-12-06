import Foundation
import Testing
@testable import LabHubClient

@Suite("DeviceSession and token store")
struct SessionTests {
    @Test("the in-memory store round-trips a session per module")
    func roundTrip() throws {
        let store = InMemoryTokenStore()
        let address = try HubAddress("https://hub.example.org")
        let session = DeviceSession(hub: address, module: .docs, token: "t0k3n")
        try store.save(session)
        #expect(try store.load(module: .docs) == session)
        #expect(try store.load(module: .invoice) == nil)
    }

    @Test("delete removes the session (sign-out)")
    func delete() throws {
        let store = InMemoryTokenStore()
        let address = try HubAddress("https://hub.example.org")
        try store.save(DeviceSession(hub: address, module: .docs, token: "x"))
        try store.delete(module: .docs)
        #expect(try store.load(module: .docs) == nil)
    }

    @Test("the description never contains the token")
    func tokenNotPrinted() throws {
        let session = DeviceSession(hub: try HubAddress("https://hub.example.org"), module: .docs, token: "SECRET-VALUE")
        #expect(!String(describing: session).contains("SECRET-VALUE"))
        #expect(!String(reflecting: session).contains("SECRET-VALUE"))
    }

    @Test("module identifiers match the hub's internal names")
    func moduleIDs() {
        #expect(HubModule.docs.rawValue == "dms")
        #expect(HubModule.invoice.rawValue == "invoice")
    }

    @Test("sign-in state follows the stored session")
    func state() throws {
        let store = InMemoryTokenStore()
        #expect(SignInState(store: store, module: .docs) == .signedOut)
        let address = try HubAddress("https://hub.example.org")
        try store.save(DeviceSession(hub: address, module: .docs, token: "x"))
        #expect(SignInState(store: store, module: .docs) == .signedIn(address))
    }
}
