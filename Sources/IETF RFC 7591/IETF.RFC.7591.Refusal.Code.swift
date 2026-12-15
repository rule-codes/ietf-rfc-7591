extension IETF.RFC.`7591`.Refusal {
    public enum Code: Hashable, Sendable {
        case invalidRedirectURI
        case invalidClientMetadata
        case invalidSoftwareStatement
        case unapprovedSoftwareStatement
        case other(String)
    }
}

extension IETF.RFC.`7591`.Refusal.Code {
    public init(_ text: String) {
        switch text {
        case "invalid_redirect_uri": self = .invalidRedirectURI
        case "invalid_client_metadata": self = .invalidClientMetadata
        case "invalid_software_statement": self = .invalidSoftwareStatement
        case "unapproved_software_statement": self = .unapprovedSoftwareStatement
        default: self = .other(text)
        }
    }

    public var text: String {
        switch self {
        case .invalidRedirectURI: "invalid_redirect_uri"
        case .invalidClientMetadata: "invalid_client_metadata"
        case .invalidSoftwareStatement: "invalid_software_statement"
        case .unapprovedSoftwareStatement: "unapproved_software_statement"
        case .other(let text): text
        }
    }
}
