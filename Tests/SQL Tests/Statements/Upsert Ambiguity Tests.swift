import SQL
import SQL_Macros
import Testing

@Selection
private struct Score {
    let points: Int
}

@Table
private struct Player {
    let id: Int
    var name = ""
    var score: Score = Score(points: 0)
}

private func upserted(_ select: some SQL.Query.Partial<String>) throws -> Bool {
    let insert = Player.insert {
        $0.name
    } select: {
        select
    } existing: {
        $0.id
    } doUpdate: { player, new in
        player.name = new.name
    }
    return try Numbered().render(insert.query).sql.contains("\nWHERE TRUE\nON CONFLICT")
}

@Suite struct `Upsert Ambiguity Tests` {
    @Test func `an upsert from a select that ends in its table gets a condition, so that ON CONFLICT is not read as a join`() throws {
        let plain = Player.select(\.name)
        let ordered = plain.order(by: \.id)
        #expect(try upserted(plain))
        #expect(try !upserted(ordered))
        #expect(try upserted(ordered.union(plain)))
        #expect(try !upserted(plain.union(ordered)))
        #expect(try upserted(plain.union(Player.none.select(\.name))))
        #expect(try !upserted(ordered.union(Player.none.select(\.name))))
    }

    @Test func `a select of values needs the condition only where it reads them from a list`() throws {
        #expect(try upserted(SQL.Select(SQL.Values { "a" })))
        #expect(try !upserted(SQL.Select("a")))
    }

    @Test func `a statement after common table expressions keeps the need of the condition`() throws {
        let insert = Player.insert {
            $0.score
        } select: {
            SQL.With {
                Player.select { Score.Columns(points: $0.score.points) }
            } query: {
                Score.all
            }
        } existing: {
            $0.id
        } doUpdate: { player, new in
            player.name = new.name
        }
        #expect(try Numbered().render(insert.query).sql.contains("\nWHERE TRUE\nON CONFLICT"))
    }
}
