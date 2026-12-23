internal import Byte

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

    static func encode(_ object: IETF.RFC.`8259`.Object) -> [UInt8] {
        IETF.RFC.`8259`.Encode.encode(.object(object))
    }
}
