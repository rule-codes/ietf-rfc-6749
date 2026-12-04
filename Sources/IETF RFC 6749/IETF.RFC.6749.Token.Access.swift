extension IETF.RFC.`6749`.Token {

    public struct Access: Hashable, Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`6749`.Grammar.check(
                rawValue,
                parameter: "access_token",
                grammar: "VSCHAR",
                IETF.RFC.`6749`.Grammar.isVSCHAR
            )
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`6749`.Token.Access: CustomStringConvertible {
    public var description: String { rawValue }
}

extension IETF.RFC.`6749`.Token.Access {

    var json: IETF.RFC.`8259`.Value {
        .string(rawValue)
    }
}
