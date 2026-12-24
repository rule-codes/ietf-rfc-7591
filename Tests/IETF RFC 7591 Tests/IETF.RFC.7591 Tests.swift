import IETF_RFC_7591
import Testing

@Suite
struct `IETF.RFC.7591 Tests` {
    static func uri(_ string: String) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        try IETF.RFC.`3986`.URI(string)
    }

    static let response = #"""
        {"client_id":"s6BhdRkqt3","client_secret":"cf136dc3c1fc93f31185e5885805d","client_id_issued_at":2893256800,"client_secret_expires_at":2893276800,"redirect_uris":["https://client.example.org/callback","https://client.example.org/callback2"],"grant_types":["authorization_code","refresh_token"],"client_name":"My Example Client","token_endpoint_auth_method":"client_secret_basic","logo_uri":"https://client.example.org/logo.png","jwks_uri":"https://client.example.org/my_public_keys.jwks","example_extension_parameter":"example_value"}
        """#
}

extension `IETF.RFC.7591 Tests` {
    @Test
    func `3.2.1 the example response reads`() throws {
        let information = try IETF.RFC.`7591`.Information(decoding: Array(Self.response.utf8))
        #expect(information.identifier.description == "s6BhdRkqt3")
        #expect(information.secret?.value == "cf136dc3c1fc93f31185e5885805d")
        #expect(information.secret?.expiry?.seconds == 2_893_276_800)
        #expect(information.issued?.seconds == 2_893_256_800)
        #expect(information.metadata.redirects.count == 2)
        #expect(information.metadata.effective.grants == ["authorization_code", "refresh_token"])
        #expect(information.metadata.name == "My Example Client")
    }

    @Test
    func `3.2.1 a secret that never expires has expiry zero`() throws {
        let information = IETF.RFC.`7591`.Information(
            identifier: try .init("c"),
            secret: .init("s", expiry: nil),
            metadata: .init(redirects: [try Self.uri("https://client.example.org/callback")])
        )
        let read = try IETF.RFC.`7591`.Information(decoding: information.encoded())
        #expect(read == information)
        #expect(read.secret?.expiry == nil)
    }

    @Test
    func `3.2.1 a secret without its expiry is refused`() {
        #expect(throws: IETF.RFC.`7591`.Error.missingParameter("client_secret_expires_at")) {
            try IETF.RFC.`7591`.Information(decoding: Array(#"{"client_id":"c","client_secret":"s"}"#.utf8))
        }
    }

    @Test
    func `2 omitted values take the RFC's defaults`() {
        let metadata = IETF.RFC.`7591`.Metadata()
        #expect(metadata.effective.authMethod == "client_secret_basic")
        #expect(metadata.effective.grants == ["authorization_code"])
        #expect(metadata.effective.responses == ["code"])
    }

    @Test
    func `3.1 a registration request reads back to an equal value`() throws {
        let metadata = IETF.RFC.`7591`.Metadata(
            redirects: [try Self.uri("https://client.example.org/callback")],
            tokenEndpointAuthMethod: "none",
            grants: ["authorization_code"],
            responses: ["code"],
            name: "Example",
            scope: try .init("read write"),
            contacts: ["ve7jtb@example.org"],
            software: .init(id: "4NRB1-0XZABZI9E6-5SM3R", version: .init("2.1"))
        )
        #expect(try IETF.RFC.`7591`.Metadata(decoding: metadata.encoded()) == metadata)
    }

    @Test
    func `3.2.2 the error response reads and writes`() throws {
        let refusal = try IETF.RFC.`7591`.Refusal(
            decoding: Array(#"{"error":"invalid_redirect_uri","error_description":"The redirection URI http://sketchy.example.com is not allowed by this server."}"#.utf8)
        )
        #expect(refusal.code == .invalidRedirectURI)
        #expect(try IETF.RFC.`7591`.Refusal(decoding: refusal.encoded()) == refusal)
        #expect(IETF.RFC.`7591`.Refusal.Code("temporarily_unavailable") == .other("temporarily_unavailable"))
    }

    @Test
    func `2 a scope with two spaces in a row is refused`() {
        #expect(throws: IETF.RFC.`7591`.Error.self) {
            try IETF.RFC.`7591`.Metadata(decoding: Array(#"{"scope":"read  write"}"#.utf8))
        }
    }

    @Test
    func `3.2.1 a client_id outside printable ASCII is refused`() {
        #expect(throws: IETF.RFC.`7591`.Error.self) {
            try IETF.RFC.`7591`.Information(decoding: Array(#"{"client_id":"c\u0001"}"#.utf8))
        }
    }

    @Test
    func `2 a key set by value reads back to an equal value`() throws {
        let read = try IETF.RFC.`7591`.Metadata(decoding: Array(#"{"jwks":{"keys":[{"kty":"RSA","kid":"a"}]}}"#.utf8))
        #expect(read.keys?.keys.map(\.identifier) == ["a"])
        #expect(try IETF.RFC.`7591`.Metadata(decoding: read.encoded()) == read)
    }

    @Test
    func `2 jwks_uri and jwks together are refused`() {
        #expect(throws: IETF.RFC.`7591`.Error.invalidParameter("jwks", reason: "must not be present with jwks_uri")) {
            try IETF.RFC.`7591`.Metadata(decoding: Array(#"{"jwks_uri":"https://client.example.org/keys","jwks":{"keys":[]}}"#.utf8))
        }
    }
}
