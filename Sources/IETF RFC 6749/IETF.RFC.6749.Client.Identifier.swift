extension IETF.RFC.`6749`.Client {

    public struct Identifier: Hashable, Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`6749`.Grammar.check(
                rawValue,
                parameter: "client_id",
                allowsEmpty: true,
                grammar: "VSCHAR",
                IETF.RFC.`6749`.Grammar.isVSCHAR
            )
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`6749`.Client.Identifier: CustomStringConvertible {
    public var description: String { rawValue }
}

extension IETF.RFC.`6749`.Client.Identifier {

    func parameter(_ name: String) -> IETF.RFC.`6749`.Parameter {
        IETF.RFC.`6749`.Parameter(name: name, value: rawValue)
    }

    var formEncoded: String {
        IETF.RFC.`6749`.Form.encode(rawValue)
    }
}
