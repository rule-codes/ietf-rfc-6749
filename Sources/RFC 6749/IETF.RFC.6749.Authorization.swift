extension IETF.RFC.`6749` {

    public enum Authorization {}
}

extension IETF.RFC.`6749`.Authorization {

    public struct Code: Hashable, Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`6749`.Grammar.check(
                rawValue,
                parameter: "code",
                grammar: "VSCHAR",
                IETF.RFC.`6749`.Grammar.isVSCHAR
            )
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`6749`.Authorization.Code: CustomStringConvertible {
    public var description: String { rawValue }
}
