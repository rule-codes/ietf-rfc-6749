import Byte
import IETF_RFC_6749
import Testing

@Suite
struct `IETF.RFC.6749.Grammar Tests` {

    typealias Authorization = IETF.RFC.`6749`.Authorization

    static let appendix = " %&+\u{A3}\u{20AC}"

    static let namesOutsideTheGrammar = ["", "a b", "caf\u{E9}", "a:b"]

    @Test(.tags(.`section 8.1`, .`section A.13`, .`rule token-type`, .`rule type-name`), arguments: ["example", "urn:ietf:params:oauth:token-type:jwt", "http://example.com/token-type"])
    func `5.1, 8.1 and A.13 a token type is a type name or a URI reference`(type: String) throws {
        let response = try IETF.RFC.`6749`.Token.Response(
            decoding: Array(utf8: "{\"access_token\":\"a\",\"token_type\":\"\(type)\"}")
        )
        #expect(response.tokenType.rawValue == type)
        #expect(try IETF.RFC.`6749`.Token.Kind(type.uppercased()) == response.tokenType)
    }

    @Test(.tags(.`section 8.1`, .`section A.13`, .`rule token-type`, .`rule type-name`), arguments: ["", "a b", "a\"b", "caf\u{E9}"])
    func `A.13 a token type that is neither is refused`(type: String) {
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Token.Kind(type) }
    }

    @Test(.tags(.`section 3.3`, .`section A.4`, .`rule scope`, .`rule scope-token`))
    func `3.3 the order of scope tokens does not matter and the written text keeps it`() throws {
        let scope = try IETF.RFC.`6749`.Scope("write read")
        let other = try IETF.RFC.`6749`.Scope("read write read")
        #expect(scope == other)
        #expect(scope.hashValue == other.hashValue)
        #expect(scope.rawValue == "write read")
        #expect(other.rawValue == "read write read")
        #expect(try IETF.RFC.`6749`.Scope("read") != scope)
        #expect(try IETF.RFC.`6749`.Scope("Read write") != scope)
    }

    @Test(.tags(.`section 8.2`, .`section A.18`, .`rule name-char`, .`rule param-name`), arguments: namesOutsideTheGrammar)
    func `8.2 and A.18 an extension with a name outside param-name is not written`(name: String) throws {
        let extensions = [IETF.RFC.`6749`.Parameter(name: name, value: "v")]
        let code = try Authorization.Code("c")
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try Authorization.Request(clientID: .init("a"), extensions: extensions)
        }
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try Authorization.Response(code: code, extensions: extensions)
        }
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`6749`.Token.Request(code: code, extensions: extensions)
        }
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`6749`.Token.Refresh.Request(refreshToken: .init("r"), extensions: extensions)
        }
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`6749`.Client.Request(extensions: extensions)
        }
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`6749`.Token.Response(
                accessToken: .init("a"),
                tokenType: .bearer,
                extensions: [name: "v"]
            )
        }
    }

    @Test(.tags(.`section 3.1`, .`section 8.2`, .`section A.18`, .`rule name-char`, .`rule param-name`))
    func `3.1 a message with a parameter name outside param-name is read without it`() throws {
        let request = try Authorization.Request(query: "response_type=code&client_id=a&=1&a+b=2&caf%C3%A9=3&ok=4")
        #expect(request.extensions == [.init(name: "ok", value: "4")])

        let response = try IETF.RFC.`6749`.Token.Response(
            decoding: Array(utf8: #"{"access_token":"a","token_type":"Bearer","":1,"a b":2,"ok":3}"#)
        )
        #expect(response.extensions.keys == ["ok"])
    }

    @Test(.tags(.`section 3.1.1`, .`section 8.4`, .`section A.3`, .`rule response-char`, .`rule response-name`, .`rule response-type`))
    func `3.1.1, 8.4 and A.3 a response type is compared without regard to the order of its names`() throws {
        let kind = try Authorization.Response.Kind("a b")
        let other = try Authorization.Response.Kind("b a")
        #expect(kind == other)
        #expect(kind.hashValue == other.hashValue)
        #expect(kind.rawValue == "a b")
        #expect(try Authorization.Response.Kind("a") != kind)
        #expect(try Authorization.Response.Kind("code token") == Authorization.Response.Kind("token code"))
        #expect(try Authorization.Response.Kind("code") == .code)
        #expect(try Authorization.Response.Kind("Code") != .code)
        #expect(try Authorization.Response.Kind("token").rawValue == "token")
    }

    @Test(.tags(.`section 8.4`, .`section A.3`, .`rule response-char`, .`rule response-name`, .`rule response-type`), arguments: ["", " ", "a  b", " a", "a ", "a-b", "a.b", "caf\u{E9}"])
    func `A.3 a response type outside the grammar is refused`(value: String) {
        #expect(throws: IETF.RFC.`6749`.Error.self) { try Authorization.Response.Kind(value) }
    }

    @Test(.tags(.`section 4.5`, .`section 8.3`, .`section A.10`, .`rule grant-name`, .`rule grant-type`))
    func `4.5, 8.3 and A.10 a grant type is read from a token request body`() throws {
        let kind = try Authorization.Grant.Kind(
            body: "grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Asaml2-bearer&assertion=PEFzc2VydGlvbiBJc3N1"
        )
        #expect(kind.rawValue == "urn:ietf:params:oauth:grant-type:saml2-bearer")
        #expect(
            try Authorization.Grant.Kind(body: "grant_type=authorization_code&code=SplxlOBeZQQYbYS6WxSbIA")
                == .authorizationCode
        )
        #expect(try Authorization.Grant.Kind(body: "grant_type=client_credentials") == .clientCredentials)
        #expect(
            try Authorization.Grant.Kind(body: "grant_type=refresh_token&refresh_token=tGzv3JOkF0XG5Qx2TlKWIA")
                == .refreshToken
        )
        #expect(try Authorization.Grant.Kind("password").rawValue == "password")
        #expect(try Authorization.Grant.Kind("Refresh_Token") != .refreshToken)
    }

    @Test(.tags(.`section A.10`, .`rule grant-name`, .`rule grant-type`))
    func `A.10 a grant type that is missing, repeated or outside the grammar is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("grant_type")) {
            try Authorization.Grant.Kind(body: "grant_type=&code=a")
        }
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("grant_type")) {
            try Authorization.Grant.Kind(body: "grant_type=a&grant_type=b")
        }
        #expect(throws: IETF.RFC.`6749`.Error.self) { try Authorization.Grant.Kind("a b") }
        #expect(throws: IETF.RFC.`6749`.Error.self) { try Authorization.Grant.Kind("") }
    }

    @Test(.tags(.`section 2.2`, .`section A.1`, .`section A.2`, .`rule client-id`, .`rule client-secret`))
    func `A.1 and A.2 an empty client identifier and an empty secret are values`() throws {
        let client = IETF.RFC.`6749`.Client.Password(identifier: try .init(""), secret: try .init(""))
        #expect(client.identifier.description.isEmpty)
        #expect(try client.secret == .init(""))
        #expect(try IETF.RFC.`6749`.Client.Password(basic: client.basic) == client)
    }

    @Test(.tags(.`section 8.5`, .`section A.7`, .`rule error`, .`rule error-char`), arguments: ["a\"b", "a\\b", "a\nb", "caf\u{E9}"])
    func `A.7 and A.8 an error and its description hold NQSCHAR only`(value: String) {
        #expect(throws: IETF.RFC.`6749`.Error.self) { try Authorization.Error.Code(value) }
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Token.Error.Code(value) }
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try Authorization.Error(code: .accessDenied, description: value)
        }
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`6749`.Token.Error(code: .invalidGrant, description: value)
        }
    }

    @Test(arguments: ["a\tb", "a\nb", "a\u{7F}", "caf\u{E9}"])
    func `A.12 and A.17 an access token and a refresh token hold VSCHAR only`(value: String) {
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Token.Access(value) }
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Token.Refresh(value) }
    }

    @Test(.tags(.`section A.9`, .`rule error-uri`))
    func `A.9 an error URI may be a relative reference`() throws {
        let error = try IETF.RFC.`6749`.Token.Error(
            decoding: Array(utf8: #"{"error":"invalid_grant","error_uri":"/errors/invalid_grant"}"#)
        )
        #expect(error.uri?.value == "/errors/invalid_grant")
    }

    @Test(.tags(.`section A.9`, .`rule error-uri`), arguments: ["a b", "a\\\"b", "caf\u{E9}"])
    func `A.9 an error URI with a space, a quotation mark or a non-ASCII letter is refused`(escaped: String) {
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`6749`.Token.Error(
                decoding: Array(utf8: "{\"error\":\"invalid_grant\",\"error_uri\":\"\(escaped)\"}")
            )
        }
    }

    @Test(.tags(.`section B`))
    func `appendix B the example value is written and read`() throws {
        let request = try IETF.RFC.`6749`.Client.Request(
            extensions: [.init(name: "value", value: Self.appendix)]
        )
        #expect(request.body == "grant_type=client_credentials&value=+%25%26%2B%C2%A3%E2%82%AC")
        #expect(try IETF.RFC.`6749`.Client.Request(body: request.body) == request)
    }

    @Test(.tags(.`section 1.9`))
    func `1.9 and erratum 5708 extensions are kept twice and their names are case sensitive`() throws {
        let body = "grant_type=client_credentials&audience=a&audience=b&Scope=c"
        let request = try IETF.RFC.`6749`.Client.Request(body: body)
        #expect(request.scope == nil)
        #expect(
            request.extensions == [
                .init(name: "audience", value: "a"),
                .init(name: "audience", value: "b"),
                .init(name: "Scope", value: "c"),
            ]
        )
        #expect(request.body == body)
    }

    @Test(.tags(.`section A.14`, .`rule expires-in`), arguments: ["-1", "1.5"])
    func `A.14 expires_in refuses a negative and a fractional number when read`(number: String) {
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`6749`.Token.Response(
                decoding: Array(utf8: "{\"access_token\":\"a\",\"token_type\":\"Bearer\",\"expires_in\":\(number)}")
            )
        }
    }

    @Test(.tags(.`section A.14`, .`rule expires-in`), arguments: [Duration.seconds(-1), Duration.milliseconds(1500)])
    func `A.14 expires_in refuses a negative and a fractional number when written`(lifetime: Duration) {
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`6749`.Token.Response(accessToken: .init("a"), tokenType: .bearer, expiresIn: lifetime)
        }
    }

    @Test(.tags(.`section A.14`, .`rule expires-in`))
    func `A.14 expires_in holds the largest 64-bit number of seconds and refuses a longer one`() throws {
        let longest = try IETF.RFC.`6749`.Token.Response(
            accessToken: .init("a"),
            tokenType: .bearer,
            expiresIn: .seconds(Int64.max)
        )
        #expect(
            String(decoding: longest.encoded(), as: UTF8.self)
                == #"{"access_token":"a","token_type":"Bearer","expires_in":9223372036854775807}"#
        )
        #expect(try IETF.RFC.`6749`.Token.Response(decoding: longest.encoded()) == longest)
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`6749`.Token.Response(
                accessToken: .init("a"),
                tokenType: .bearer,
                expiresIn: .seconds(Int64.max) + .seconds(1)
            )
        }
    }

    @Test(arguments: ["a\tb", "a\nb", "a\u{7F}", "caf\u{E9}"])
    func `A.2 a client secret holds VSCHAR only`(value: String) {
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Client.Secret(value) }
    }

    @Test(.tags(.`section 3.3`, .`section A.4`, .`rule scope`, .`rule scope-token`))
    func `A.4 a scope holds at least one token`() {
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Scope([]) }
    }

    @Test
    func `5.1 token types with other names are not equal`() throws {
        #expect(try IETF.RFC.`6749`.Token.Kind("mac") != .bearer)
    }
}
