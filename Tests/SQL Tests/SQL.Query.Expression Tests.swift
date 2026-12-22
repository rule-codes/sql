#if Tagged
    import SQL
    import Tagged
    import Testing

    @Suite struct `SQL.Query.Expression Tests` {
        enum Order {}

        @Test func `a tagged column compares with an untagged one, as the same SQL`() {
            let tagged = SQL.Expression("\"orders\".\"id\"", as: Tagged<Order, Int>.self)
            let plain = SQL.Expression("\"lines\".\"order\"", as: Int.self)

            #expect(tagged.untagged().fragment == tagged.fragment)
            let typed = SQL.Expression(tagged.fragment, as: Int.self)
            #expect(tagged.untagged().eq(plain).fragment == typed.eq(plain).fragment)
        }
    }
#endif
