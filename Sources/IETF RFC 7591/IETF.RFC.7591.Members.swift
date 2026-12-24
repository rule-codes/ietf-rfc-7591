internal import Byte

extension IETF.RFC.`7591` {
    struct Members {
        let object: IETF.RFC.`8259`.Object

        init(_ object: IETF.RFC.`8259`.Object) {
            self.object = object
        }

        init(decoding bytes: some Swift::Sequence<UInt8>) throws(IETF.RFC.`7591`.Error) {
            let value: IETF.RFC.`8259`.Value
            do throws(IETF.RFC.`8259`.Error) {
                value = try IETF.RFC.`8259`.Decode.parse(bytes.map { Byte(bitPattern: $0) })
            } catch {
                throw .invalidJSON(error)
            }
            guard let object = value.object else { throw .notAnObject }
            self.init(object)
        }
    }
}

extension IETF.RFC.`7591`.Members {
    func string(_ name: String) throws(IETF.RFC.`7591`.Error) -> String? {
        guard let value = object[name], !value.isNull else { return nil }
        guard let string = value.string else { throw .invalidParameter(name, reason: "must be a JSON string") }
        return string
    }

    func strings(_ name: String) throws(IETF.RFC.`7591`.Error) -> [String]? {
        guard let value = object[name], !value.isNull else { return nil }
        guard let array = value.array else { throw .invalidParameter(name, reason: "must be a JSON array of strings") }
        return try array.map { element throws(IETF.RFC.`7591`.Error) in
            guard let string = element.string else { throw .invalidParameter(name, reason: "must be a JSON array of strings") }
            return string
        }
    }

    func uri(_ name: String) throws(IETF.RFC.`7591`.Error) -> IETF.RFC.`3986`.URI? {
        guard let text = try string(name) else { return nil }
        return try Self.uri(text, name)
    }

    func uris(_ name: String) throws(IETF.RFC.`7591`.Error) -> [IETF.RFC.`3986`.URI]? {
        try strings(name)?.map { text throws(IETF.RFC.`7591`.Error) in try Self.uri(text, name) }
    }

    func instant(_ name: String) throws(IETF.RFC.`7591`.Error) -> Time.Instant? {
        guard let value = object[name], !value.isNull else { return nil }
        guard let seconds = value.number?.int64 else { throw .invalidParameter(name, reason: "must be a whole number of seconds") }
        return Time.Instant(secondsSinceUnixEpoch: seconds)
    }

    func keys(_ name: String) throws(IETF.RFC.`7591`.Error) -> IETF.RFC.`7517`.Key.Set? {
        guard let value = object[name], !value.isNull else { return nil }
        guard let set = value.object else { throw .invalidParameter(name, reason: "must be a JSON Web Key Set") }
        do throws(IETF.RFC.`7517`.Error) {
            return try IETF.RFC.`7517`.Key.Set(json: set)
        } catch {
            throw .invalidParameter(name, reason: "must be a JSON Web Key Set")
        }
    }

    func identifier(_ name: String) throws(IETF.RFC.`7591`.Error) -> IETF.RFC.`6749`.Client.Identifier? {
        guard let text = try string(name) else { return nil }
        return try Self.typed(name) { () throws(IETF.RFC.`6749`.Error) in try .init(text) }
    }

    func scope(_ name: String) throws(IETF.RFC.`7591`.Error) -> IETF.RFC.`6749`.Scope? {
        guard let text = try string(name) else { return nil }
        return try Self.typed(name) { () throws(IETF.RFC.`6749`.Error) in try .init(text) }
    }

    static func typed<Value>(
        _ name: String,
        _ make: () throws(IETF.RFC.`6749`.Error) -> Value
    ) throws(IETF.RFC.`7591`.Error) -> Value {
        do throws(IETF.RFC.`6749`.Error) {
            return try make()
        } catch {
            guard case .invalidParameter(_, let reason) = error else {
                throw .invalidParameter(name, reason: error.description)
            }
            throw .invalidParameter(name, reason: reason)
        }
    }

    static func uri(_ text: String, _ name: String) throws(IETF.RFC.`7591`.Error) -> IETF.RFC.`3986`.URI {
        do throws(IETF.RFC.`3986`.Error) {
            return try IETF.RFC.`3986`.URI(text)
        } catch {
            throw .invalidParameter(name, reason: "must be a URI")
        }
    }

    static func array(_ strings: [String]) -> IETF.RFC.`8259`.Value {
        .array(.init(strings.map { .string($0) }))
    }
}
