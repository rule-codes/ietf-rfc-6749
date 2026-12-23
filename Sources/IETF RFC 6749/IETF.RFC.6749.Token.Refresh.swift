extension IETF.RFC.`6749`.Token {

    public struct Refresh: Hashable, Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`6749`.Grammar.check(
                rawValue,
                parameter: "refresh_token",
                grammar: "VSCHAR",
                IETF.RFC.`6749`.Grammar.isVSCHAR
            )
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`6749`.Token.Refresh: CustomStringConvertible {
    public var description: String { rawValue }
}

extension IETF.RFC.`6749`.Token.Refresh {

    func parameter(_ name: String) -> IETF.RFC.`6749`.Parameter {
        IETF.RFC.`6749`.Parameter(name: name, value: rawValue)
    }

    var json: IETF.RFC.`8259`.Value {
        .string(rawValue)
    }
}
