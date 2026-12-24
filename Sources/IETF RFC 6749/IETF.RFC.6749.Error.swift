extension IETF.RFC.`6749` {

    public enum Error: Swift::Error, Equatable {

        case missingParameter(String)

        case repeatedParameter(String)

        case invalidParameter(String, reason: String)

        case invalidJSON(IETF.RFC.`8259`.Error)

        case notAnObject

        case multipleAuthentication

        case unsupportedGrantType(IETF.RFC.`6749`.Authorization.Grant.Kind)
    }
}

extension IETF.RFC.`6749`.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .missingParameter(let name):
            return "Missing required parameter '\(name)'"

        case .repeatedParameter(let name):
            return "Parameter '\(name)' is included more than once"

        case .invalidParameter(let name, let reason):
            return "Invalid parameter '\(name)': \(reason)"

        case .invalidJSON(let error):
            return "Invalid JSON: \(error)"

        case .notAnObject:
            return "The JSON text is not an object"

        case .multipleAuthentication:
            return "More than one method of client authentication is used"

        case .unsupportedGrantType(let kind):
            return "Unsupported grant type '\(kind)'"
        }
    }
}

extension IETF.RFC.`6749`.Error: Swift.Hashable {}
