# ietf-rfc-6749

Use this package when a client signs people in with OAuth 2.0 through the authorization code grant, or when a server reads that grant's messages.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-6749", branch: "main")`
- `.product(name: "IETF RFC 6749", package: "ietf-rfc-6749")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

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

- The implicit grant (4.2), its request, its response and its error in the fragment: obsolete. RFC 9700 section 2.1.2 advises against it, and the authorization code grant replaces it.
- The resource owner password credentials grant (4.3, A.15, A.16): obsolete. RFC 9700 section 2.4 says it must not be used.
- Client registration and client types (2, 2.1): `ietf-rfc-7591`, whose method `none` is the public client.
- Finding the endpoints (3.1, 3.2): `ietf-rfc-8414`.
- Using an access token and the errors of a resource server (7): `ietf-rfc-6750`. Refusing a token type that is not understood: `oauth`.
- The messages of extension grants (4.5): `ietf-rfc-7521`, `ietf-rfc-7523`, `ietf-rfc-8628` and `ietf-rfc-8693`.
- TLS (1.6, 3.1.2.1, 10.8, 10.9): advice this package cannot carry out. `oauth` refuses an endpoint without https, except on the own machine.
- Values that cannot be guessed, and matching `state` against forgery (10.10, 10.12): `secret` and `oauth`.
- Comparing redirection URIs as text (3.1.2.3, 4.1.3): the URI of `ietf-rfc-3986` keeps the text as given.
- What an authorization server decides from what it stored (3.1.2.2 to 3.1.2.4, 3.3, 4.1.2, 4.1.3, 6, 10.2 to 10.6): registered URIs, codes that are short-lived and used once, tokens bound to a client, the scope granted, rotation and revocation. It belongs to an authorization server.
- Advice on browsers, native apps, scripts, phishing, framing and storage (3.1.2.5, 9, 10.1, 10.7, 10.11, 10.13 to 10.16): advice this package cannot carry out.
- The procedures and templates of the IANA registries (11): advice for registrars. The registered names are in the types.
