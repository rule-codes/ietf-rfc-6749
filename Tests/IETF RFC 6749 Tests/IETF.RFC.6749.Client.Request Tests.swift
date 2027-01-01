import IETF_RFC_6749
import Testing

@Suite
struct `IETF.RFC.6749.Client.Request Tests` {

    @Test(.tags(.`section 4.4`, .`section 4.4.2`))
    func `4.4.2 a client credentials request is written as the RFC writes it, and read back`() throws {
        let request = try IETF.RFC.`6749`.Client.Request()
        #expect(request.body == "grant_type=client_credentials")
        #expect(try IETF.RFC.`6749`.Client.Request(body: request.body) == request)
    }

    @Test(.tags(.`section 4.4.2`))
    func `scope, client and extensions follow the grant and come back`() throws {
        let request = try IETF.RFC.`6749`.Client.Request(
            scope: .init("read write"),
            clientID: .init("app"),
            extensions: [.init(name: "client_secret", value: "s")]
        )
        #expect(request.body == "grant_type=client_credentials&scope=read+write&client_id=app&client_secret=s")
        #expect(try IETF.RFC.`6749`.Client.Request(body: request.body) == request)
        #expect(IETF.RFC.`6749`.Client.Request.contentType == "application/x-www-form-urlencoded")
    }

    @Test(.tags(.`section 3.2`))
    func `another grant and a repeated parameter are refused`() throws {
        let password = try IETF.RFC.`6749`.Authorization.Grant.Kind("password")
        #expect(throws: IETF.RFC.`6749`.Error.unsupportedGrantType(password)) {
            try IETF.RFC.`6749`.Client.Request(body: "grant_type=password")
        }
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("client_id")) {
            try IETF.RFC.`6749`.Client.Request(extensions: [.init(name: "client_id", value: "x")])
        }
    }
}
