extension IETF.RFC.`6749`.Authorization {

    public enum Redirect: Hashable, Sendable {

        case response(Response)

        case error(IETF.RFC.`6749`.Authorization.Error)
    }
}

extension IETF.RFC.`6749`.Authorization.Redirect {

    public init(query: String) throws(IETF.RFC.`6749`.Error) {
        let form = try IETF.RFC.`6749`.Form(
            decoding: query,
            defined: IETF.RFC.`6749`.Authorization.Response.names
        )
        let state = try form.defined["state"].map { value throws(IETF.RFC.`6749`.Error) in
            try IETF.RFC.`6749`.State(value)
        }
        self =
            if let error = form.defined["error"] {
                .error(
                    try IETF.RFC.`6749`.Authorization.Error(
                        code: IETF.RFC.`6749`.Authorization.Error.Code(error),
                        description: form.defined["error_description"],
                        uri: form.defined["error_uri"].map { value throws(IETF.RFC.`6749`.Error) in
                            try IETF.RFC.`6749`.Grammar.uri(value, parameter: "error_uri")
                        },
                        state: state,
                        extensions: form.extensions
                    )
                )
            } else {
                .response(
                    try IETF.RFC.`6749`.Authorization.Response(
                        code: IETF.RFC.`6749`.Authorization.Code(form.required("code")),
                        state: state,
                        extensions: form.extensions
                    )
                )
            }
    }

    public init(uri: IETF.RFC.`3986`.URI) throws(IETF.RFC.`6749`.Error) {
        try self.init(query: uri.query?.rawValue ?? "")
    }

    public var state: IETF.RFC.`6749`.State? {
        switch self {
        case .response(let response): response.state
        case .error(let error): error.state
        }
    }
}
