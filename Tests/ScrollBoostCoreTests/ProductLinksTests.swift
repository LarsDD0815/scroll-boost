import Testing
@testable import ScrollBoostCore

@Suite struct ProductLinksTests {
    @Test func acceptsHttpsAndMail() {
        let links = ProductLinks(info: ["SBDonateURL": "https://buymeacoffee.com/example",
                                        "SBSupportURL": "mailto:support@example.com"])
        #expect(links.donate?.host == "buymeacoffee.com")
        #expect(links.support?.scheme == "mailto")
        #expect(links.website == nil)
    }

    @Test(arguments: ["", "   ", "buymeacoffee.com/example", "http://example.com", "file:///etc/hosts"])
    func rejectsEmptyOrUnsafeAddresses(text: String) {
        #expect(ProductLinks(info: ["SBDonateURL": text]).donate == nil)
    }
}
