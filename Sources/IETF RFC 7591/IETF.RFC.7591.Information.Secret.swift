extension IETF.RFC.`7591`.Information {
    public struct Secret: Hashable, Sendable {
        public let value: String
        public let expiry: Time.Instant?

        public init(_ value: String, expiry: Time.Instant?) {
            self.value = value
            self.expiry = expiry
        }
    }
}
