// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import Testing
@testable import ScrollBoostCore

@Suite struct ProductLinksTests {
    @Test func acceptsHttpsAndMail() {
        let links = ProductLinks(info: ["SBWebsiteURL": "https://github.com/example/app",
                                        "SBSupportURL": "mailto:support@example.com"])
        #expect(links.website?.host == "github.com")
        #expect(links.support?.scheme == "mailto")
    }

    @Test(arguments: ["", "   ", "github.com/example", "http://example.com", "file:///etc/hosts"])
    func rejectsEmptyOrUnsafeAddresses(text: String) {
        #expect(ProductLinks(info: ["SBWebsiteURL": text]).website == nil)
    }
}
