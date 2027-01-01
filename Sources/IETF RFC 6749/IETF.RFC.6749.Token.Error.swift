public import Byte
public import IETF_RFC_9110

extension IETF.RFC.`6749`.Token {

    public struct Error: Swift::Error, Hashable {

        public let code: Code

        public let description: String?

        public let uri: IETF.RFC.`3986`.URI?

        public let extensions: IETF.RFC.`8259`.Object

        public init(
            code: Code,
            description: String? = nil,
            uri: IETF.RFC.`3986`.URI? = nil,
            extensions: IETF.RFC.`8259`.Object = [:]
        ) throws(IETF.RFC.`6749`.Error) {
            if let description {
                try IETF.RFC.`6749`.Grammar.check(
                    description,
                    parameter: "error_description",
                    grammar: "NQSCHAR",
                    IETF.RFC.`6749`.Grammar.isNQSCHAR
                )
            }
            try IETF.RFC.`6749`.JSON.check(extensions: extensions, against: Self.names)
            self.code = code
            self.description = description
            self.uri = uri
            self.extensions = extensions
        }

        public init(refusing error: IETF.RFC.`6749`.Error) {
            self.code = Code(refusing: error)
            self.description = nil
            self.uri = nil
            self.extensions = [:]
        }
    }
}

extension IETF.RFC.`6749`.Token.Error {

    static let names: Set<String> = ["error", "error_description", "error_uri"]

    public static let contentType = "application/json;charset=UTF-8"

    public func status(
        challenge: IETF.RFC.`9110`.Authentication.Challenge? = nil
    ) -> IETF.RFC.`9110`.Status {
        code == .invalidClient && challenge != nil ? .unauthorized : .badRequest
    }

    public func fields(
        challenge: IETF.RFC.`9110`.Authentication.Challenge? = nil
    ) -> [IETF.RFC.`9110`.Field] {
        var fields = IETF.RFC.`6749`.JSON.fields
        if let challenge, status(challenge: challenge) == .unauthorized {
            fields.append(.init(name: .wwwAuthenticate, value: .init(unchecked: challenge.headerValue)))
        }
        return fields
    }

    public var json: IETF.RFC.`8259`.Object {
        var object: IETF.RFC.`8259`.Object = ["error": code.json]
        if let description {
            object["error_description"] = .string(description)
        }
        if let uri {
            object["error_uri"] = .string(uri.value)
        }
        for (key, value) in extensions {
            object[key] = value
        }
        return object
    }

    public func encoded() -> [Byte] {
        IETF.RFC.`6749`.JSON.encode(json)
    }

    public init(json object: IETF.RFC.`8259`.Object) throws(IETF.RFC.`6749`.Error) {
        try IETF.RFC.`6749`.JSON.check(unrepeated: object, Self.names)
        try self.init(
            code: Code(IETF.RFC.`6749`.JSON.required(object, "error")),
            description: IETF.RFC.`6749`.JSON.string(object, "error_description"),
            uri: IETF.RFC.`6749`.JSON.string(object, "error_uri").map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Grammar.uri(value, parameter: "error_uri")
            },
            extensions: IETF.RFC.`6749`.JSON.extensions(of: object, besides: Self.names)
        )
    }

    public init(decoding bytes: some Swift::Sequence<Byte>) throws(IETF.RFC.`6749`.Error) {
        try self.init(json: IETF.RFC.`6749`.JSON.object(decoding: bytes))
    }

    @_disfavoredOverload
    public init(decoding bytes: some Swift::Sequence<UInt8>) throws(IETF.RFC.`6749`.Error) {
        try self.init(decoding: bytes.map(Byte.init(bitPattern:)))
    }
}
