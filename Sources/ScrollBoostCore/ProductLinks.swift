import Foundation

/// Externe Adressen des Produkts. Sie stehen in der `Info.plist`; leere oder
/// ungültige Einträge gelten als „noch nicht eingerichtet“.
public struct ProductLinks: Equatable, Sendable {
    public var donate: URL?
    public var support: URL?
    public var website: URL?

    public init(info: [String: Any]) {
        func url(_ key: String) -> URL? {
            guard let text = info[key] as? String,
                  let url = URL(string: text.trimmingCharacters(in: .whitespaces)),
                  let scheme = url.scheme?.lowercased(),
                  scheme == "https" && url.host != nil || scheme == "mailto"
            else { return nil }
            return url
        }
        donate = url("SBDonateURL")
        support = url("SBSupportURL")
        website = url("SBWebsiteURL")
    }
}
