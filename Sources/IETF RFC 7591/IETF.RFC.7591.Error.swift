extension IETF.RFC.`7591` {
    // UNFROZEN: new parse and validation failures add cases
    public enum Error: Swift::Error, Equatable {
        case invalidJSON(IETF.RFC.`8259`.Error)
        case notAnObject
        case missingParameter(String)
        case invalidParameter(String, reason: String)
    }
}

extension IETF.RFC.`7591`.Error: Swift.Hashable {}
