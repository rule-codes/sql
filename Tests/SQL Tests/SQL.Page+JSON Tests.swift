#if JSON
    import JSON
    import SQL
    import Testing

    enum `SQL.Page JSON Tests` {}

    extension `SQL.Page JSON Tests` {
        @Suite struct Unit {
            @Test func `a page is its rows and whether more follow, and reads back as written`() throws {
                let page = SQL.Page(rows: ["a", "b"], more: true)
                let text = page.json.serialize()
                #expect(text == #"{"rows":["a","b"],"more":true}"#)
                #expect(try SQL.Page<String>.deserialize(page.json) == page)
            }
        }
    }
#endif
