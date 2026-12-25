extension IETF.RFC.`6749` {

    public struct Scope: Sendable {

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

    public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
        var tokens: [Token] = []
        var rest = rawValue[rawValue.startIndex...]
        while let space = rest.firstIndex(of: " ") {
            tokens.append(try Token(String(rest[..<space])))
            rest = rest[rest.index(after: space)...]
        }
        tokens.append(try Token(String(rest)))
        try self.init(tokens)
    }

    public var rawValue: String {
        tokens.dropFirst().reduce(into: tokens[0].description) { text, token in
            text += " "
            text += token.description
        }
    }

    public func contains(_ token: Token) -> Bool {
        tokens.contains(token)
    }
}

extension IETF.RFC.`6749`.Scope: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.tokens == rhs.tokens || Set(lhs.tokens) == Set(rhs.tokens)
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(Set(tokens))
    }
}

extension IETF.RFC.`6749`.Scope: CustomStringConvertible {
    public var description: String { rawValue }
}

extension IETF.RFC.`6749`.Scope {

    public func parameter(_ name: String) -> IETF.RFC.`6749`.Parameter {
        IETF.RFC.`6749`.Parameter(name: name, value: rawValue)
    }
}

extension IETF.RFC.`6749`.Scope {

    var json: IETF.RFC.`8259`.Value {
        .string(rawValue)
    }
}
