extension IETF.RFC.`7591`.Metadata {
    public struct SoftwareVersion: Hashable, Sendable {
        public let text: String

        public init(_ text: String) {
            self.text = text
        }
    }
}
