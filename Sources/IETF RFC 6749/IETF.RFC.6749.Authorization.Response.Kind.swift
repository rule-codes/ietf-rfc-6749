extension IETF.RFC.`6749`.Authorization.Response {

    public struct Kind: Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
            var previous: UInt8 = 0x20
            for byte in rawValue.utf8 {
                guard byte == 0x20 ? previous != 0x20 : IETF.RFC.`6749`.Grammar.isResponseCharacter(byte) else {
                    throw .invalidParameter("response_type", reason: "must be space-delimited response names")
                }
                previous = byte
            }
            guard previous != 0x20 else {
                throw .invalidParameter("response_type", reason: "must be space-delimited response names")
            }
            self.rawValue = rawValue
        }

        init(__unchecked rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`6749`.Authorization.Response.Kind {

    public static let code = Self(__unchecked: "code")
}

extension IETF.RFC.`6749`.Authorization.Response.Kind {

    private var ordered: [Substring] {
        var names = rawValue.split(separator: " ")
        names.sort()
        return names
    }
}

extension IETF.RFC.`6749`.Authorization.Response.Kind: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue == rhs.rawValue || lhs.ordered == rhs.ordered
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ordered)
    }
}

extension IETF.RFC.`6749`.Authorization.Response.Kind {

    func parameter(_ name: String) -> IETF.RFC.`6749`.Parameter {
        IETF.RFC.`6749`.Parameter(name: name, value: rawValue)
    }

    func isWritten(as text: String) -> Bool {
        rawValue == text
    }
}

extension IETF.RFC.`6749`.Authorization.Response.Kind: CustomStringConvertible {
    public var description: String { rawValue }
}
