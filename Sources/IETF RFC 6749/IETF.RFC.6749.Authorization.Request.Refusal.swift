extension IETF.RFC.`6749`.Authorization.Request {

    public struct Refusal: Swift.Error, Hashable {

        public let cause: IETF.RFC.`6749`.Error

        public let response: IETF.RFC.`6749`.Authorization.Error?

        public init(cause: IETF.RFC.`6749`.Error, response: IETF.RFC.`6749`.Authorization.Error?) {
            self.cause = cause
            self.response = response
        }
    }
}
