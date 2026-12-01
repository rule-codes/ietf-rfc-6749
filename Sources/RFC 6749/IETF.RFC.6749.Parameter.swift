extension IETF.RFC.`6749` {

    public struct Parameter: Hashable, Sendable {

        public let name: String

        public let value: String

        public init(name: String, value: String) {
            self.name = name
            self.value = value
        }
    }
}
