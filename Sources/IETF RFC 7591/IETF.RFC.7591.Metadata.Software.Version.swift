extension IETF.RFC.`7591`.Metadata.Software {
    public struct Version: Hashable, Sendable {
        public let text: String

        public init(_ text: String) {
            self.text = text
        }
    }
}
