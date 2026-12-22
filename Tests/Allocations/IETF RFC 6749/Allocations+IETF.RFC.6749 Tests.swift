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

        // CEILING: WHATWG.Form_URL_Encoded.parse splits and percent-decodes the query in arrays and strings,
        //   and the form keeps its parameters in a dictionary.
        @Test
        func `IETF.RFC.6749.Authorization.Redirect.init(query:) parses the form`() {
            Self.record("IETF.RFC.`6749`.Authorization.Redirect.init(query:)", expected: 22) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(try IETF.RFC.`6749`.Authorization.Redirect(query: "code=abc&state=xyz"))
                } catch {}
            }
        }

        // CEILING: WHATWG.Form_URL_Encoded.parse splits and percent-decodes the query in arrays and strings,
        //   and the form keeps its parameters in a dictionary.
        @Test
        func `IETF.RFC.6749.Authorization.Request.init(query:) parses the form`() {
            Self.record("IETF.RFC.`6749`.Authorization.Request.init(query:)", expected: 22) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(try IETF.RFC.`6749`.Authorization.Request(query: "response_type=code&client_id=c"))
                } catch {}
            }
        }

        // CEILING: WHATWG.Form_URL_Encoded.parse splits and percent-decodes the body in arrays and strings,
        //   and the form keeps its parameters in a dictionary.
        @Test
        func `IETF.RFC.6749.Token.Request.init(body:) parses the form`() {
            Self.record("IETF.RFC.`6749`.Token.Request.init(body:)", expected: 24) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(try IETF.RFC.`6749`.Token.Request(body: "grant_type=authorization_code&code=abc"))
                } catch {}
            }
        }
    }
#endif
