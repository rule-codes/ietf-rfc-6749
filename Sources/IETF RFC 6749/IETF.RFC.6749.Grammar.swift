extension IETF.RFC.`6749` {

    enum Grammar {}
}

extension IETF.RFC.`6749`.Grammar {

    static func isVSCHAR(_ byte: UInt8) -> Bool {
        0x20...0x7E ~= byte
    }

    static func isNQCHAR(_ byte: UInt8) -> Bool {
        byte == 0x21 || 0x23...0x5B ~= byte || 0x5D...0x7E ~= byte
    }

    static func isNQSCHAR(_ byte: UInt8) -> Bool {
        byte == 0x20 || isNQCHAR(byte)
    }

    static func isNameCharacter(_ byte: UInt8) -> Bool {
        switch byte {
        case 0x41...0x5A, 0x61...0x7A, 0x30...0x39, 0x2D, 0x2E, 0x5F: true
        default: false
        }
    }

    static func isResponseCharacter(_ byte: UInt8) -> Bool {
        switch byte {
        case 0x41...0x5A, 0x61...0x7A, 0x30...0x39, 0x5F: true
        default: false
        }
    }

    static func isName(_ name: String) -> Bool {
        !name.isEmpty && name.utf8.allSatisfy(isNameCharacter)
    }

    static func name(_ name: String) throws(IETF.RFC.`6749`.Error) {
        try check(name, parameter: name, grammar: "name-char", isNameCharacter)
    }

    static func reference(
        _ value: String,
        parameter: String
    ) throws(IETF.RFC.`6749`.Error) {
        guard !value.isEmpty else {
            throw .invalidParameter(parameter, reason: "must not be empty")
        }
        guard !isName(value) else { return }
        _ = try uri(value, parameter: parameter)
    }

    static func check(
        _ value: String,
        parameter: String,
        allowsEmpty: Bool = false,
        grammar: String,
        _ isAllowed: (UInt8) -> Bool
    ) throws(IETF.RFC.`6749`.Error) {
        guard allowsEmpty || !value.isEmpty else {
            throw .invalidParameter(parameter, reason: "must not be empty")
        }
        guard value.utf8.allSatisfy(isAllowed) else {
            throw .invalidParameter(parameter, reason: "must contain only \(grammar) characters")
        }
    }

    static func uri(
        _ value: String,
        parameter: String
    ) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`3986`.URI {
        do throws(IETF.RFC.`3986`.Error) {
            return try IETF.RFC.`3986`.URI(value)
        } catch {
            throw .invalidParameter(parameter, reason: "\(error)")
        }
    }

    static func redirectURI(
        _ uri: IETF.RFC.`3986`.URI
    ) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`3986`.URI {
        guard uri.scheme != nil else {
            throw .invalidParameter("redirect_uri", reason: "must be an absolute URI")
        }
        guard uri.fragment == nil else {
            throw .invalidParameter("redirect_uri", reason: "must not include a fragment")
        }
        return uri
    }
}
