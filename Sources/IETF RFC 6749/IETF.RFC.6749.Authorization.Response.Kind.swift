extension IETF.RFC.`6749`.Authorization.Response {

    public struct Kind: Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
            for name in rawValue.utf8.split(separator: 0x20, omittingEmptySubsequences: false) {
                guard !name.isEmpty, name.allSatisfy(IETF.RFC.`6749`.Grammar.isResponseCharacter) else {
                    throw .invalidParameter("response_type", reason: "must be space-delimited response names")
                }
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

    private var ordered: [String] {
        rawValue.utf8
            .split(separator: 0x20)
            .map { String(decoding: $0, as: UTF8.self) }
            .sorted()
    }
}

extension IETF.RFC.`6749`.Authorization.Response.Kind: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.ordered == rhs.ordered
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
