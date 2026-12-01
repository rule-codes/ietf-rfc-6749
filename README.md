# ietf-rfc-6749

Use this package when a client signs people in with OAuth 2.0 through the authorization code grant, or when a server reads that grant's messages. Build the address you send the user to with `IETF.RFC.`6749`.Authorization.Request` and its `uri(endpoint:)`; read the redirect back with `IETF.RFC.`6749`.Authorization.Redirect`, which is either an `IETF.RFC.`6749`.Authorization.Response` with the code or an `IETF.RFC.`6749`.Authorization.Error`; send the code with `IETF.RFC.`6749`.Token.Request` and its `body`, authenticating with `IETF.RFC.`6749`.Client.Password` over HTTP Basic; read the answer with `IETF.RFC.`6749`.Token.Response` or, on an error status, `IETF.RFC.`6749`.Token.Error`. Malformed input throws `IETF.RFC.`6749`.Error`. The package covers no other grant and makes no HTTP requests. To send the access token, use swift-rfc-6750. PKCE (RFC 7636) adds its parameters through `extensions`.

## Laws

- Request and response parameters are encoded as `application/x-www-form-urlencoded` (RFC 6749 Appendix B) with the WHATWG form encoding: only ASCII letters, digits and `*-._` stay as they are, a space becomes `+`, and other bytes become `%` with uppercase hex. The RFC's own examples escape `.` as `%2E`; such input reads to the same values.
- Parameters are written in the RFC's order (`response_type`, `client_id`, `redirect_uri`, `scope`, `state` for the authorization request; `grant_type`, `code`, `redirect_uri`, `client_id` for the token request), then the `extensions` in the order given.
- Reading refuses a parameter the RFC defines for that message when it appears twice, as `repeatedParameter`. Parameters it does not define are kept in `extensions` in order, repeats included. A parameter with an empty value counts as absent.
- An extension may not use the name of a parameter the RFC defines for its message; such a value is refused as `repeatedParameter`.
- `uri(endpoint:)` keeps the endpoint's query and adds the parameters after it, and drops the endpoint's fragment.
- A `redirect_uri` must be absolute and have no fragment. It is written as the URI's text and read with RFC 3986.
- `IETF.RFC.`6749`.Authorization.Redirect` is an error when the redirect has an `error` parameter, and otherwise a response, which requires `code`. It does not compare `state` with the request; the caller must.
- `IETF.RFC.`6749`.Authorization.Request(query:)` refuses a `response_type` other than `code`, and `IETF.RFC.`6749`.Token.Request(body:)` a `grant_type` other than `authorization_code`.
- Values follow the grammar of RFC 6749 Appendix A: `client_id`, `client_secret`, `code`, `state`, `access_token` and `refresh_token` use printable ASCII (VSCHAR); `state`, `code` and the tokens may not be empty. `error` and `error_description` use printable ASCII without `"` and `\`. `token_type` uses letters, digits and `-._`.
- A scope is one or more scope tokens separated by one space. A token is printable ASCII without space, `"` and `\`. An empty scope, two spaces in a row, or a space at either end is refused. Tokens are kept in the order given.
- Error codes are open: the codes of sections 4.1.2.1 and 5.2 are static members, and any other code that meets the grammar is kept as written.
- `IETF.RFC.`6749`.Token.Kind` compares without regard to case, so `bearer` equals `.bearer`, and keeps the text as written.
- `IETF.RFC.`6749`.Client.Password` form-encodes the identifier and the secret before it makes the Basic credentials, as section 2.3.1 requires, and decodes them when it reads Basic credentials. `parameters` gives them as body parameters instead, which the RFC allows but does not recommend.
- Token responses and token error responses are JSON objects read and written with RFC 8259. A member that is `null` counts as absent. `access_token` and `token_type` are required, and `error` for an error response. `expires_in` must be a JSON integer of zero or more and is held as a `Duration` of whole seconds; a string such as `"3600"` is refused. Members the RFC does not define are kept in `extensions` in order and written after the defined ones.
- Writing a value and reading it back gives an equal value.
