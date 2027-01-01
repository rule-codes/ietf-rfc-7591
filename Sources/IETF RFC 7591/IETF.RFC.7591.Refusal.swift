public import Byte

extension IETF.RFC.`7591` {
    public struct Refusal: Hashable, Sendable {
        public let code: Code
        public let description: String?

        public init(_ code: Code, description: String? = nil) {
            self.code = code
            self.description = description
        }
    }
}

extension IETF.RFC.`7591`.Refusal {
    public var json: IETF.RFC.`8259`.Object {
        var object: IETF.RFC.`8259`.Object = ["error": .string(code.text)]
        if let description { object["error_description"] = .string(description) }
        return object
    }

    public func encoded() -> [Byte] {
        IETF.RFC.`8259`.Encode.encode(.object(json))
    }

    public init(decoding bytes: some Swift::Sequence<Byte>) throws(IETF.RFC.`7591`.Error) {
        let members = try IETF.RFC.`7591`.Members(decoding: bytes)
        guard let code = try members.string("error") else { throw .missingParameter("error") }
        self.init(Code(code), description: try members.string("error_description"))
    }
}
