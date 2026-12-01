extension IETF.RFC.`6749` {

    public struct Scope: Hashable, Sendable {

        public let tokens: [Token]

        public init(_ tokens: [Token]) throws(IETF.RFC.`6749`.Error) {
            guard !tokens.isEmpty else {
                throw .invalidParameter("scope", reason: "must hold at least one scope token")
            }
            self.tokens = tokens
        }
    }
}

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

extension IETF.RFC.`6749`.Scope {

    public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
        var tokens: [Token] = []
        for piece in rawValue.split(separator: " ", omittingEmptySubsequences: false) {
            tokens.append(try Token(String(piece)))
        }
        try self.init(tokens)
    }

    public var rawValue: String {
        tokens.map(\.rawValue).joined(separator: " ")
    }

    public func contains(_ token: Token) -> Bool {
        tokens.contains(token)
    }
}

extension IETF.RFC.`6749`.Scope: CustomStringConvertible {
    public var description: String { rawValue }
}

extension IETF.RFC.`6749`.Scope.Token: CustomStringConvertible {
    public var description: String { rawValue }
}
