extension IETF.RFC.`6749`.Token {

    public struct Kind: Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`6749`.Grammar.check(
                rawValue,
                parameter: "token_type",
                grammar: "name-char",
                IETF.RFC.`6749`.Grammar.isNameCharacter
            )
            self.rawValue = rawValue
        }

        init(__unchecked rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`6749`.Token.Kind {

    public static let bearer = Self(__unchecked: "Bearer")
}

extension IETF.RFC.`6749`.Token.Kind {

    var folded: String {
        rawValue.lowercased()
    }
}

extension IETF.RFC.`6749`.Token.Kind: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.folded == rhs.folded
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(folded)
    }
}

extension IETF.RFC.`6749`.Token.Kind: CustomStringConvertible {
    public var description: String { rawValue }
}

extension IETF.RFC.`6749`.Token.Kind {

    var json: IETF.RFC.`8259`.Value {
        .string(rawValue)
    }
}
