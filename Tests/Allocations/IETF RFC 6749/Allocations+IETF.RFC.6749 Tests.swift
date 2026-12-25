#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_6749
    import Testing

    extension Allocations {
        // CEILING: The scope keeps its tokens in one array.
        @Test
        func `IETF.RFC.6749.Scope.init(_:) keeps its tokens`() {
            Self.record("IETF.RFC.`6749`.Scope.init(_: String)", expected: 1) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(try IETF.RFC.`6749`.Scope("read"))
                } catch {}
            }
        }

        // CEILING: WHATWG.Form_URL_Encoded.Pairs percent-decodes each name and value into a string,
        //   and the form keeps its parameters in a dictionary.
        @Test
        func `IETF.RFC.6749.Authorization.Redirect.init(query:) parses the form`() {
            Self.record("IETF.RFC.`6749`.Authorization.Redirect.init(query:)", expected: 22) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(try IETF.RFC.`6749`.Authorization.Redirect(query: "code=abc&state=xyz"))
                } catch {}
            }
        }

        // CEILING: WHATWG.Form_URL_Encoded.Pairs percent-decodes each name and value into a string,
        //   and the form keeps its parameters in a dictionary.
        @Test
        func `IETF.RFC.6749.Authorization.Request.init(query:) parses the form`() {
            Self.record("IETF.RFC.`6749`.Authorization.Request.init(query:)", expected: 22) {
                do throws(IETF.RFC.`6749`.Authorization.Request.Refusal) {
                    Benchmark.consume(try IETF.RFC.`6749`.Authorization.Request(query: "response_type=code&client_id=c"))
                } catch {}
            }
        }

        // CEILING: WHATWG.Form_URL_Encoded.Pairs percent-decodes each name and value into a string,
        //   and the form keeps its parameters in a dictionary.
        @Test
        func `IETF.RFC.6749.Token.Request.init(body:) parses the form`() {
            Self.record("IETF.RFC.`6749`.Token.Request.init(body:)", expected: 24) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(try IETF.RFC.`6749`.Token.Request(body: "grant_type=authorization_code&code=abc"))
                } catch {}
            }
        }

        // CEILING: The parameters are one array, the pairs that WHATWG's serialize takes are another, and the text is a string.
        @Test
        func `IETF.RFC.6749.Authorization.Error.query writes the form`() {
            do throws(IETF.RFC.`6749`.Error) {
                let refusal = try IETF.RFC.`6749`.Authorization.Error(code: .invalidRequest)
                Self.record("IETF.RFC.`6749`.Authorization.Error.query", expected: 3) {
                    Benchmark.consume(refusal.query)
                }
            } catch {
                Issue.record("\(error)")
            }
        }

        // CEILING: The parameters are one array, the pairs that WHATWG's serialize takes are another, and the text is a string.
        @Test
        func `IETF.RFC.6749.Authorization.Request.query writes the form`() {
            do throws(IETF.RFC.`6749`.Error) {
                let request = try IETF.RFC.`6749`.Authorization.Request(clientID: IETF.RFC.`6749`.Client.Identifier("a"))
                Self.record("IETF.RFC.`6749`.Authorization.Request.query", expected: 3) {
                    Benchmark.consume(request.query)
                }
            } catch {
                Issue.record("\(error)")
            }
        }

        // CEILING: The parameters and the pairs that serialize takes are each one array; this short query fits in the string itself.
        @Test
        func `IETF.RFC.6749.Authorization.Response.query writes the form`() {
            do throws(IETF.RFC.`6749`.Error) {
                let response = try IETF.RFC.`6749`.Authorization.Response(code: IETF.RFC.`6749`.Authorization.Code("a"))
                Self.record("IETF.RFC.`6749`.Authorization.Response.query", expected: 2) {
                    Benchmark.consume(response.query)
                }
            } catch {
                Issue.record("\(error)")
            }
        }

        // CEILING: The form is written as for `query`, and the joined URI keeps its text and its parsed parts.
        @Test
        func `IETF.RFC.6749.Authorization.Error.uri(redirect:) builds a URI`() {
            do throws(IETF.RFC.`6749`.Error) {
                let refusal = try IETF.RFC.`6749`.Authorization.Error(code: .invalidRequest)
                let endpoint = IETF.RFC.`3986`.URI(unchecked: "a")
                Self.record("IETF.RFC.`6749`.Authorization.Error.uri(redirect:)", expected: 8) {
                    Benchmark.consume(refusal.uri(redirect: endpoint))
                }
            } catch {
                Issue.record("\(error)")
            }
        }

        // CEILING: The form is written as for `query`, and the joined URI keeps its text and its parsed parts.
        @Test
        func `IETF.RFC.6749.Authorization.Request.uri(endpoint:) builds a URI`() {
            do throws(IETF.RFC.`6749`.Error) {
                let request = try IETF.RFC.`6749`.Authorization.Request(clientID: IETF.RFC.`6749`.Client.Identifier("a"))
                let endpoint = IETF.RFC.`3986`.URI(unchecked: "a")
                Self.record("IETF.RFC.`6749`.Authorization.Request.uri(endpoint:)", expected: 8) {
                    Benchmark.consume(request.uri(endpoint: endpoint))
                }
            } catch {
                Issue.record("\(error)")
            }
        }

        // CEILING: The form is written as for `query`, and the joined URI keeps its text and its parsed parts.
        @Test
        func `IETF.RFC.6749.Authorization.Response.uri(redirect:) builds a URI`() {
            do throws(IETF.RFC.`6749`.Error) {
                let response = try IETF.RFC.`6749`.Authorization.Response(code: IETF.RFC.`6749`.Authorization.Code("a"))
                let endpoint = IETF.RFC.`3986`.URI(unchecked: "a")
                Self.record("IETF.RFC.`6749`.Authorization.Response.uri(redirect:)", expected: 5) {
                    Benchmark.consume(response.uri(redirect: endpoint))
                }
            } catch {
                Issue.record("\(error)")
            }
        }

        // CEILING: IETF RFC 7617 joins and encodes the credentials in arrays before it writes the header's string.
        @Test
        func `IETF.RFC.6749.Client.Password.authorizationHeaderValue() writes the header`() {
            do throws(IETF.RFC.`6749`.Error) {
                let password = IETF.RFC.`6749`.Client.Password(identifier: try IETF.RFC.`6749`.Client.Identifier("a"), secret: try IETF.RFC.`6749`.Client.Secret("a"))
                Self.record("IETF.RFC.`6749`.Client.Password.authorizationHeaderValue()", expected: 5) {
                    Benchmark.consume(password.authorizationHeaderValue())
                }
            } catch {
                Issue.record("\(error)")
            }
        }

        // CEILING: The parameters are one array, the pairs that WHATWG's serialize takes are another, and the text is a string.
        @Test
        func `IETF.RFC.6749.Client.Request.body writes the form`() {
            do throws(IETF.RFC.`6749`.Error) {
                let request = try IETF.RFC.`6749`.Client.Request()
                Self.record("IETF.RFC.`6749`.Client.Request.body", expected: 3) {
                    Benchmark.consume(request.body)
                }
            } catch {
                Issue.record("\(error)")
            }
        }

        // CEILING: The parameters are one array, the pairs that WHATWG's serialize takes are another, and the text is a string.
        @Test
        func `IETF.RFC.6749.Token.Request.body writes the form`() {
            do throws(IETF.RFC.`6749`.Error) {
                let request = try IETF.RFC.`6749`.Token.Request(code: IETF.RFC.`6749`.Authorization.Code("a"))
                Self.record("IETF.RFC.`6749`.Token.Request.body", expected: 3) {
                    Benchmark.consume(request.body)
                }
            } catch {
                Issue.record("\(error)")
            }
        }

        // CEILING: The parameters are one array, the pairs that WHATWG's serialize takes are another, and the text is a string.
        @Test
        func `IETF.RFC.6749.Token.Refresh.Request.body writes the form`() {
            do throws(IETF.RFC.`6749`.Error) {
                let request = try IETF.RFC.`6749`.Token.Refresh.Request(refreshToken: IETF.RFC.`6749`.Token.Refresh("a"))
                Self.record("IETF.RFC.`6749`.Token.Refresh.Request.body", expected: 3) {
                    Benchmark.consume(request.body)
                }
            } catch {
                Issue.record("\(error)")
            }
        }

        // CEILING: The client's parameters join a copy of the request's, which grows, and the form is written as for `body`.
        @Test
        func `IETF.RFC.6749.Client.Request.body(authenticating:) adds the client`() {
            do throws(IETF.RFC.`6749`.Error) {
                let request = try IETF.RFC.`6749`.Client.Request()
                let password = IETF.RFC.`6749`.Client.Password(identifier: try IETF.RFC.`6749`.Client.Identifier("a"), secret: try IETF.RFC.`6749`.Client.Secret("a"))
                Self.record("IETF.RFC.`6749`.Client.Request.body(authenticating:)", expected: 5) {
                    do throws(IETF.RFC.`6749`.Error) {
                        Benchmark.consume(try request.body(authenticating: password))
                    } catch {}
                }
            } catch {
                Issue.record("\(error)")
            }
        }

        // CEILING: The client's parameters join a copy of the request's, which grows, and the form is written as for `body`.
        @Test
        func `IETF.RFC.6749.Token.Request.body(authenticating:) adds the client`() {
            do throws(IETF.RFC.`6749`.Error) {
                let request = try IETF.RFC.`6749`.Token.Request(code: IETF.RFC.`6749`.Authorization.Code("a"))
                let password = IETF.RFC.`6749`.Client.Password(identifier: try IETF.RFC.`6749`.Client.Identifier("a"), secret: try IETF.RFC.`6749`.Client.Secret("a"))
                Self.record("IETF.RFC.`6749`.Token.Request.body(authenticating:)", expected: 4) {
                    do throws(IETF.RFC.`6749`.Error) {
                        Benchmark.consume(try request.body(authenticating: password))
                    } catch {}
                }
            } catch {
                Issue.record("\(error)")
            }
        }

        // CEILING: The client's parameters join a copy of the request's, which grows, and the form is written as for `body`.
        @Test
        func `IETF.RFC.6749.Token.Refresh.Request.body(authenticating:) adds the client`() {
            do throws(IETF.RFC.`6749`.Error) {
                let request = try IETF.RFC.`6749`.Token.Refresh.Request(refreshToken: IETF.RFC.`6749`.Token.Refresh("a"))
                let password = IETF.RFC.`6749`.Client.Password(identifier: try IETF.RFC.`6749`.Client.Identifier("a"), secret: try IETF.RFC.`6749`.Client.Secret("a"))
                Self.record("IETF.RFC.`6749`.Token.Refresh.Request.body(authenticating:)", expected: 4) {
                    do throws(IETF.RFC.`6749`.Error) {
                        Benchmark.consume(try request.body(authenticating: password))
                    } catch {}
                }
            } catch {
                Issue.record("\(error)")
            }
        }

        // CEILING: Names in another order are the same response type, so the names are sorted in an array.
        @Test
        func `IETF.RFC.6749.Authorization.Response.Kind.hash(into:) sorts the names`() {
            var hasher = Hasher()
            Self.record("IETF.RFC.`6749`.Authorization.Response.Kind.hash(into:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`6749`.Authorization.Response.Kind.code.hash(into: &hasher))
            }
        }

        // CEILING: Order and repetition do not tell scopes apart, so the tokens are hashed as a set.
        @Test
        func `IETF.RFC.6749.Scope.hash(into:) hashes the set of tokens`() {
            do throws(IETF.RFC.`6749`.Error) {
                let scope = try IETF.RFC.`6749`.Scope("a")
                var hasher = Hasher()
                Self.record("IETF.RFC.`6749`.Scope.hash(into:)", expected: 1) {
                    Benchmark.consume(scope.hash(into: &hasher))
                }
            } catch {
                Issue.record("\(error)")
            }
        }

        // CEILING: The JSON object that is returned keeps its members on the heap.
        @Test
        func `IETF.RFC.6749.Token.Error.json builds the object`() {
            let refusal = IETF.RFC.`6749`.Token.Error(refusing: .notAnObject)
            Self.record("IETF.RFC.`6749`.Token.Error.json", expected: 1) {
                Benchmark.consume(refusal.json)
            }
        }

        // CEILING: The JSON object is built, and then its bytes.
        @Test
        func `IETF.RFC.6749.Token.Error.encoded() writes the JSON`() {
            let refusal = IETF.RFC.`6749`.Token.Error(refusing: .notAnObject)
            Self.record("IETF.RFC.`6749`.Token.Error.encoded()", expected: 2) {
                Benchmark.consume(refusal.encoded())
            }
        }

        // CEILING: The JSON object that is returned keeps its members on the heap.
        @Test
        func `IETF.RFC.6749.Token.Response.json builds the object`() {
            do throws(IETF.RFC.`6749`.Error) {
                let response = try IETF.RFC.`6749`.Token.Response(accessToken: IETF.RFC.`6749`.Token.Access("a"), tokenType: .bearer)
                Self.record("IETF.RFC.`6749`.Token.Response.json", expected: 1) {
                    Benchmark.consume(response.json)
                }
            } catch {
                Issue.record("\(error)")
            }
        }

        // CEILING: The JSON object is built, and then its bytes.
        @Test
        func `IETF.RFC.6749.Token.Response.encoded() writes the JSON`() {
            do throws(IETF.RFC.`6749`.Error) {
                let response = try IETF.RFC.`6749`.Token.Response(accessToken: IETF.RFC.`6749`.Token.Access("a"), tokenType: .bearer)
                Self.record("IETF.RFC.`6749`.Token.Response.encoded()", expected: 2) {
                    Benchmark.consume(response.encoded())
                }
            } catch {
                Issue.record("\(error)")
            }
        }
    }
#endif
