#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_7591
    import Testing

    extension Allocations {
        static let body = Array(
            #"{"client_id":"c","client_secret":"s","client_secret_expires_at":0,"redirect_uris":["https://client.example.org/callback"]}"#
                .utf8
        )

        @Test
        func `IETF RFC 7591 Refusal json by hand`() {
            let refusal = IETF.RFC.`7591`.Refusal(.invalidRedirectURI, description: "no")
            Self.record("IETF.RFC.`7591`.Refusal.json", expected: 2) { Benchmark.consume(refusal.json) }
        }

        @Test
        func `IETF RFC 7591 Refusal encoded by hand`() {
            let refusal = IETF.RFC.`7591`.Refusal(.invalidRedirectURI, description: "no")
            Self.record("IETF.RFC.`7591`.Refusal.encoded()", expected: 6) { Benchmark.consume(refusal.encoded()) }
        }

        @Test
        func `IETF RFC 7591 Information by hand`() throws {
            let information = try IETF.RFC.`7591`.Information(decoding: Self.body)
            Self.record("IETF.RFC.`7591`.Information.json", expected: 4) { Benchmark.consume(information.json) }
            Self.record("IETF.RFC.`7591`.Information.encoded()", expected: 9) { Benchmark.consume(information.encoded()) }
            Self.record("IETF.RFC.`7591`.Information.init(decoding:)", expected: 154) {
                do throws(IETF.RFC.`7591`.Error) { Benchmark.consume(try IETF.RFC.`7591`.Information(decoding: Self.body)) } catch {}
            }
            Self.record("IETF.RFC.`7591`.Information.init(identifier:secret:issued:metadata:)", expected: 0) {
                Benchmark.consume(
                    IETF.RFC.`7591`.Information(
                        identifier: information.identifier,
                        secret: information.secret,
                        issued: information.issued,
                        metadata: information.metadata
                    )
                )
            }
            Self.record("IETF.RFC.`7591`.Information.Secret.init(_:expiry:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`7591`.Information.Secret("s", expiry: nil))
            }
        }

        @Test
        func `IETF RFC 7591 Metadata by hand`() throws {
            let metadata = IETF.RFC.`7591`.Metadata()
            let object = metadata.json
            Self.record("IETF.RFC.`7591`.Metadata.init(json:)", expected: 0) {
                do throws(IETF.RFC.`7591`.Error) { Benchmark.consume(try IETF.RFC.`7591`.Metadata(json: object)) } catch {}
            }
            Self.record("IETF.RFC.`7591`.Metadata.init(decoding:)", expected: 4) {
                do throws(IETF.RFC.`7591`.Error) { Benchmark.consume(try IETF.RFC.`7591`.Metadata(decoding: Array("{}".utf8))) } catch {}
            }
        }

        @Test
        func `IETF RFC 7591 Refusal decoding by hand`() {
            Self.record("IETF.RFC.`7591`.Refusal.init(decoding:)", expected: 17) {
                do throws(IETF.RFC.`7591`.Error) { Benchmark.consume(try IETF.RFC.`7591`.Refusal(decoding: Array(#"{"error":"x"}"#.utf8))) } catch {}
            }
        }
    }
#endif
