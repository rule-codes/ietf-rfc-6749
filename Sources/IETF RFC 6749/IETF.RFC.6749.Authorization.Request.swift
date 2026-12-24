extension IETF.RFC.`6749`.Authorization {

    public struct Request: Hashable, Sendable {

        public let clientID: IETF.RFC.`6749`.Client.Identifier

        public let redirectURI: IETF.RFC.`3986`.URI?

        public let scope: IETF.RFC.`6749`.Scope?

        public let state: IETF.RFC.`6749`.State?

        public let extensions: [IETF.RFC.`6749`.Parameter]

        public init(
            clientID: IETF.RFC.`6749`.Client.Identifier,
            redirectURI: IETF.RFC.`3986`.URI? = nil,
            scope: IETF.RFC.`6749`.Scope? = nil,
            state: IETF.RFC.`6749`.State? = nil,
            extensions: [IETF.RFC.`6749`.Parameter] = []
        ) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`6749`.Form.check(extensions: extensions, against: Self.names)
            self.clientID = clientID
            self.redirectURI = try redirectURI.map { uri throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Grammar.redirectURI(uri)
            }
            self.scope = scope
            self.state = state
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`6749`.Authorization.Request {

    static let names: Set<String> = ["response_type", "client_id", "redirect_uri", "scope", "state"]

    public var parameters: [IETF.RFC.`6749`.Parameter] {
        var parameters = [
            IETF.RFC.`6749`.Authorization.Response.Kind.code.parameter("response_type"),
            clientID.parameter("client_id"),
        ]
        if let redirectURI {
            parameters.append(.init(name: "redirect_uri", value: redirectURI.value))
        }
        if let scope {
            parameters.append(scope.parameter("scope"))
        }
        if let state {
            parameters.append(state.parameter("state"))
        }
        return parameters + extensions
    }

    public var query: String {
        IETF.RFC.`6749`.Form.encode(parameters)
    }

    public func uri(endpoint: IETF.RFC.`3986`.URI) -> IETF.RFC.`3986`.URI {
        IETF.RFC.`6749`.Form.append(parameters, to: endpoint)
    }
}

extension IETF.RFC.`6749`.Authorization.Request {

    public init(query: String) throws(Refusal) {
        let form = IETF.RFC.`6749`.Form(reading: query, defined: Self.names)
        let clientID: IETF.RFC.`6749`.Client.Identifier
        let redirectURI: IETF.RFC.`3986`.URI?
        do throws(IETF.RFC.`6749`.Error) {
            for name in form.repeated where name == "client_id" || name == "redirect_uri" {
                throw .repeatedParameter(name)
            }
            clientID = try IETF.RFC.`6749`.Client.Identifier(form.required("client_id"))
            redirectURI = try form.defined["redirect_uri"].map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Grammar.redirectURI(IETF.RFC.`6749`.Grammar.uri(value, parameter: "redirect_uri"))
            }
        } catch {
            throw Refusal(cause: error, response: nil)
        }

        var state: IETF.RFC.`6749`.State?
        var stateError: IETF.RFC.`6749`.Error?
        if !form.repeated.contains("state"), let value = form.defined["state"] {
            do throws(IETF.RFC.`6749`.Error) {
                state = try IETF.RFC.`6749`.State(value)
            } catch {
                stateError = error
            }
        }
        func refusal(_ code: IETF.RFC.`6749`.Authorization.Error.Code, _ cause: IETF.RFC.`6749`.Error) -> Refusal {
            Refusal(cause: cause, response: .init(__unchecked: code, state: state))
        }

        if let name = form.repeated.first { throw refusal(.invalidRequest, .repeatedParameter(name)) }
        guard let responseType = form.defined["response_type"] else {
            throw refusal(.invalidRequest, .missingParameter("response_type"))
        }
        guard IETF.RFC.`6749`.Authorization.Response.Kind.code.isWritten(as: responseType) else {
            throw refusal(
                .unsupportedResponseType,
                .invalidParameter("response_type", reason: "must be 'code', found '\(responseType)'")
            )
        }
        if let stateError { throw refusal(.invalidRequest, stateError) }
        let scope: IETF.RFC.`6749`.Scope?
        do throws(IETF.RFC.`6749`.Error) {
            scope = try form.defined["scope"].map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Scope(value)
            }
        } catch {
            throw refusal(.invalidScope, error)
        }
        do throws(IETF.RFC.`6749`.Error) {
            try self.init(
                clientID: clientID,
                redirectURI: redirectURI,
                scope: scope,
                state: state,
                extensions: form.extensions
            )
        } catch {
            throw refusal(.invalidRequest, error)
        }
    }

    public init(uri: IETF.RFC.`3986`.URI) throws(Refusal) {
        try self.init(query: uri.query?.rawValue ?? "")
    }
}
