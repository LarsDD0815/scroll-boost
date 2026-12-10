// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import Foundation

/// External product links, configured in `Info.plist`. Empty or invalid
/// entries count as "not set up yet".
public struct ProductLinks: Equatable, Sendable {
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
        support = url("SBSupportURL")
        website = url("SBWebsiteURL")
    }
}
