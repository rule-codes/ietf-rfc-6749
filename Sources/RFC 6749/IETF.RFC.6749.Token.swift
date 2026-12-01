extension IETF.RFC.`6749` {

    public enum Token {}
}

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

extension IETF.RFC.`6749`.Token.Kind: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue.lowercased() == rhs.rawValue.lowercased()
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(rawValue.lowercased())
    }
}

extension IETF.RFC.`6749`.Token.Access: CustomStringConvertible {
    public var description: String { rawValue }
}

extension IETF.RFC.`6749`.Token.Refresh: CustomStringConvertible {
    public var description: String { rawValue }
}

extension IETF.RFC.`6749`.Token.Kind: CustomStringConvertible {
    public var description: String { rawValue }
}
