import Byte
import IETF_RFC_6749
import Testing

@Suite
struct `IETF.RFC.6749 Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
}

extension `IETF.RFC.6749 Tests` {

    static func uri(_ string: String) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        try IETF.RFC.`3986`.URI(string)
    }

    static func text(_ bytes: [Byte]) -> String {
        String(decoding: bytes, as: UTF8.self)
    }
}

extension `IETF.RFC.6749 Tests`.Unit {

    @Test(.tags(.`section 4.1`, .`section 4.1.1`, .`section A.6`, .`rule redirect-uri`))
    func `4.1.1 authorization request is read from the RFC query`() throws {
        let request = try IETF.RFC.`6749`.Authorization.Request(
            query: "response_type=code&client_id=s6BhdRkqt3&state=xyz"
                + "&redirect_uri=https%3A%2F%2Fclient%2Eexample%2Ecom%2Fcb"
        )
        #expect(request.clientID.rawValue == "s6BhdRkqt3")
        #expect(request.state?.rawValue == "xyz")
        #expect(request.redirectURI?.value == "https://client.example.com/cb")
        #expect(request.scope == nil)
        #expect(request.extensions.isEmpty)
    }

    @Test(.tags(.`section 4.1.1`))
    func `4.1.1 authorization request is written into the endpoint URI`() throws {
        let request = try IETF.RFC.`6749`.Authorization.Request(
            clientID: .init("s6BhdRkqt3"),
            redirectURI: `IETF.RFC.6749 Tests`.uri("https://client.example.com/cb"),
            state: .init("xyz")
        )
        let uri = request.uri(endpoint: try `IETF.RFC.6749 Tests`.uri("https://server.example.com/authorize"))
        #expect(
            uri.value
                == "https://server.example.com/authorize?response_type=code&client_id=s6BhdRkqt3"
                + "&redirect_uri=https%3A%2F%2Fclient.example.com%2Fcb&state=xyz"
        )
        #expect(try IETF.RFC.`6749`.Authorization.Request(uri: uri) == request)
    }

    @Test(.tags(.`section 4.1`, .`section 4.1.2`))
    func `4.1.2 authorization response is read from the redirect`() throws {
        let redirect = try IETF.RFC.`6749`.Authorization.Redirect(
            uri: `IETF.RFC.6749 Tests`.uri("https://client.example.com/cb?code=SplxlOBeZQQYbYS6WxSbIA&state=xyz")
        )
        guard case .response(let response) = redirect else {
            Issue.record("expected an authorization response, got \(redirect)")
            return
        }
        #expect(response.code.rawValue == "SplxlOBeZQQYbYS6WxSbIA")
        #expect(response.state?.rawValue == "xyz")
        #expect(redirect.state == response.state)
        #expect(response.query == "code=SplxlOBeZQQYbYS6WxSbIA&state=xyz")
    }

    @Test(.tags(.`section 4.1.2.1`))
    func `4.1.2.1 error response is read from the redirect`() throws {
        let redirect = try IETF.RFC.`6749`.Authorization.Redirect(
            uri: `IETF.RFC.6749 Tests`.uri("https://client.example.com/cb?error=access_denied&state=xyz")
        )
        guard case .error(let error) = redirect else {
            Issue.record("expected an error response, got \(redirect)")
            return
        }
        #expect(error.code == .accessDenied)
        #expect(error.state?.rawValue == "xyz")
        #expect(error.description == nil)
        #expect(error.uri == nil)
        #expect(error.query == "error=access_denied&state=xyz")
    }

    @Test(.tags(.`section 2.3.1`, .`section 3.2`, .`section 4.1.3`))
    func `4.1.3 access token request body and Basic client authentication`() throws {
        let request = try IETF.RFC.`6749`.Token.Request(
            code: .init("SplxlOBeZQQYbYS6WxSbIA"),
            redirectURI: `IETF.RFC.6749 Tests`.uri("https://client.example.com/cb")
        )
        #expect(
            request.body
                == "grant_type=authorization_code&code=SplxlOBeZQQYbYS6WxSbIA"
                + "&redirect_uri=https%3A%2F%2Fclient.example.com%2Fcb"
        )
        #expect(IETF.RFC.`6749`.Token.Request.contentType == "application/x-www-form-urlencoded")

        let client = IETF.RFC.`6749`.Client.Password(identifier: try .init("s6BhdRkqt3"), secret: try .init("gX1fBat3bV"))
        #expect(client.authorizationHeaderValue() == "Basic czZCaGRSa3F0MzpnWDFmQmF0M2JW")
    }

    @Test(.tags(.`section 4.1`, .`section 4.1.3`, .`section A.6`, .`rule redirect-uri`))
    func `4.1.3 access token request is read from the RFC body`() throws {
        let request = try IETF.RFC.`6749`.Token.Request(
            body: "grant_type=authorization_code&code=SplxlOBeZQQYbYS6WxSbIA"
                + "&redirect_uri=https%3A%2F%2Fclient%2Eexample%2Ecom%2Fcb"
        )
        #expect(request.code.rawValue == "SplxlOBeZQQYbYS6WxSbIA")
        #expect(request.redirectURI?.value == "https://client.example.com/cb")
        #expect(request.clientID == nil)

        let basic = try IETF.RFC.`7617`.Basic("Basic czZCaGRSa3F0MzpnWDFmQmF0M2JW")
        let client = try IETF.RFC.`6749`.Client.Password(basic: basic)
        #expect(client.identifier.rawValue == "s6BhdRkqt3")
        #expect(client.secret.rawValue == "gX1fBat3bV")
    }

    @Test(.tags(.`section 4.1`, .`section 4.1.4`, .`section 5`, .`section 5.1`))
    func `4.1.4 and 5.1 token response is read from the RFC JSON`() throws {
        let json = """
            {
              "access_token":"2YotnFZFEjr1zCsicMWpAA",
              "token_type":"example",
              "expires_in":3600,
              "refresh_token":"tGzv3JOkF0XG5Qx2TlKWIA",
              "example_parameter":"example_value"
            }
            """
        let response = try IETF.RFC.`6749`.Token.Response(decoding: Array(utf8: json))
        #expect(response.accessToken.rawValue == "2YotnFZFEjr1zCsicMWpAA")
        #expect(response.tokenType.rawValue == "example")
        #expect(response.expiresIn == .seconds(3600))
        #expect(response.refreshToken?.rawValue == "tGzv3JOkF0XG5Qx2TlKWIA")
        #expect(response.scope == nil)
        #expect(response.extensions.keys == ["example_parameter"])
        #expect(response.extensions["example_parameter"] == .string("example_value"))
    }

    @Test(.tags(.`section 5.1`))
    func `5.1 token response is written as JSON`() throws {
        let response = try IETF.RFC.`6749`.Token.Response(
            accessToken: .init("2YotnFZFEjr1zCsicMWpAA"),
            tokenType: .init("example"),
            expiresIn: .seconds(3600),
            refreshToken: .init("tGzv3JOkF0XG5Qx2TlKWIA"),
            extensions: ["example_parameter": "example_value"]
        )
        let text = `IETF.RFC.6749 Tests`.text(response.encoded())
        #expect(
            text
                == #"{"access_token":"2YotnFZFEjr1zCsicMWpAA","token_type":"example","expires_in":3600,"#
                + #""refresh_token":"tGzv3JOkF0XG5Qx2TlKWIA","example_parameter":"example_value"}"#
        )
        #expect(try IETF.RFC.`6749`.Token.Response(decoding: response.encoded()) == response)
        #expect(IETF.RFC.`6749`.Token.Response.contentType == "application/json;charset=UTF-8")
    }

    @Test(.tags(.`section 5`, .`section 5.2`))
    func `5.2 error response is read from and written as the RFC JSON`() throws {
        let json = """
            {
              "error":"invalid_request"
            }
            """
        let error = try IETF.RFC.`6749`.Token.Error(decoding: Array(utf8: json))
        #expect(error.code == .invalidRequest)
        #expect(error.description == nil)
        #expect(error.uri == nil)
        #expect(`IETF.RFC.6749 Tests`.text(error.encoded()) == #"{"error":"invalid_request"}"#)
    }

    @Test(.tags(.`section 5.2`))
    func `5.2 error response carries its description and URI`() throws {
        let error = try IETF.RFC.`6749`.Token.Error(
            code: .invalidGrant,
            description: "The code has expired",
            uri: `IETF.RFC.6749 Tests`.uri("https://server.example.com/errors/invalid_grant")
        )
        let text = `IETF.RFC.6749 Tests`.text(error.encoded())
        #expect(
            text
                == #"{"error":"invalid_grant","error_description":"The code has expired","#
                + #""error_uri":"https://server.example.com/errors/invalid_grant"}"#
        )
        #expect(try IETF.RFC.`6749`.Token.Error(decoding: error.encoded()) == error)
    }
}

extension `IETF.RFC.6749 Tests`.Unit {

    @Test
    func `an error redirect with a description and URI is read`() throws {
        let redirect = try IETF.RFC.`6749`.Authorization.Redirect(
            uri: `IETF.RFC.6749 Tests`.uri(
                "https://client.example.com/cb?error=invalid_scope"
                    + "&error_description=The+scope+%27admin%27+is+unknown"
                    + "&error_uri=https%3A%2F%2Fserver.example.com%2Fhelp&state=af0ifjsldkj"
            )
        )
        guard case .error(let error) = redirect else {
            Issue.record("expected an error response, got \(redirect)")
            return
        }
        #expect(error.code == .invalidScope)
        #expect(error.description == "The scope 'admin' is unknown")
        #expect(error.uri?.value == "https://server.example.com/help")
        #expect(redirect.state?.rawValue == "af0ifjsldkj")
    }

    @Test(.tags(.`section 8.5`, .`section A.7`, .`rule error`, .`rule error-char`))
    func `an error code the RFC does not list is kept`() throws {
        let redirect = try IETF.RFC.`6749`.Authorization.Redirect(query: "error=interaction_required")
        guard case .error(let error) = redirect else {
            Issue.record("expected an error response, got \(redirect)")
            return
        }
        #expect(error.code.rawValue == "interaction_required")
        #expect(error.code != .accessDenied)
    }

    @Test(.tags(.`section 3.3`, .`section 4.1.1`, .`section A.4`, .`rule scope`, .`rule scope-token`))
    func `a scope with several values is written space-delimited and read back`() throws {
        let scope = try IETF.RFC.`6749`.Scope("openid email https://www.example.com/auth/calendar.readonly")
        #expect(scope.tokens.map(\.rawValue) == ["openid", "email", "https://www.example.com/auth/calendar.readonly"])
        #expect(scope.contains(try .init("email")))

        let request = try IETF.RFC.`6749`.Authorization.Request(
            clientID: .init("s6BhdRkqt3"),
            scope: scope,
            state: .init("xyz")
        )
        #expect(
            request.query
                == "response_type=code&client_id=s6BhdRkqt3"
                + "&scope=openid+email+https%3A%2F%2Fwww.example.com%2Fauth%2Fcalendar.readonly&state=xyz"
        )
        #expect(try IETF.RFC.`6749`.Authorization.Request(query: request.query).scope == scope)

        let response = try IETF.RFC.`6749`.Token.Response(
            decoding: Array(utf8: #"{"access_token":"a","token_type":"Bearer","scope":"read write"}"#)
        )
        #expect(response.scope?.tokens.map(\.rawValue) == ["read", "write"])
        #expect(response.tokenType == .bearer)
    }

    @Test(.tags(.`section 3.1`))
    func `the endpoint query is kept and its fragment dropped`() throws {
        let request = try IETF.RFC.`6749`.Authorization.Request(clientID: .init("abc"))
        let withQuery = request.uri(endpoint: try `IETF.RFC.6749 Tests`.uri("https://server.example.com/authorize?tenant=x"))
        #expect(withQuery.value == "https://server.example.com/authorize?tenant=x&response_type=code&client_id=abc")

        let withFragment = request.uri(endpoint: try `IETF.RFC.6749 Tests`.uri("https://server.example.com/authorize#top"))
        #expect(withFragment.value == "https://server.example.com/authorize?response_type=code&client_id=abc")
    }

    @Test(.tags(.`section 3.2.1`, .`section 8.2`, .`section A.18`, .`rule name-char`, .`rule param-name`))
    func `extension parameters are written after the defined ones and read back`() throws {
        let request = try IETF.RFC.`6749`.Authorization.Request(
            clientID: .init("s6BhdRkqt3"),
            state: .init("xyz"),
            extensions: [
                .init(name: "code_challenge", value: "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM"),
                .init(name: "code_challenge_method", value: "S256"),
            ]
        )
        #expect(
            request.query
                == "response_type=code&client_id=s6BhdRkqt3&state=xyz"
                + "&code_challenge=E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM&code_challenge_method=S256"
        )
        #expect(try IETF.RFC.`6749`.Authorization.Request(query: request.query) == request)

        let token = try IETF.RFC.`6749`.Token.Request(
            code: .init("SplxlOBeZQQYbYS6WxSbIA"),
            clientID: .init("s6BhdRkqt3"),
            extensions: [.init(name: "code_verifier", value: "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk")]
        )
        #expect(
            token.body
                == "grant_type=authorization_code&code=SplxlOBeZQQYbYS6WxSbIA&client_id=s6BhdRkqt3"
                + "&code_verifier=dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk"
        )
        #expect(try IETF.RFC.`6749`.Token.Request(body: token.body) == token)
    }

    @Test(.tags(.`section 2.3.1`))
    func `client credentials are form-encoded before Basic encoding`() throws {
        let client = IETF.RFC.`6749`.Client.Password(identifier: try .init("my client:1"), secret: try .init("p@ss/word"))
        #expect(client.basic.userID == "my+client%3A1")
        #expect(client.basic.password == "p%40ss%2Fword")
        #expect(try IETF.RFC.`6749`.Client.Password(basic: client.basic) == client)
        #expect(client.parameters.map(\.name) == ["client_id", "client_secret"])
    }

    @Test(.tags(.`section 8.1`, .`section A.13`, .`rule token-type`, .`rule type-name`))
    func `token type compares without regard to case`() throws {
        #expect(try IETF.RFC.`6749`.Token.Kind("bearer") == .bearer)
        #expect(try IETF.RFC.`6749`.Token.Kind("BEARER").hashValue == IETF.RFC.`6749`.Token.Kind.bearer.hashValue)
        #expect(try IETF.RFC.`6749`.Token.Kind("bearer").rawValue == "bearer")
    }

    @Test(.tags(.`section 3.1`))
    func `a parameter without a value is treated as omitted`() throws {
        let redirect = try IETF.RFC.`6749`.Authorization.Redirect(query: "code=abc&state=")
        #expect(redirect.state == nil)
    }
}

extension `IETF.RFC.6749 Tests`.`Edge Case` {

    @Test(.tags(.`section 3.1`))
    func `a repeated parameter is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("code")) {
            try IETF.RFC.`6749`.Authorization.Redirect(query: "code=a&code=b")
        }
    }

    @Test
    func `an extension that repeats a defined parameter is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("state")) {
            try IETF.RFC.`6749`.Authorization.Request(
                clientID: .init("abc"),
                extensions: [.init(name: "state", value: "x")]
            )
        }
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("scope")) {
            try IETF.RFC.`6749`.Token.Response(
                accessToken: .init("a"),
                tokenType: .bearer,
                extensions: ["scope": "read"]
            )
        }
    }

    @Test(.tags(.`section 4.1.2`))
    func `a redirect without code or error is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("code")) {
            try IETF.RFC.`6749`.Authorization.Redirect(query: "state=xyz")
        }
    }

    @Test(.tags(.`section 3.1.1`))
    func `a response type other than code is refused`() {
        #expect(throws: IETF.RFC.`6749`.Authorization.Request.Refusal.self) {
            try IETF.RFC.`6749`.Authorization.Request(query: "response_type=token&client_id=abc")
        }
    }

    @Test
    func `a grant type other than authorization_code is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`6749`.Token.Request(body: "grant_type=password&code=abc")
        }
    }

    @Test(.tags(.`section 3.1.2`, .`section A.6`, .`rule redirect-uri`))
    func `a redirect URI that is relative or has a fragment is refused`() throws {
        let relative = try `IETF.RFC.6749 Tests`.uri("/cb")
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`6749`.Authorization.Request(clientID: .init("abc"), redirectURI: relative)
        }
        let fragment = try `IETF.RFC.6749 Tests`.uri("https://client.example.com/cb#x")
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`6749`.Token.Request(code: .init("abc"), redirectURI: fragment)
        }
    }

    @Test(.tags(.`section 3.3`, .`section A.4`, .`rule scope`, .`rule scope-token`))
    func `a scope with an empty token or a forbidden character is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Scope("") }
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Scope("read  write") }
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Scope(#"read "write""#) }
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Scope.Token(#"a\b"#) }
    }

    @Test
    func `a value with a character outside VSCHAR is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.State("caf\u{E9}") }
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Authorization.Code("a\nb") }
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.State("") }
    }

    @Test(.tags(.`section 5.1`))
    func `token response JSON with a missing or mistyped member is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("token_type")) {
            try IETF.RFC.`6749`.Token.Response(decoding: Array(utf8: #"{"access_token":"a"}"#))
        }
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`6749`.Token.Response(decoding: Array(utf8: #"{"access_token":1,"token_type":"Bearer"}"#))
        }
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`6749`.Token.Response(
                decoding: Array(utf8: #"{"access_token":"a","token_type":"Bearer","expires_in":"3600"}"#)
            )
        }
        #expect(throws: IETF.RFC.`6749`.Error.notAnObject) {
            try IETF.RFC.`6749`.Token.Response(decoding: Array(utf8: "[]"))
        }
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`6749`.Token.Response(decoding: Array(utf8: "{"))
        }
    }
}

extension `IETF.RFC.6749 Tests`.Unit {

    @Test
    func `each value writes the wire text it was read from`() throws {
        #expect(try IETF.RFC.`6749`.Authorization.Code("SplxlOBeZQQYbYS6WxSbIA").description == "SplxlOBeZQQYbYS6WxSbIA")
        #expect(try IETF.RFC.`6749`.Authorization.Error.Code("access_denied").description == "access_denied")
        #expect(try IETF.RFC.`6749`.Authorization.Response.Kind("token code").description == "token code")
        #expect(try IETF.RFC.`6749`.Client.Identifier("s6BhdRkqt3").description == "s6BhdRkqt3")
        #expect(try IETF.RFC.`6749`.Scope.Token("read").description == "read")
        #expect(try IETF.RFC.`6749`.Scope("read write").description == "read write")
        #expect(try IETF.RFC.`6749`.State("xyz").description == "xyz")
        #expect(try IETF.RFC.`6749`.Token.Access("2YotnFZFEjr1zCsicMWpAA").description == "2YotnFZFEjr1zCsicMWpAA")
        #expect(try IETF.RFC.`6749`.Token.Error.Code("invalid_grant").description == "invalid_grant")
        #expect(try IETF.RFC.`6749`.Token.Kind("Bearer").description == "Bearer")
        #expect(try IETF.RFC.`6749`.Token.Refresh("tGzv3JOkF0XG5Qx2TlKWIA").description == "tGzv3JOkF0XG5Qx2TlKWIA")
    }

    @Test
    func `a token response whose scope is empty states no scope`() throws {
        let sent = #"{"access_token":"a","token_type":"Bearer","expires_in":7200,"scope":""}"#

        #expect(try IETF.RFC.`6749`.Token.Response(decoding: Array(utf8: sent)).scope == nil)
    }

    @Test(.tags(.`section 5.1`))
    func `5.1 a token response writes its scope and reads it back`() throws {
        let response = try IETF.RFC.`6749`.Token.Response(
            accessToken: try .init("2YotnFZFEjr1zCsicMWpAA"),
            tokenType: .bearer,
            scope: try .init("read write")
        )
        #expect(try IETF.RFC.`6749`.Token.Response(decoding: response.encoded()) == response)
    }
}

extension `IETF.RFC.6749 Tests`.`Edge Case` {

    @Test
    func `a redirect or request URI without a query is refused`() throws {
        let uri = try `IETF.RFC.6749 Tests`.uri("https://client.example.com/cb")
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Authorization.Redirect(uri: uri) }
        #expect(throws: IETF.RFC.`6749`.Authorization.Request.Refusal.self) {
            try IETF.RFC.`6749`.Authorization.Request(uri: uri)
        }
    }
}

extension `IETF.RFC.6749 Tests`.Unit {

    @Test
    func `a response reads the same from bytes with and without contiguous storage`() throws {
        let bytes = Array(utf8: #"{"access_token":"a","token_type":"Bearer"}"#)
        #expect(
            try IETF.RFC.`6749`.Token.Response(decoding: bytes)
                == IETF.RFC.`6749`.Token.Response(decoding: bytes.lazy.map { $0 })
        )
    }
}

extension `IETF.RFC.6749 Tests`.Unit {

    static func refusal(_ query: String) throws -> IETF.RFC.`6749`.Authorization.Request.Refusal {
        let thrown = #expect(throws: IETF.RFC.`6749`.Authorization.Request.Refusal.self) {
            try IETF.RFC.`6749`.Authorization.Request(query: query)
        }
        return try #require(thrown)
    }

    @Test(
        .tags(.`section 3.1`, .`section 3.1.1`, .`section 4.1.2.1`),
        arguments: [
            ("client_id=c&state=xyz", "invalid_request"),
            ("response_type=code&client_id=c&state=xyz&scope=a&scope=b", "invalid_request"),
            ("response_type=code&response_type=code&client_id=c&state=xyz", "invalid_request"),
            ("response_type=token&client_id=c&state=xyz", "unsupported_response_type"),
            ("response_type=code&client_id=c&state=xyz&scope=read++write", "invalid_scope"),
        ]
    )
    func `4_1_2_1 a refused request gets an error response with its state`(query: String, code: String) throws {
        let response = try #require(try Self.refusal(query).response)
        #expect(response.code.rawValue == code)
        #expect(response.state?.rawValue == "xyz")
    }

    @Test(arguments: [
        "response_type=code&client_id=c&state=a&state=b",
        "response_type=code&client_id=c&state=caf%C3%A9",
    ])
    func `4_1_2_1 a state that cannot be read is left out of the error response`(query: String) throws {
        let response = try #require(try Self.refusal(query).response)
        #expect(response.code == .invalidRequest)
        #expect(response.state == nil)
    }

    @Test(
        .tags(.`section 3.1.2.4`, .`section 4.1.2.1`),
        arguments: [
            "response_type=code&state=xyz",
            "response_type=code&client_id=caf%C3%A9",
            "response_type=code&client_id=a&client_id=b",
            "response_type=token&client_id=c&redirect_uri=%2Fcb",
            "response_type=code&client_id=c&redirect_uri=https%3A%2F%2Fclient.example.com%2Fcb%23x",
            "response_type=code&client_id=c&redirect_uri=https%3A%2F%2Fa.example&redirect_uri=https%3A%2F%2Fb.example",
        ]
    )
    func `4_1_2_1 a bad client identifier or redirection URI gets no error response`(query: String) throws {
        #expect(try Self.refusal(query).response == nil)
    }

    @Test(.tags(.`section 4.1.2`, .`section 4.1.2.1`))
    func `4_1_2 and 4_1_2_1 the redirect of the RFC examples is written`() throws {
        let redirect = try `IETF.RFC.6749 Tests`.uri("https://client.example.com/cb")
        let response = try IETF.RFC.`6749`.Authorization.Response(
            code: .init("SplxlOBeZQQYbYS6WxSbIA"),
            state: .init("xyz")
        )
        #expect(
            response.uri(redirect: redirect).value
                == "https://client.example.com/cb?code=SplxlOBeZQQYbYS6WxSbIA&state=xyz"
        )
        let error = try IETF.RFC.`6749`.Authorization.Error(code: .accessDenied, state: .init("xyz"))
        #expect(
            error.uri(redirect: redirect).value == "https://client.example.com/cb?error=access_denied&state=xyz"
        )
    }

    @Test(.tags(.`section 3.1.2`))
    func `3_1_2 the query of the redirection URI is kept`() throws {
        let redirect = try `IETF.RFC.6749 Tests`.uri("https://client.example.com/cb?tenant=a%20b")
        let response = try IETF.RFC.`6749`.Authorization.Response(code: .init("abc"))
        #expect(response.uri(redirect: redirect).value == "https://client.example.com/cb?tenant=a%20b&code=abc")
        let error = try IETF.RFC.`6749`.Authorization.Error(code: .serverError)
        #expect(
            error.uri(redirect: redirect).value == "https://client.example.com/cb?tenant=a%20b&error=server_error"
        )
    }

    @Test
    func `8_2 an error redirect keeps its extension parameters`() throws {
        let query = "error=access_denied&state=xyz&iss=https%3A%2F%2Fserver.example.com"
        let redirect = try IETF.RFC.`6749`.Authorization.Redirect(query: query)
        guard case .error(let error) = redirect else {
            Issue.record("expected an error response, got \(redirect)")
            return
        }
        #expect(error.extensions == [.init(name: "iss", value: "https://server.example.com")])
        #expect(error.query == query)
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("state")) {
            try IETF.RFC.`6749`.Authorization.Error(code: .accessDenied, extensions: [.init(name: "state", value: "x")])
        }
    }

    @Test(
        .tags(.`section 4.1.2.1`),
        arguments: [
            (IETF.RFC.`6749`.Authorization.Error.Code.invalidRequest, "invalid_request"),
            (.unauthorizedClient, "unauthorized_client"),
            (.unsupportedResponseType, "unsupported_response_type"),
            (.serverError, "server_error"),
            (.temporarilyUnavailable, "temporarily_unavailable"),
        ]
    )
    func `4_1_2_1 each error code is written and read`(code: IETF.RFC.`6749`.Authorization.Error.Code, text: String) throws {
        let error = try IETF.RFC.`6749`.Authorization.Error(code: code)
        #expect(error.query == "error=" + text)
        #expect(try IETF.RFC.`6749`.Authorization.Redirect(query: error.query) == .error(error))
    }

    @Test(.tags(.`section 4.1.2.1`))
    func `4_1_2_1 an error redirect is written with its description and URI`() throws {
        let error = try IETF.RFC.`6749`.Authorization.Error(
            code: .invalidScope,
            description: "The scope is unknown",
            uri: `IETF.RFC.6749 Tests`.uri("https://server.example.com/help"),
            state: .init("xyz")
        )
        #expect(
            error.query
                == "error=invalid_scope&error_description=The+scope+is+unknown"
                + "&error_uri=https%3A%2F%2Fserver.example.com%2Fhelp&state=xyz"
        )
        #expect(try IETF.RFC.`6749`.Authorization.Redirect(query: error.query) == .error(error))
    }

    @Test(.tags(.`section 3.1`))
    func `3_1 an endpoint that ends in a question mark gets no second one`() throws {
        let request = try IETF.RFC.`6749`.Authorization.Request(clientID: .init("abc"))
        let uri = request.uri(endpoint: try `IETF.RFC.6749 Tests`.uri("https://server.example.com/authorize?"))
        #expect(uri.value == "https://server.example.com/authorize?response_type=code&client_id=abc")
    }

    @Test
    func `a token answer reads the same from octets and from their bit patterns`() throws {
        let response = #"{"access_token":"a","token_type":"Bearer"}"#
        #expect(try IETF.RFC.`6749`.Token.Response(decoding: response.utf8) == .init(decoding: Array(utf8: response)))
        let error = #"{"error":"invalid_grant"}"#
        #expect(try IETF.RFC.`6749`.Token.Error(decoding: error.utf8) == .init(decoding: Array(utf8: error)))
    }
}
