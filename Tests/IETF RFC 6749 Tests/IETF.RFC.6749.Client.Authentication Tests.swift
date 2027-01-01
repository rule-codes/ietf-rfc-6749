import Byte
import IETF_RFC_6749
import Testing

@Suite
struct `IETF.RFC.6749.Client.Authentication Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
}

extension `IETF.RFC.6749.Client.Authentication Tests` {

    static let basic = "Basic czZCaGRSa3F0Mzo3RmpmcDBaQnIxS3REUmJuZlZkbUl3"

    static let refresh = "grant_type=refresh_token&refresh_token=tGzv3JOkF0XG5Qx2TlKWIA"

    static let authenticated = refresh + "&client_id=s6BhdRkqt3&client_secret=7Fjfp0ZBr1KtDRbnfVdmIw"

    static func password() throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`6749`.Client.Password {
        IETF.RFC.`6749`.Client.Password(
            identifier: try .init("s6BhdRkqt3"),
            secret: try .init("7Fjfp0ZBr1KtDRbnfVdmIw")
        )
    }

    static func refusal(of body: String, authorization: String? = nil) -> IETF.RFC.`6749`.Token.Error? {
        do throws(IETF.RFC.`6749`.Error) {
            _ = try IETF.RFC.`6749`.Client.Authentication(authorization: authorization, body: body)
            _ = try IETF.RFC.`6749`.Token.Refresh.Request(body: body)
            return nil
        } catch {
            return IETF.RFC.`6749`.Token.Error(refusing: error)
        }
    }
}

extension `IETF.RFC.6749.Client.Authentication Tests`.Unit {

    @Test(.tags(.`section 2.3.1`))
    func `2.3.1 client credentials are read from the body of the RFC refresh request`() throws {
        let body = `IETF.RFC.6749.Client.Authentication Tests`.authenticated
        let password = try `IETF.RFC.6749.Client.Authentication Tests`.password()
        #expect(try IETF.RFC.`6749`.Client.Password(body: body) == password)
        #expect(try IETF.RFC.`6749`.Client.Authentication(authorization: nil, body: body) == .body(password))
    }

    @Test(.tags(.`section 2.3.1`, .`section 3.2.1`))
    func `2.3.1 client credentials are written beside each request`() throws {
        let password = try `IETF.RFC.6749.Client.Authentication Tests`.password()
        let refresh = try IETF.RFC.`6749`.Token.Refresh.Request(refreshToken: .init("tGzv3JOkF0XG5Qx2TlKWIA"))
        #expect(try refresh.body(authenticating: password) == `IETF.RFC.6749.Client.Authentication Tests`.authenticated)
        let code = try IETF.RFC.`6749`.Token.Request(code: .init("abc"), clientID: password.identifier)
        #expect(
            try code.body(authenticating: password)
                == "grant_type=authorization_code&code=abc&client_id=s6BhdRkqt3&client_secret=7Fjfp0ZBr1KtDRbnfVdmIw"
        )
        #expect(
            try IETF.RFC.`6749`.Client.Request().body(authenticating: password)
                == "grant_type=client_credentials&client_id=s6BhdRkqt3&client_secret=7Fjfp0ZBr1KtDRbnfVdmIw"
        )
    }

    @Test(.tags(.`section 2.3`, .`section 2.3.1`, .`section 3.2.1`))
    func `2.3 the RFC Basic field is one method of authentication`() throws {
        let authentication = try IETF.RFC.`6749`.Client.Authentication(
            authorization: `IETF.RFC.6749.Client.Authentication Tests`.basic,
            body: `IETF.RFC.6749.Client.Authentication Tests`.refresh
        )
        #expect(authentication == .basic(try `IETF.RFC.6749.Client.Authentication Tests`.password()))
        #expect(authentication?.scheme == .basic)
    }

    @Test(.tags(.`section 2.3`))
    func `2.3 Basic beside a secret in the body is an invalid request`() {
        let refusal = `IETF.RFC.6749.Client.Authentication Tests`.refusal(
            of: `IETF.RFC.6749.Client.Authentication Tests`.authenticated,
            authorization: `IETF.RFC.6749.Client.Authentication Tests`.basic
        )
        #expect(refusal?.code == .invalidRequest)
    }

    @Test(
        .tags(.`section 5.2`),
        arguments: [
            "refresh_token=abc",
            "grant_type=refresh_token",
            "grant_type=refresh_token&refresh_token=a&refresh_token=b",
            "grant_type=refresh_token&refresh_token=%C3%A9",
            "grant_type=a%20b&refresh_token=abc",
        ]
    )
    func `5.2 a missing, repeated or malformed parameter is an invalid request`(body: String) {
        #expect(`IETF.RFC.6749.Client.Authentication Tests`.refusal(of: body)?.code == .invalidRequest)
    }

    @Test(.tags(.`section 5.2`))
    func `5.2 another grant type is unsupported and a malformed scope is invalid`() {
        #expect(
            `IETF.RFC.6749.Client.Authentication Tests`.refusal(of: "grant_type=password")?.code == .unsupportedGrantType
        )
        #expect(
            `IETF.RFC.6749.Client.Authentication Tests`.refusal(
                of: `IETF.RFC.6749.Client.Authentication Tests`.refresh + "&scope=a++b"
            )?.code == .invalidScope
        )
    }

    @Test(.tags(.`section 5.1`, .`section 5.2`))
    func `5.2 the status is 400, and 401 with a challenge when an invalid client used Authorization`() throws {
        let client = try IETF.RFC.`6749`.Token.Error(code: .invalidClient)
        let challenge = try IETF.RFC.`9110`.Authentication.Challenge(scheme: .basic, realm: "token")
        #expect(client.status() == .badRequest)
        #expect(client.status(challenge: challenge) == .unauthorized)
        #expect(
            client.fields(challenge: challenge).last
                == .init(name: .wwwAuthenticate, value: try .init("Basic realm=\"token\""))
        )
        let request = try IETF.RFC.`6749`.Token.Error(code: .invalidRequest)
        #expect(request.status(challenge: challenge) == .badRequest)
        #expect(request.fields(challenge: challenge) == request.fields())
        #expect(IETF.RFC.`6749`.Token.Response.status == .ok)
    }

    @Test(.tags(.`section 5.1`, .`section 5.2`))
    func `5.1 and 5.2 both answers carry the header fields of the RFC example`() throws {
        let expected: [IETF.RFC.`9110`.Field] = [
            .init(name: .contentType, value: try .init("application/json;charset=UTF-8")),
            .init(name: .cacheControl, value: try .init("no-store")),
            .init(name: .pragma, value: try .init("no-cache")),
        ]
        #expect(IETF.RFC.`6749`.Token.Response.fields == expected)
        #expect(try IETF.RFC.`6749`.Token.Error(code: .invalidRequest).fields() == expected)
        #expect(IETF.RFC.`6749`.Token.Error.contentType == IETF.RFC.`6749`.Token.Response.contentType)
    }

    @Test
    func `8.2 an error keeps its extension parameters`() throws {
        let json = #"{"error":"invalid_request","example_parameter":"example_value"}"#
        let error = try IETF.RFC.`6749`.Token.Error(decoding: Array(utf8: json))
        #expect(error.extensions == ["example_parameter": "example_value"])
        #expect(try IETF.RFC.`6749`.Token.Error(decoding: error.encoded()) == error)
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("error")) {
            try IETF.RFC.`6749`.Token.Error(code: .invalidRequest, extensions: ["error": "x"])
        }
    }

    @Test(
        .tags(.`section 5.2`),
        arguments: [
            IETF.RFC.`6749`.Token.Error.Code.invalidClient, .unauthorizedClient, .unsupportedGrantType, .invalidScope,
        ]
    )
    func `5.2 each error code is written and read`(code: IETF.RFC.`6749`.Token.Error.Code) throws {
        let error = try IETF.RFC.`6749`.Token.Error(code: code)
        #expect(String(decoding: error.encoded(), as: UTF8.self) == #"{"error":"\#(code.rawValue)"}"#)
        #expect(try IETF.RFC.`6749`.Token.Error(decoding: error.encoded()).code == code)
    }
}

extension `IETF.RFC.6749.Client.Authentication Tests`.`Edge Case` {

    @Test(.tags(.`section 2.3.1`))
    func `2.3.1 a client_id without client_secret is no password`() throws {
        let body = `IETF.RFC.6749.Client.Authentication Tests`.refresh + "&client_id=s6BhdRkqt3"
        #expect(try IETF.RFC.`6749`.Client.Password(body: body) == nil)
        #expect(try IETF.RFC.`6749`.Client.Authentication(authorization: nil, body: body) == nil)
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("client_id")) {
            try IETF.RFC.`6749`.Client.Password(body: "client_secret=x")
        }
    }

    @Test(.tags(.`section 2.3`))
    func `2.3 another client_id beside Basic, and a malformed Basic field, are refused`() {
        let other = `IETF.RFC.6749.Client.Authentication Tests`.refusal(
            of: `IETF.RFC.6749.Client.Authentication Tests`.refresh + "&client_id=other",
            authorization: `IETF.RFC.6749.Client.Authentication Tests`.basic
        )
        #expect(other?.code == .invalidRequest)
        let malformed = `IETF.RFC.6749.Client.Authentication Tests`.refusal(
            of: `IETF.RFC.6749.Client.Authentication Tests`.refresh,
            authorization: "Basic !!!!"
        )
        #expect(malformed?.code == .invalidClient)
    }

    @Test(.tags(.`section 3.2`))
    func `3.2 credentials the request already holds otherwise are not written twice`() throws {
        let password = try `IETF.RFC.6749.Client.Authentication Tests`.password()
        let request = try IETF.RFC.`6749`.Client.Request(clientID: .init("other"))
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("client_id")) {
            try request.body(authenticating: password)
        }
    }

    @Test
    func `5.1 and 5.2 a repeated member the RFC defines is refused and another is not`() throws {
        let token = #""access_token":"a","token_type":"Bearer""#
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("access_token")) {
            try IETF.RFC.`6749`.Token.Response(decoding: Array(utf8: "{\(token),\"access_token\":\"b\"}"))
        }
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("error")) {
            try IETF.RFC.`6749`.Token.Error(decoding: Array(utf8: #"{"error":"a","error":"b"}"#))
        }
        let response = try IETF.RFC.`6749`.Token.Response(decoding: Array(utf8: "{\(token),\"x\":1,\"x\":2}"))
        #expect(response.accessToken.rawValue == "a")
    }

    @Test(.tags(.`section 2.3.2`))
    func `2.3.2 another scheme is named and its credentials are not read`() throws {
        let authentication = try IETF.RFC.`6749`.Client.Authentication(
            authorization: "Bearer mF_9.B5f-4.1JqM",
            body: `IETF.RFC.6749.Client.Authentication Tests`.refresh
        )
        #expect(authentication == .other(.bearer))
        #expect(authentication?.scheme == .bearer)
    }

    @Test
    func `2.3.1 credentials in the body use no HTTP scheme`() throws {
        let authentication = try IETF.RFC.`6749`.Client.Authentication(
            authorization: nil,
            body: `IETF.RFC.6749.Client.Authentication Tests`.authenticated
        )
        #expect(try #require(authentication).scheme == nil)
    }

    @Test
    func `2.3.1 a Basic field that decodes to an identifier outside the grammar is an invalid client`() throws {
        let basic = try IETF.RFC.`7617`.Basic(userID: "caf%C3%A9", password: "secret")
        let refusal = `IETF.RFC.6749.Client.Authentication Tests`.refusal(
            of: `IETF.RFC.6749.Client.Authentication Tests`.refresh,
            authorization: basic.authorizationHeaderValue()
        )
        #expect(refusal?.code == .invalidClient)
    }

    @Test
    func `2.3 more than one method of authentication is named as the cause`() {
        #expect(
            IETF.RFC.`6749`.Error.multipleAuthentication.description
                == "More than one method of client authentication is used"
        )
    }
}
