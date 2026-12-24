internal import Byte
internal import IETF_RFC_9110

extension IETF.RFC.`6749` {

    enum JSON {}
}

extension IETF.RFC.`6749`.JSON {

    static func object(
        decoding bytes: some Swift::Sequence<UInt8>
    ) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`8259`.Object {
        let parsed =
            bytes.withContiguousStorageIfAvailable { unsafe value($0) }
            ?? Array(bytes).withUnsafeBufferPointer { unsafe value($0) }
        let value: IETF.RFC.`8259`.Value
        do throws(IETF.RFC.`8259`.Error) {
            value = try parsed.get()
        } catch {
            throw .invalidJSON(error)
        }
        guard let object = value.object else { throw .notAnObject }
        return object
    }

    private static func value(
        _ bytes: UnsafeBufferPointer<UInt8>
    ) -> Result<IETF.RFC.`8259`.Value, IETF.RFC.`8259`.Error> {
        unsafe bytes.withMemoryRebound(to: Byte.self) { buffer in
            Result { () throws(IETF.RFC.`8259`.Error) in
                try IETF.RFC.`8259`.Decode.parse(unsafe buffer.span)
            }
        }
    }

    static func string(
        _ object: IETF.RFC.`8259`.Object,
        _ name: String
    ) throws(IETF.RFC.`6749`.Error) -> String? {
        guard let value = object[name], !value.isNull else { return nil }
        guard let string = value.string else {
            throw .invalidParameter(name, reason: "must be a JSON string")
        }
        return string
    }

    static func required(
        _ object: IETF.RFC.`8259`.Object,
        _ name: String
    ) throws(IETF.RFC.`6749`.Error) -> String {
        guard let string = try string(object, name) else { throw .missingParameter(name) }
        return string
    }

    static func check(
        unrepeated object: IETF.RFC.`8259`.Object,
        _ names: Set<String>
    ) throws(IETF.RFC.`6749`.Error) {
        if let name = object.repeatedNames.first(where: names.contains) { throw .repeatedParameter(name) }
    }

    static func check(
        extensions: IETF.RFC.`8259`.Object,
        against names: Set<String>
    ) throws(IETF.RFC.`6749`.Error) {
        for key in extensions.keys {
            guard !names.contains(key) else { throw .repeatedParameter(key) }
            try IETF.RFC.`6749`.Grammar.name(key)
        }
    }

    static func extensions(
        of object: IETF.RFC.`8259`.Object,
        besides names: Set<String>
    ) -> IETF.RFC.`8259`.Object {
        IETF.RFC.`8259`.Object(object.filter { !names.contains($0.key) && IETF.RFC.`6749`.Grammar.isName($0.key) })
    }

    static var fields: [IETF.RFC.`9110`.Field] {
        [
            IETF.RFC.`9110`.Field(name: .contentType, value: .init(unchecked: IETF.RFC.`6749`.Token.Response.contentType)),
            IETF.RFC.`9110`.Field(name: .cacheControl, value: .init(unchecked: "no-store")),
            IETF.RFC.`9110`.Field(name: .pragma, value: .init(unchecked: "no-cache")),
        ]
    }

    static func encode(_ object: IETF.RFC.`8259`.Object) -> [UInt8] {
        IETF.RFC.`8259`.Encode.encode(.object(object))
    }
}
