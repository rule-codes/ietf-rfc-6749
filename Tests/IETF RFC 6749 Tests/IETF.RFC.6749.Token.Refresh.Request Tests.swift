import IETF_RFC_6749
import Testing

@Suite
struct `IETF.RFC.6749.Token.Refresh.Request Tests` {

    @Test(.tags(.`section 6`))
    func `6 a refresh request is written as the RFC writes it, and read back`() throws {
        let request = try IETF.RFC.`6749`.Token.Refresh.Request(refreshToken: .init("tGzv3JOkF0XG5Qx2TlKWIA"))
        #expect(request.body == "grant_type=refresh_token&refresh_token=tGzv3JOkF0XG5Qx2TlKWIA")
        #expect(try IETF.RFC.`6749`.Token.Refresh.Request(body: request.body) == request)
    }

    @Test(.tags(.`section 6`))
    func `scope, client and extensions follow the token and come back`() throws {
        let request = try IETF.RFC.`6749`.Token.Refresh.Request(
            refreshToken: .init("r"),
            scope: .init("read write"),
            clientID: .init("app"),
            extensions: [.init(name: "resource", value: "https://api.example.com/")]
        )
        #expect(
            request.body
                == "grant_type=refresh_token&refresh_token=r&scope=read+write&client_id=app&resource=https%3A%2F%2Fapi.example.com%2F"
        )
        #expect(try IETF.RFC.`6749`.Token.Refresh.Request(body: request.body) == request)
        #expect(IETF.RFC.`6749`.Token.Refresh.Request.contentType == "application/x-www-form-urlencoded")
    }

    @Test
    func `another grant, a missing token and a repeated parameter are refused`() throws {
        let password = try IETF.RFC.`6749`.Authorization.Grant.Kind("password")
        #expect(throws: IETF.RFC.`6749`.Error.unsupportedGrantType(password)) {
            try IETF.RFC.`6749`.Token.Refresh.Request(body: "grant_type=password&refresh_token=r")
        }
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("refresh_token")) {
            try IETF.RFC.`6749`.Token.Refresh.Request(body: "grant_type=refresh_token")
        }
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("scope")) {
            try IETF.RFC.`6749`.Token.Refresh.Request(refreshToken: .init("r"), extensions: [.init(name: "scope", value: "x")])
        }
    }
}
