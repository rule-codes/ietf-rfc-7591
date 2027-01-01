public import Byte

extension IETF.RFC.`7591` {
    public struct Information: Hashable, Sendable {
        public let identifier: IETF.RFC.`6749`.Client.Identifier
        public let secret: Secret?
        public let issued: Time.Instant?
        public let metadata: Metadata

        public init(identifier: IETF.RFC.`6749`.Client.Identifier, secret: Secret? = nil, issued: Time.Instant? = nil, metadata: Metadata) {
            self.identifier = identifier
            self.secret = secret
            self.issued = issued
            self.metadata = metadata
        }
    }
}

extension IETF.RFC.`7591`.Information {
    public var json: IETF.RFC.`8259`.Object {
        var object: IETF.RFC.`8259`.Object = ["client_id": .string(identifier.description)]
        if let secret {
            object["client_secret"] = .string(secret.value)
            object["client_secret_expires_at"] = .number(.init(secret.expiry?.seconds ?? 0))
        }
        if let issued { object["client_id_issued_at"] = .number(.init(issued.seconds)) }
        metadata.write(into: &object)
        return object
    }

    public func encoded() -> [Byte] {
        IETF.RFC.`8259`.Encode.encode(.object(json))
    }

    public init(decoding bytes: some Swift::Sequence<Byte>) throws(IETF.RFC.`7591`.Error) {
        let members = try IETF.RFC.`7591`.Members(decoding: bytes)
        guard let identifier = try members.identifier("client_id") else { throw .missingParameter("client_id") }
        var secret: Secret?
        if let value = try members.string("client_secret") {
            guard let expiry = try members.instant("client_secret_expires_at") else {
                throw .missingParameter("client_secret_expires_at")
            }
            secret = Secret(value, expiry: expiry.seconds == 0 ? nil : expiry)
        }
        self.init(
            identifier: identifier,
            secret: secret,
            issued: try members.instant("client_id_issued_at"),
            metadata: try IETF.RFC.`7591`.Metadata(members)
        )
    }
}
