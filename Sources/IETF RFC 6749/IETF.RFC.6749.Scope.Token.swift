extension IETF.RFC.`6749`.Scope {

    public struct Token: Hashable, Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`6749`.Grammar.check(
                rawValue,
                parameter: "scope",
                grammar: "NQCHAR",
                IETF.RFC.`6749`.Grammar.isNQCHAR
            )
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`6749`.Scope.Token: CustomStringConvertible {
    public var description: String { rawValue }
}
