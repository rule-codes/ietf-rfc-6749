extension IETF.RFC.`6749`.Token {

    public struct Error: Swift::Error, Hashable, Sendable {

        public let code: Code

        public let description: String?

        public let uri: IETF.RFC.`3986`.URI?

        public init(
            code: Code,
            description: String? = nil,
            uri: IETF.RFC.`3986`.URI? = nil
        ) throws(IETF.RFC.`6749`.Error) {
            if let description {
                try IETF.RFC.`6749`.Grammar.check(
                    description,
                    parameter: "error_description",
                    grammar: "NQSCHAR",
                    IETF.RFC.`6749`.Grammar.isNQSCHAR
                )
            }
            self.code = code
            self.description = description
            self.uri = uri
        }
    }
}

extension IETF.RFC.`6749`.Token.Error {

    public struct Code: Hashable, Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`6749`.Grammar.check(
                rawValue,
                parameter: "error",
                grammar: "NQSCHAR",
                IETF.RFC.`6749`.Grammar.isNQSCHAR
            )
            self.rawValue = rawValue
        }

        init(__unchecked rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`6749`.Token.Error.Code {

    public static let invalidRequest = Self(__unchecked: "invalid_request")

    public static let invalidClient = Self(__unchecked: "invalid_client")

    public static let invalidGrant = Self(__unchecked: "invalid_grant")

    public static let unauthorizedClient = Self(__unchecked: "unauthorized_client")

    public static let unsupportedGrantType = Self(__unchecked: "unsupported_grant_type")

    public static let invalidScope = Self(__unchecked: "invalid_scope")
}

extension IETF.RFC.`6749`.Token.Error.Code: CustomStringConvertible {
    public var description: String { rawValue }
}

extension IETF.RFC.`6749`.Token.Error {

    public var json: IETF.RFC.`8259`.Object {
        var object: IETF.RFC.`8259`.Object = ["error": .string(code.rawValue)]
        if let description {
            object["error_description"] = .string(description)
        }
        if let uri {
            object["error_uri"] = .string(uri.value)
        }
        return object
    }

    public func encoded() -> [UInt8] {
        IETF.RFC.`6749`.JSON.encode(json)
    }

    public init(json object: IETF.RFC.`8259`.Object) throws(IETF.RFC.`6749`.Error) {
        typealias JSON = IETF.RFC.`6749`.JSON
        try self.init(
            code: Code(JSON.required(object, "error")),
            description: JSON.string(object, "error_description"),
            uri: JSON.string(object, "error_uri").map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Grammar.uri(value, parameter: "error_uri")
            }
        )
    }

    public init(decoding bytes: some Swift::Sequence<UInt8>) throws(IETF.RFC.`6749`.Error) {
        try self.init(json: IETF.RFC.`6749`.JSON.object(decoding: bytes))
    }
}
