# ietf-rfc-6749

An independent implementation of IETF RFC 6749. Not affiliated with, endorsed by or certified by the IETF.

Use this package when a client signs people in with OAuth 2.0 through the authorization code grant, or when a server reads that grant's messages.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-6749", branch: "main")`
- `.product(name: "IETF RFC 6749", package: "ietf-rfc-6749")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 6749` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_6749

- `IETF.RFC.6749` (enum)
- `IETF.RFC.6749.Authorization` (enum)
- `IETF.RFC.6749.Authorization.Code` (struct)
- `IETF.RFC.6749.Authorization.Error` (struct)
- `IETF.RFC.6749.Authorization.Error.Code` (struct)
- `IETF.RFC.6749.Authorization.Grant` (enum)
- `IETF.RFC.6749.Authorization.Grant.Kind` (struct)
- `IETF.RFC.6749.Authorization.Redirect` (enum)
- `IETF.RFC.6749.Authorization.Request` (struct)
- `IETF.RFC.6749.Authorization.Request.Refusal` (struct)
- `IETF.RFC.6749.Authorization.Response` (struct)
- `IETF.RFC.6749.Authorization.Response.Kind` (struct)
- `IETF.RFC.6749.Client` (enum)
- `IETF.RFC.6749.Client.Authentication` (enum)
- `IETF.RFC.6749.Client.Identifier` (struct)
- `IETF.RFC.6749.Client.Password` (struct)
- `IETF.RFC.6749.Client.Request` (struct)
- `IETF.RFC.6749.Client.Secret` (struct)
- `IETF.RFC.6749.Error` (enum)
- `IETF.RFC.6749.Parameter` (struct)
- `IETF.RFC.6749.Scope` (struct)
- `IETF.RFC.6749.Scope.Token` (struct)
- `IETF.RFC.6749.State` (struct)
- `IETF.RFC.6749.Token` (enum)
- `IETF.RFC.6749.Token.Access` (struct)
- `IETF.RFC.6749.Token.Error` (struct)
- `IETF.RFC.6749.Token.Error.Code` (struct)
- `IETF.RFC.6749.Token.Kind` (struct)
- `IETF.RFC.6749.Token.Refresh` (struct)
- `IETF.RFC.6749.Token.Refresh.Request` (struct)
- `IETF.RFC.6749.Token.Request` (struct)
- `IETF.RFC.6749.Token.Response` (struct)

## Left out

- Sections 1, 1.1, 1.2, 1.3, 1.3.1, 1.3.4, 1.4, 1.5, 1.8, 4 and 4.4.1: advice that code cannot carry out. They explain the roles, the flow and the terms, and ask nothing of a program; the messages stand in sections 4 to 6.
- Sections 1.3.2, 4.2, 4.2.1, 4.2.2, 4.2.2.1 and 10.16: obsolete. The implicit grant: RFC 9700, section 2.1.2, advises against it, and the authorization code grant takes its place.
- Sections 1.3.3, 4.3, 4.3.1, 4.3.2, 4.3.3 and 10.7, appendices A.15 and A.16 and the rules `UNICODECHARNOCRLF`, `username` and `password`: obsolete. The grant with the password of the resource owner: RFC 9700, section 2.4, says that it must not be used.
- Sections 1.6, 3.1.2.1, 10.8 and 10.9: advice that code cannot carry out. They ask for TLS and for a check of the certificate. This package makes and reads the messages and opens no connection.
- Section 1.7: advice that code cannot carry out. It leaves the way to redirect a browser to the implementation. This package gives the URI to send it to.
- Sections 2 and 2.1: in another package: rule-codes/ietf-rfc-7591, which registers clients and whose method none is the public client
- Section 2.4: advice that code cannot carry out. It says that clients without a registration are beyond its scope.
- Section 3: advice that code cannot carry out. It names the three endpoints; what each takes and gives stands in sections 3.1 to 3.2.
- Sections 3.1.2.2, 3.1.2.3, 10.1, 10.2, 10.3, 10.4, 10.5, 10.6 and 10.15: advice that code cannot carry out. They say what an authorization server registers, compares, binds, expires and revokes. That rests on what the server has stored; this package holds no store.
- Sections 3.1.2.5, 9, 10, 10.11, 10.13 and 10.14: advice that code cannot carry out. They advise on web pages, browsers, native apps, phishing, framing and the cleaning of input. That each value read here is held to its grammar stands under Appendix A.
- Sections 7, 7.1 and 7.2: in another package: rule-codes/ietf-rfc-6750, which presents an access token to a resource server and holds its errors
- Sections 10.10 and 10.12: in another package: rule-codes/secret, which makes values that cannot be guessed, and rule-codes/oauth, which compares the state
- Sections 11.1, 11.1.1, 11.2, 11.2.1, 11.2.2, 11.3, 11.3.1, 11.3.2, 11.4 and 11.4.1: advice that code cannot carry out. They tell those who register names what to send to IANA. The names registered here stand in the messages of sections 4 to 6.
