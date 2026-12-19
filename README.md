# ietf-rfc-7591

Use this package when an OAuth 2.0 client registers itself with an authorization server, or a server answers that registration: the client metadata, the client information response and the error response of RFC 7591.

Class: standard.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-7591", branch: "main")`
- `.product(name: "IETF RFC 7591", package: "ietf-rfc-7591")`

## Products

- `IETF RFC 7591` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_7591

- `IETF.RFC.7591` (enum)
- `IETF.RFC.7591.Error` (enum)
- `IETF.RFC.7591.Information` (struct)
- `IETF.RFC.7591.Information.Secret` (struct)
- `IETF.RFC.7591.Metadata` (struct)
- `IETF.RFC.7591.Metadata.Software` (struct), `IETF.RFC.7591.Metadata.Software.Version` (struct)
- `IETF.RFC.7591.Refusal` (struct)
- `IETF.RFC.7591.Refusal.Code` (enum)

## Laws

- An omitted `token_endpoint_auth_method` means `client_secret_basic`; omitted `grant_types` mean `authorization_code`; omitted `response_types` mean `code` (section 2).
- `client_id` and `scope` are read with RFC 6749's types: the identifier is printable ASCII, and the scope is one or more scope tokens separated by one space (RFC 6749 section 3.3 and Appendix A). Other values are refused as `invalidParameter`.
- A client information response has a `client_id`. A `client_secret` comes with its `client_secret_expires_at`, where 0 means it does not expire (section 3.2.1).
- Times are seconds since 1970-01-01T00:00:00Z, read as `Time.Instant`.
- The error codes of section 3.2.2 are named; any other code is kept as its text.
