import Testing
@testable import LabHubClient

@Suite("HubAddress")
struct HubAddressTests {
    @Test("a bare host gets https")
    func bareHostGetsHTTPS() throws {
        let address = try HubAddress("hub.example.org")
        #expect(address.baseURL.absoluteString == "https://hub.example.org")
    }

    @Test("whitespace and trailing slashes are removed")
    func normalises() throws {
        let address = try HubAddress("  https://hub.example.org/  ")
        #expect(address.baseURL.absoluteString == "https://hub.example.org")
    }

    @Test("a path prefix is kept")
    func keepsPathPrefix() throws {
        let address = try HubAddress("https://example.org/hub/")
        #expect(address.baseURL.absoluteString == "https://example.org/hub")
        #expect(address.apiURL("version").absoluteString == "https://example.org/hub/api/version")
    }

    @Test("API URLs hang below /api")
    func apiURL() throws {
        let address = try HubAddress("https://hub.example.org")
        #expect(address.apiURL("v1/auth/device-tokens").absoluteString == "https://hub.example.org/api/v1/auth/device-tokens")
    }

    @Test("plain http is only allowed for local networks", arguments: [
        "http://localhost:8080", "http://127.0.0.1:8080", "http://192.168.1.20:8080", "http://10.0.0.5",
        "http://172.16.4.1", "http://nas.local:8080", "http://[::1]:8080",
    ])
    func httpLocalAllowed(_ input: String) throws {
        _ = try HubAddress(input)
    }

    @Test("plain http to the internet is rejected", arguments: [
        "http://hub.example.org", "http://8.8.8.8", "http://172.32.0.1", "http://192.169.0.1", "http://localhost.example.org",
    ])
    func httpRemoteRejected(_ input: String) {
        #expect(throws: HubAddress.Failure.insecureScheme) { try HubAddress(input) }
    }

    @Test("the message explains how to fix an unencrypted address")
    func insecureAddressMessage() {
        #expect(HubAddress.Failure.insecureScheme.message ==
                "Außerhalb deines Netzwerks ist eine verschlüsselte Adresse nötig. Gib sie wie im Beispiel ein.")
    }

    @Test("the invalid address message points to the existing example")
    func invalidAddressMessage() {
        #expect(HubAddress.Failure.invalid.message ==
                "Das ist keine gültige Hub-Adresse. Gib sie wie im Beispiel ein.")
    }

    @Test("empty input is rejected", arguments: ["", "   ", "\n"])
    func empty(_ input: String) {
        #expect(throws: HubAddress.Failure.empty) { try HubAddress(input) }
    }

    @Test("credentials, query and fragment are rejected", arguments: [
        "https://user:pw@hub.example.org", "https://hub.example.org?a=b", "https://hub.example.org#x",
    ])
    func rejectsExtras(_ input: String) {
        #expect(throws: HubAddress.Failure.invalid) { try HubAddress(input) }
    }

    @Test("other schemes and garbage are rejected", arguments: ["ftp://hub.example.org", "not a url", "https://"])
    func invalid(_ input: String) {
        #expect(throws: (any Error).self) { try HubAddress(input) }
    }
}
