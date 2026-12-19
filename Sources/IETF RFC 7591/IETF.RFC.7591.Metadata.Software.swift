extension IETF.RFC.`7591`.Metadata {
    public struct Software: Hashable, Sendable {
        public var id: String?
        public var version: Version?

        public init(id: String? = nil, version: Version? = nil) {
            self.id = id
            self.version = version
        }
    }
}
