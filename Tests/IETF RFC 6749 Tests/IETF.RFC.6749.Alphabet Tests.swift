import Byte
import IETF_RFC_6749
import Testing

@Suite
struct `IETF.RFC.6749.Alphabet Tests` {
    private static let visible = Set(UInt8(0x20)...0x7E)
    private static let quotable = visible.subtracting([0x22, 0x5C])
    private static let letters = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789".utf8)

    private static func taken(_ read: (String) throws(IETF.RFC.`6749`.Error) -> Void) -> Set<UInt8> {
        Set(
            (UInt8(0)..<128).filter { byte in
                do throws(IETF.RFC.`6749`.Error) {
                    try read(String(Character(Unicode.Scalar(byte))))
                    return true
                } catch {
                    return false
                }
            }
        )
    }

    @Test(
        .tags(
            .`section 2.2`,
            .`section A`,
            .`section A.1`,
            .`section A.2`,
            .`section A.5`,
            .`section A.11`,
            .`section A.12`,
            .`section A.17`,
            .`rule NQCHAR`,
            .`rule NQSCHAR`,
            .`rule VSCHAR`,
            .`rule access-token`,
            .`rule client-id`,
            .`rule client-secret`,
            .`rule code`,
            .`rule refresh-token`,
            .`rule state`
        )
    )
    func `A.1, A.2, A.5, A.11, A.12 and A.17 hold every VSCHAR and nothing else`() {
        #expect(Self.taken { value throws(IETF.RFC.`6749`.Error) in _ = try IETF.RFC.`6749`.Client.Identifier(value) } == Self.visible)
        #expect(Self.taken { value throws(IETF.RFC.`6749`.Error) in _ = try IETF.RFC.`6749`.Client.Secret(value) } == Self.visible)
        #expect(Self.taken { value throws(IETF.RFC.`6749`.Error) in _ = try IETF.RFC.`6749`.State(value) } == Self.visible)
        #expect(Self.taken { value throws(IETF.RFC.`6749`.Error) in _ = try IETF.RFC.`6749`.Authorization.Code(value) } == Self.visible)
        #expect(Self.taken { value throws(IETF.RFC.`6749`.Error) in _ = try IETF.RFC.`6749`.Token.Access(value) } == Self.visible)
        #expect(Self.taken { value throws(IETF.RFC.`6749`.Error) in _ = try IETF.RFC.`6749`.Token.Refresh(value) } == Self.visible)
    }

    @Test(
        .tags(
            .`section 3.3`,
            .`section 8.5`,
            .`section A`,
            .`section A.4`,
            .`section A.7`,
            .`section A.8`,
            .`rule NQCHAR`,
            .`rule NQSCHAR`,
            .`rule VSCHAR`,
            .`rule error`,
            .`rule error-char`,
            .`rule error-description`,
            .`rule scope`,
            .`rule scope-token`
        )
    )
    func `A.4, A.7 and A.8 hold every NQCHAR or NQSCHAR and nothing else`() {
        #expect(Self.taken { value throws(IETF.RFC.`6749`.Error) in _ = try IETF.RFC.`6749`.Scope.Token(value) } == Self.quotable.subtracting([0x20]))
        #expect(Self.taken { value throws(IETF.RFC.`6749`.Error) in _ = try IETF.RFC.`6749`.Authorization.Error.Code(value) } == Self.quotable)
        #expect(Self.taken { value throws(IETF.RFC.`6749`.Error) in _ = try IETF.RFC.`6749`.Token.Error.Code(value) } == Self.quotable)
        #expect(
            Self.taken { value throws(IETF.RFC.`6749`.Error) in
                _ = try IETF.RFC.`6749`.Token.Error(code: .invalidRequest, description: value)
            } == Self.quotable
        )
        #expect(
            Self.taken { value throws(IETF.RFC.`6749`.Error) in
                _ = try IETF.RFC.`6749`.Authorization.Error(code: .invalidRequest, description: value)
            } == Self.quotable
        )
    }

    @Test(.tags(.`section 8.2`, .`section 8.4`, .`section A.3`, .`section A.18`, .`rule name-char`, .`rule param-name`, .`rule response-char`, .`rule response-name`, .`rule response-type`))
    func `A.3 and A.18 hold every character of a response name and a parameter name and nothing else`() {
        #expect(
            Self.taken { value throws(IETF.RFC.`6749`.Error) in _ = try IETF.RFC.`6749`.Authorization.Response.Kind(value) }
                == Self.letters.union("_".utf8)
        )
        #expect(
            Self.taken { value throws(IETF.RFC.`6749`.Error) in
                _ = try IETF.RFC.`6749`.Client.Request(extensions: [.init(name: value, value: "v")])
            } == Self.letters.union("-._".utf8)
        )
    }

    @Test(
        .tags(
            .`section 8.5`,
            .`section A.5`,
            .`section A.7`,
            .`section A.8`,
            .`section A.11`,
            .`section A.12`,
            .`section A.17`,
            .`rule access-token`,
            .`rule code`,
            .`rule error`,
            .`rule error-char`,
            .`rule error-description`,
            .`rule refresh-token`,
            .`rule state`
        )
    )
    func `A.5, A.7, A.8, A.11, A.12 and A.17 hold at least one character`() {
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.State("") }
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Authorization.Code("") }
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Token.Access("") }
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Token.Refresh("") }
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Token.Error.Code("") }
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`6749`.Token.Error(code: .invalidGrant, description: "") }
    }

    @Test(.tags(.`section 4.4.3`))
    func `4.4.3 the answer to client credentials is read without a refresh token`() throws {
        let json = """
            {
              "access_token":"2YotnFZFEjr1zCsicMWpAA",
              "token_type":"example",
              "expires_in":3600,
              "example_parameter":"example_value"
            }
            """
        let response = try IETF.RFC.`6749`.Token.Response(decoding: Array(utf8: json))
        #expect(response.refreshToken == nil)
        #expect(response.expiresIn == .seconds(3600))
        #expect(response.extensions == ["example_parameter": "example_value"])
    }

    @Test(.tags(.`section 5.1`))
    func `5.1 the order of the members does not matter`() throws {
        let one = #"{"access_token":"a","token_type":"Bearer","expires_in":60,"scope":"read"}"#
        let other = #"{"scope":"read","expires_in":60,"token_type":"Bearer","access_token":"a"}"#
        #expect(
            try IETF.RFC.`6749`.Token.Response(decoding: Array(utf8: one))
                == IETF.RFC.`6749`.Token.Response(decoding: Array(utf8: other))
        )
    }

    @Test(.tags(.`section 3.2`))
    func `3.2 a parameter without a value is omitted from a token request too`() throws {
        let request = try IETF.RFC.`6749`.Token.Request(body: "grant_type=authorization_code&code=a&client_id=&redirect_uri=&x=")
        #expect(request.clientID == nil)
        #expect(request.redirectURI == nil)
        #expect(request.extensions.isEmpty)
    }
}
