import Foundation

/// Address of a Lab Hub, validated once so the rest of the app can trust it.
/// Plain `http` is accepted only for local networks (loopback, private ranges, `*.local`), mirroring the apps'
/// App Transport Security exception for local networking.
public struct HubAddress: Hashable, Sendable {
    public enum Failure: Error, Equatable, Sendable {
        case empty
        case invalid
        case insecureScheme

        /// Text for the user (German UI).
        public var message: String {
            switch self {
            case .empty: "Bitte die Adresse deines Hubs eingeben."
            case .invalid: "Das ist keine gültige Hub-Adresse. Beispiel: hub.beispiel.de"
            case .insecureScheme: "Außerhalb deines Netzwerks ist eine verschlüsselte Adresse nötig. Gib sie wie im Beispiel ein: hub.beispiel.de."
            }
        }
    }

    /// Normalised base URL without trailing slash, e.g. `https://hub.example.org` or `https://example.org/hub`.
    public let baseURL: URL

    public init(_ input: String) throws {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw Failure.empty }
        let text = trimmed.contains("://") ? trimmed : "https://" + trimmed
        guard !text.contains(where: \.isWhitespace),
              var parts = URLComponents(string: text),
              let scheme = parts.scheme?.lowercased(), scheme == "https" || scheme == "http",
              let host = parts.host?.lowercased(), !host.isEmpty,
              parts.user == nil, parts.password == nil, parts.query == nil, parts.fragment == nil
        else { throw Failure.invalid }
        if scheme == "http", !Self.isLocal(host: host) { throw Failure.insecureScheme }
        var path = parts.path
        while path.hasSuffix("/") { path.removeLast() }
        parts.scheme = scheme
        parts.host = host
        parts.path = path
        guard let url = parts.url else { throw Failure.invalid }
        baseURL = url
    }

    /// URL below `/api`, e.g. `apiURL("v1/auth/device-tokens")`.
    public func apiURL(_ path: String) -> URL {
        baseURL.appending(path: "api").appending(path: path)
    }

    static func isLocal(host: String) -> Bool {
        if host == "localhost" || host == "::1" || host == "[::1]" || host.hasSuffix(".local") { return true }
        let octets = host.split(separator: ".", omittingEmptySubsequences: false).compactMap { UInt8($0) }
        guard octets.count == 4, host.split(separator: ".").count == 4 else { return false }
        switch (octets[0], octets[1]) {
        case (127, _), (10, _), (192, 168), (169, 254): return true
        case (172, 16...31): return true
        default: return false
        }
    }
}
