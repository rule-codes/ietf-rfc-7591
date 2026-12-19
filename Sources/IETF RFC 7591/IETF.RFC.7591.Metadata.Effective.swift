extension IETF.RFC.`7591`.Metadata {

    public struct Effective: Hashable, Sendable {
        public let authMethod: String
        public let grants: [String]
        public let responses: [String]

        init(_ metadata: IETF.RFC.`7591`.Metadata) {
            authMethod = metadata.tokenEndpointAuthMethod ?? "client_secret_basic"
            grants = metadata.grants ?? ["authorization_code"]
            responses = metadata.responses ?? ["code"]
        }
    }
}
