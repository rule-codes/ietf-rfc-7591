import Byte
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
        let information = try IETF.RFC.`7591`.Information(decoding: Array(utf8: Self.response))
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
            try IETF.RFC.`7591`.Information(decoding: Array(utf8: #"{"client_id":"c","client_secret":"s"}"#))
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
            decoding: Array(utf8: #"{"error":"invalid_redirect_uri","error_description":"The redirection URI http://sketchy.example.com is not allowed by this server."}"#)
        )
        #expect(refusal.code == .invalidRedirectURI)
        #expect(try IETF.RFC.`7591`.Refusal(decoding: refusal.encoded()) == refusal)
        #expect(IETF.RFC.`7591`.Refusal.Code("temporarily_unavailable") == .other("temporarily_unavailable"))
    }

    @Test
    func `2 a scope with two spaces in a row is refused`() {
        #expect(throws: IETF.RFC.`7591`.Error.self) {
            try IETF.RFC.`7591`.Metadata(decoding: Array(utf8: #"{"scope":"read  write"}"#))
        }
    }

    @Test
    func `3.2.1 a client_id outside printable ASCII is refused`() {
        #expect(throws: IETF.RFC.`7591`.Error.self) {
            try IETF.RFC.`7591`.Information(decoding: Array(utf8: #"{"client_id":"c\u0001"}"#))
        }
    }

    @Test
    func `2 a key set by value reads back to an equal value`() throws {
        let read = try IETF.RFC.`7591`.Metadata(decoding: Array(utf8: #"{"jwks":{"keys":[{"kty":"RSA","kid":"a"}]}}"#))
        #expect(read.keys?.keys.map(\.identifier) == ["a"])
        #expect(try IETF.RFC.`7591`.Metadata(decoding: read.encoded()) == read)
    }

    @Test
    func `2 jwks_uri and jwks together are refused`() {
        #expect(throws: IETF.RFC.`7591`.Error.invalidParameter("jwks", reason: "must not be present with jwks_uri")) {
            try IETF.RFC.`7591`.Metadata(decoding: Array(utf8: #"{"jwks_uri":"https://client.example.org/keys","jwks":{"keys":[]}}"#))
        }
    }

    @Test
    func `2 every member of the metadata is written under the RFC's name`() throws {
        let metadata = IETF.RFC.`7591`.Metadata(
            redirects: [try Self.uri("https://c.example/r")],
            tokenEndpointAuthMethod: "none",
            grants: ["g"],
            responses: ["code"],
            name: "n",
            client: try Self.uri("https://c.example/"),
            logo: try Self.uri("https://c.example/l"),
            scope: try .init("a b"),
            contacts: ["m@c.example"],
            terms: try Self.uri("https://c.example/t"),
            policy: try Self.uri("https://c.example/p"),
            jwks: try Self.uri("https://c.example/j"),
            software: .init(id: "i", version: .init("v"))
        )
        #expect(
            String(decoding: metadata.encoded(), as: UTF8.self)
                == #"{"redirect_uris":["https://c.example/r"],"token_endpoint_auth_method":"none","grant_types":["g"],"response_types":["code"],"client_name":"n","client_uri":"https://c.example/","logo_uri":"https://c.example/l","scope":"a b","contacts":["m@c.example"],"tos_uri":"https://c.example/t","policy_uri":"https://c.example/p","jwks_uri":"https://c.example/j","software_id":"i","software_version":"v"}"#
        )
        #expect(try IETF.RFC.`7591`.Metadata(decoding: metadata.encoded()) == metadata)
    }

    @Test
    func `3.2.1 the example response keeps its times when it is written and read again`() throws {
        let information = try IETF.RFC.`7591`.Information(decoding: Array(utf8: Self.response))
        #expect(try IETF.RFC.`7591`.Information(decoding: information.encoded()) == information)
    }

    @Test(
        arguments: [
            ("invalid_redirect_uri", .invalidRedirectURI), ("invalid_client_metadata", .invalidClientMetadata),
            ("invalid_software_statement", .invalidSoftwareStatement), ("unapproved_software_statement", .unapprovedSoftwareStatement),
            ("temporarily_unavailable", .other("temporarily_unavailable")),
        ] as [(String, IETF.RFC.`7591`.Refusal.Code)]
    )
    func `3.2.2 an error code reads and writes as the RFC spells it`(text: String, code: IETF.RFC.`7591`.Refusal.Code) throws {
        let refusal = try IETF.RFC.`7591`.Refusal(decoding: Array(utf8: #"{"error":"\#(text)"}"#))
        #expect(refusal == IETF.RFC.`7591`.Refusal(code))
        #expect(String(decoding: refusal.encoded(), as: UTF8.self) == #"{"error":"\#(text)"}"#)
    }

    @Test
    func `3.2 a response without the member it must have is refused`() {
        #expect(throws: IETF.RFC.`7591`.Error.missingParameter("client_id")) {
            try IETF.RFC.`7591`.Information(decoding: Array(utf8: #"{"client_id":null}"#))
        }
        #expect(throws: IETF.RFC.`7591`.Error.missingParameter("error")) {
            try IETF.RFC.`7591`.Refusal(decoding: Array(utf8: "{}"))
        }
    }

    @Test
    func `a text that is no JSON object is refused`() {
        #expect(throws: IETF.RFC.`7591`.Error.notAnObject) { try IETF.RFC.`7591`.Metadata(decoding: Array(utf8: "[]")) }
        #expect {
            try IETF.RFC.`7591`.Metadata(decoding: Array(utf8: "{"))
        } throws: { error in
            guard case .invalidJSON = error as? IETF.RFC.`7591`.Error else { return false }
            return true
        }
    }

    @Test(arguments: [
        ("client_name", "1", "must be a JSON string"),
        ("contacts", #""m@c.example""#, "must be a JSON array of strings"),
        ("contacts", "[1]", "must be a JSON array of strings"),
        ("client_id_issued_at", "1.5", "must be a whole number of seconds"),
        ("client_id_issued_at", #""1""#, "must be a whole number of seconds"),
        ("jwks", "[]", "must be a JSON Web Key Set"),
        ("jwks", "{}", "must be a JSON Web Key Set"),
        ("logo_uri", #""a b""#, "must be a URI"),
        ("scope", #""""#, "must not be empty"),
    ])
    func `2 a member of the wrong kind is refused by its name`(name: String, value: String, reason: String) {
        #expect(throws: IETF.RFC.`7591`.Error.invalidParameter(name, reason: reason)) {
            try IETF.RFC.`7591`.Information(decoding: Array(utf8: #"{"client_id":"c","\#(name)":\#(value)}"#))
        }
    }
}
