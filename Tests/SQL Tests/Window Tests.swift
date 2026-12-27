import Cardinal
import ISO_9075_2
import SQL
import SQL_Macros
import Testing

@Suite struct `Window Tests` {}

extension `Window Tests` {
    @Suite struct `Window ranking functions` {
        let score = Fixtures.Score.columns

        @Test func `an empty specification renders an empty window`() throws {
            #expect(try Numbered().render(SQL.Window.rowNumber().fragment).sql == "row_number() OVER ()")
            #expect(try Numbered().render(SQL.Window.rowNumber().over().fragment).sql == "row_number() OVER ()")
        }

        @Test func `an ordering renders inside the window`() throws {
            let rendering = try Numbered().render(
                SQL.Window.rank().over { $0.order(by: score.points.desc()) }.fragment
            )
            #expect(
                rendering
                    == ISO.`9075`.`2`.Rendering(
                        sql: #"rank() OVER (ORDER BY "scores"."points" DESC)"#,
                        values: []
                    )
            )
        }

        @Test func `a partition renders before the ordering`() throws {
            let rendering = try Numbered().render(
                SQL.Window.denseRank()
                    .over { $0.partition(by: score.playerID).order(by: score.points.desc()) }
                    .fragment
            )
            #expect(rendering.sql == #"dense_rank() OVER (PARTITION BY "scores"."playerID" ORDER BY "scores"."points" DESC)"#)
        }

        @Test func `distribution functions render their names`() throws {
            #expect(
                try Numbered().render(SQL.Window.percentRank().over { $0.order(by: score.points) }.fragment).sql
                    == #"percent_rank() OVER (ORDER BY "scores"."points")"#
            )
            #expect(
                try Numbered().render(SQL.Window.cumeDist().over { $0.order(by: score.points) }.fragment).sql
                    == #"cume_dist() OVER (ORDER BY "scores"."points")"#
            )
        }

        @Test func `ntile inlines its bucket count`() throws {
            let rendering = try Numbered().render(
                SQL.Window.ntile(4).over { $0.order(by: score.points.asc()) }.fragment
            )
            #expect(rendering.sql == #"ntile(4) OVER (ORDER BY "scores"."points" ASC)"#)
        }

        @Test func `a count or position of zero is written as asked, for the database to refuse`() throws {
            #expect(try Numbered().render(SQL.Window.ntile(0).fragment).sql == "ntile(0) OVER ()")
            #expect(try Numbered().render(score.points.nthValue(0).fragment).sql == #"nth_value("scores"."points", 0) OVER ()"#)
        }

        @Test func `a window function is selectable`() throws {
            let rendering = try Numbered().render(
                Fixtures.Score.select { ($0.id, SQL.Window.rowNumber().over()) }.query
            )
            #expect(rendering.sql == "SELECT \"scores\".\"id\", row_number() OVER ()\nFROM \"scores\"")
        }
    }
}

extension `Window Tests` {
    @Suite struct `Window value functions` {
        let price = Fixtures.Price.columns

        @Test func `lag inlines its offset`() throws {
            let rendering = try Numbered().render(
                price.price.lag().over { $0.order(by: price.day.asc()) }.fragment
            )
            #expect(
                rendering
                    == ISO.`9075`.`2`.Rendering(
                        sql: #"lag("stock_prices"."price", 1) OVER (ORDER BY "stock_prices"."day" ASC)"#,
                        values: []
                    )
            )
        }

        @Test func `lag binds its default`() throws {
            let rendering = try Numbered().render(
                price.price.lag(offset: 2, default: 0.0).over { $0.order(by: price.day.asc()) }.fragment
            )
            #expect(
                rendering
                    == ISO.`9075`.`2`.Rendering(
                        sql: #"lag("stock_prices"."price", 2, $1) OVER (ORDER BY "stock_prices"."day" ASC)"#,
                        values: [.double(0.0)]
                    )
            )
        }

        @Test func `lead renders its offset`() throws {
            let rendering = try Numbered().render(
                price.price.lead().over { $0.order(by: price.day.asc()) }.fragment
            )
            #expect(rendering.sql == #"lead("stock_prices"."price", 1) OVER (ORDER BY "stock_prices"."day" ASC)"#)
        }

        @Test func `first, last and nth values render their arguments`() throws {
            #expect(
                try Numbered().render(price.price.firstValue().over { $0.order(by: price.price.desc()) }.fragment).sql
                    == #"first_value("stock_prices"."price") OVER (ORDER BY "stock_prices"."price" DESC)"#
            )
            #expect(
                try Numbered().render(
                    price.price.lastValue()
                        .over { $0.partition(by: price.symbol).order(by: price.price.desc()) }
                        .fragment
                ).sql
                    == #"last_value("stock_prices"."price") OVER (PARTITION BY "stock_prices"."symbol" ORDER BY "stock_prices"."price" DESC)"#
            )
            #expect(
                try Numbered().render(price.price.nthValue(2).over { $0.order(by: price.price.desc()) }.fragment).sql
                    == #"nth_value("stock_prices"."price", 2) OVER (ORDER BY "stock_prices"."price" DESC)"#
            )
        }
    }
}

extension `Window Tests` {
    @Suite struct `Window frames` {
        let score = Fixtures.Score.columns

        @Test func `rows between two bounds`() throws {
            let rendering = try Numbered().render(
                SQL.Window.rowNumber()
                    .over {
                        $0.partition(by: score.playerID)
                            .order(by: score.id)
                            .rows(between: .unboundedPreceding, and: .currentRow)
                    }
                    .fragment
            )
            #expect(rendering.sql == #"row_number() OVER (PARTITION BY "scores"."playerID" ORDER BY "scores"."id" ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)"#)
        }

        @Test func `offsets render before their direction`() throws {
            let rendering = try Numbered().render(
                SQL.Window.rank()
                    .over { $0.order(by: score.id).rows(between: .preceding(2), and: .following(3)) }
                    .fragment
            )
            #expect(rendering.sql == #"rank() OVER (ORDER BY "scores"."id" ROWS BETWEEN 2 PRECEDING AND 3 FOLLOWING)"#)
        }

        @Test func `a single bound renders without between`() throws {
            let rendering = try Numbered().render(
                SQL.Window.rank().over { $0.order(by: score.id).rows(.preceding(5)) }.fragment
            )
            #expect(rendering.sql == #"rank() OVER (ORDER BY "scores"."id" ROWS 5 PRECEDING)"#)
        }

        @Test func `range and groups frames render their unit`() throws {
            #expect(
                try Numbered().render(
                    SQL.Window.rank()
                        .over { $0.order(by: score.id).range(between: .unboundedPreceding, and: .unboundedFollowing) }
                        .fragment
                ).sql
                    == #"rank() OVER (ORDER BY "scores"."id" RANGE BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)"#
            )
            #expect(
                try Numbered().render(
                    SQL.Window.rank().over { $0.order(by: score.points).groups(.currentRow) }.fragment
                ).sql
                    == #"rank() OVER (ORDER BY "scores"."points" GROUPS CURRENT ROW)"#
            )
        }

        @Test func `a frame without ordering renders alone`() throws {
            let rendering = try Numbered().render(
                SQL.Window.rowNumber()
                    .over { $0.framed(SQL.Window.Frame(.rows, from: .unboundedPreceding)) }
                    .fragment
            )
            #expect(rendering.sql == "row_number() OVER (ROWS UNBOUNDED PRECEDING)")
        }
    }
}

extension `Window Tests` {
    @Suite struct `Window aggregates` {
        let score = Fixtures.Score.columns

        @Test func `a shared aggregate runs over a window`() throws {
            let rendering = try Numbered().render(
                SQL.Window.Function(aggregate: score.points.sum())
                    .over { $0.partition(by: score.playerID).order(by: score.id) }
                    .fragment
            )
            #expect(rendering.sql.hasSuffix(#" OVER (PARTITION BY "scores"."playerID" ORDER BY "scores"."id")"#))
            #expect(rendering.sql.contains(#""scores"."points""#))
        }
    }
}

extension `Window Tests` {
    @Suite struct `Window frame exclusions` {
        let score = Fixtures.Score.columns

        @Test func `an exclusion renders after the frame`() throws {
            let rendering = try Numbered().render(
                SQL.Window.rank()
                    .over {
                        $0.order(by: score.id).rows(between: .preceding(1), and: .following(1), excluding: .currentRow)
                    }
                    .fragment
            )
            #expect(rendering.sql == #"rank() OVER (ORDER BY "scores"."id" ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING EXCLUDE CURRENT ROW)"#)
        }

        @Test(arguments: [(SQL.Window.Exclusion.group, "GROUP"), (.noOthers, "NO OTHERS")])
        func `a group of equals, or nothing, can be excluded`(exclusion: SQL.Window.Exclusion, name: String) throws {
            let rendering = try Numbered().render(
                SQL.Window.rank().over { $0.order(by: score.id).rows(.preceding(1), excluding: exclusion) }.fragment
            )
            #expect(rendering.sql == #"rank() OVER (ORDER BY "scores"."id" ROWS 1 PRECEDING EXCLUDE \#(name))"#)
        }

        @Test func `a zero offset is the current row`() throws {
            let rendering = try Numbered().render(
                SQL.Window.rank().over { $0.order(by: score.id).groups(.preceding(0), excluding: .ties) }.fragment
            )
            #expect(rendering.sql == #"rank() OVER (ORDER BY "scores"."id" GROUPS 0 PRECEDING EXCLUDE TIES)"#)
        }
    }
}

extension `Window Tests` {
    @Suite struct `Named windows` {
        @Test func `a select defines a window that functions reference by name`() throws {
            let rendering = try Numbered().render(
                Fixtures.Score
                    .select { ($0.id, SQL.Window.rank().over("by_points")) }
                    .window("by_points") { $0.partition(by: Fixtures.Score.columns.playerID).order(by: Fixtures.Score.columns.points.desc()) }
                    .query
            )
            #expect(
                rendering.sql == """
                    SELECT "scores"."id", rank() OVER "by_points"
                    FROM "scores"
                    WINDOW "by_points" AS (PARTITION BY "scores"."playerID" ORDER BY "scores"."points" DESC)
                    """
            )
        }

        @Test func `several windows render in definition order`() throws {
            let rendering = try Numbered().render(
                Fixtures.Score
                    .select { _ in SQL.Window.rowNumber().over("a") }
                    .window("a") { $0.order(by: Fixtures.Score.columns.id) }
                    .window("b") { $0 }
                    .query
            )
            #expect(rendering.sql.hasSuffix(#"WINDOW "a" AS (ORDER BY "scores"."id"), "b" AS ()"#))
        }
    }
}
