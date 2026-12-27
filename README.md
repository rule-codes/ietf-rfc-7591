# ietf-rfc-7591

RFC 7591, OAuth 2.0 Dynamic Client Registration Protocol.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-7591", branch: "main")`
- `.product(name: "IETF RFC 7591", package: "ietf-rfc-7591")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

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
- `IETF.RFC.7591.Metadata.Effective` (struct)
- `IETF.RFC.7591.Metadata.Software` (struct)
- `IETF.RFC.7591.Metadata.Software.Version` (struct)
- `IETF.RFC.7591.Refusal` (struct)
- `IETF.RFC.7591.Refusal.Code` (enum)
