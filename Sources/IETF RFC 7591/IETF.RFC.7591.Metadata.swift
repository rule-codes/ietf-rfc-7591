public import Byte

extension IETF.RFC.`7591` {
    // UNFROZEN: holds a subset of the RFC 7591 client metadata; more will be added
    public struct Metadata: Hashable, Sendable {
        public var redirects: [IETF.RFC.`3986`.URI]
        public var tokenEndpointAuthMethod: String?
        public var grants: [String]?
        public var responses: [String]?
        public var name: String?
        public var client: IETF.RFC.`3986`.URI?
        public var logo: IETF.RFC.`3986`.URI?
        public var scope: IETF.RFC.`6749`.Scope?
        public var contacts: [String]
        public var terms: IETF.RFC.`3986`.URI?
        public var policy: IETF.RFC.`3986`.URI?
        public var jwks: IETF.RFC.`3986`.URI?
        public var keys: IETF.RFC.`7517`.Key.Set?
        public var software: Software

        public init(
            redirects: [IETF.RFC.`3986`.URI] = [],
            tokenEndpointAuthMethod: String? = nil,
            grants: [String]? = nil,
            responses: [String]? = nil,
            name: String? = nil,
            client: IETF.RFC.`3986`.URI? = nil,
            logo: IETF.RFC.`3986`.URI? = nil,
            scope: IETF.RFC.`6749`.Scope? = nil,
            contacts: [String] = [],
            terms: IETF.RFC.`3986`.URI? = nil,
            policy: IETF.RFC.`3986`.URI? = nil,
            jwks: IETF.RFC.`3986`.URI? = nil,
            software: Software = Software(),
            keys: IETF.RFC.`7517`.Key.Set? = nil
        ) {
            self.redirects = redirects
            self.tokenEndpointAuthMethod = tokenEndpointAuthMethod
            self.grants = grants
            self.responses = responses
            self.name = name
            self.client = client
            self.logo = logo
            self.scope = scope
            self.contacts = contacts
            self.terms = terms
            self.policy = policy
            self.jwks = jwks
            self.software = software
            self.keys = keys
        }
    }
}

extension IETF.RFC.`7591`.Metadata {
    public var effective: Effective { Effective(self) }
}

extension IETF.RFC.`7591`.Metadata {
    public var json: IETF.RFC.`8259`.Object {
        var object: IETF.RFC.`8259`.Object = [:]
        write(into: &object)
        return object
    }

    public func encoded() -> [Byte] {
        IETF.RFC.`8259`.Encode.encode(.object(json))
    }

    public init(decoding bytes: some Swift::Sequence<Byte>) throws(IETF.RFC.`7591`.Error) {
        try self.init(IETF.RFC.`7591`.Members(decoding: bytes))
    }

    init(_ members: IETF.RFC.`7591`.Members) throws(IETF.RFC.`7591`.Error) {
        let jwks = try members.uri("jwks_uri")
        let keys = try members.keys("jwks")
        guard jwks == nil || keys == nil else { throw .invalidParameter("jwks", reason: "must not be present with jwks_uri") }
        self.init(
            redirects: try members.uris("redirect_uris") ?? [],
            tokenEndpointAuthMethod: try members.string("token_endpoint_auth_method"),
            grants: try members.strings("grant_types"),
            responses: try members.strings("response_types"),
            name: try members.string("client_name"),
            client: try members.uri("client_uri"),
            logo: try members.uri("logo_uri"),
            scope: try members.scope("scope"),
            contacts: try members.strings("contacts") ?? [],
            terms: try members.uri("tos_uri"),
            policy: try members.uri("policy_uri"),
            jwks: jwks,
            software: Software(
                id: try members.string("software_id"),
                version: try members.string("software_version").map(Software.Version.init)
            ),
            keys: keys
        )
    }

    func write(into object: inout IETF.RFC.`8259`.Object) {
        if !redirects.isEmpty { object["redirect_uris"] = .array(.init(redirects.map { .string($0.value) })) }
        if let tokenEndpointAuthMethod { object["token_endpoint_auth_method"] = .string(tokenEndpointAuthMethod) }
        if let grants { object["grant_types"] = IETF.RFC.`7591`.Members.array(grants) }
        if let responses { object["response_types"] = IETF.RFC.`7591`.Members.array(responses) }
        if let name { object["client_name"] = .string(name) }
        if let client { object["client_uri"] = .string(client.value) }
        if let logo { object["logo_uri"] = .string(logo.value) }
        if let scope { object["scope"] = .string(scope.description) }
        if !contacts.isEmpty { object["contacts"] = IETF.RFC.`7591`.Members.array(contacts) }
        if let terms { object["tos_uri"] = .string(terms.value) }
        if let policy { object["policy_uri"] = .string(policy.value) }
        if let jwks { object["jwks_uri"] = .string(jwks.value) }
        if let keys { object["jwks"] = .object(keys.json) }
        if let id = software.id { object["software_id"] = .string(id) }
        if let version = software.version { object["software_version"] = .string(version.text) }
    }
}
