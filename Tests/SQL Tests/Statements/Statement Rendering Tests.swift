import Cardinal
import ISO_9075_2
import SQL
import SQL_Macros
import Testing

private struct NoCase: SQL.Collation {
    typealias QueryValue = Never
    let name = "nocase"
}

private struct Bytewise: ISO.`9075`.`2`.Dialect {
    var codePointCollation: String { "BINARY" }

    func placeholder(_ position: Ordinal) -> String { "?" }
}

@Selection
private struct Titled {
    var id: Int
    var title: String
}

private struct Wrapping: SQL.Query.Representable, SQL.Query.Bindable, SQL.Query.Decodable {
    typealias QueryValue = Self
    let number: Int

    init(number: Int) { self.number = number }

    init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        self.init(number: try Int(decoder: &decoder))
    }

    var parameter: ISO.`9075`.`2`.Value { number.parameter }
}

private struct Short: SQL.Query.Select {
    typealias QueryValue = (Int, String)
    typealias From = Reminder
    typealias Joins = ()

    var _selectClauses: _SelectClauses { Reminder.select(\.id)._selectClauses }
    var query: ISO.`9075`.`2`.Fragment { select().query }
}

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

private func text(_ expression: some SQL.Query.Expression) throws -> String {
    try Numbered().render(expression.fragment).sql
}

extension Reminder {
    fileprivate static let finished = Reminder.where(\.isCompleted)
    fileprivate static var removed: SQL.Delete<Reminder, Reminder> { Reminder.delete().returning(\.self) }
}

@Suite struct `Statement Rendering Tests` {
    @Test func `a filter takes the filters and selects that its table names`() throws {
        #expect(try sql(Reminder.where { $0.id > 1 }.finished).hasSuffix("WHERE ((\"reminder\".\"id\") > ($1)) AND (\"reminder\".\"isCompleted\")"))
        #expect(try sql(Reminder.where { $0.id > 1 }.titled) == "SELECT \"reminder\".\"title\"\nFROM \"reminder\"\nWHERE ((\"reminder\".\"id\") > ($1))")
        #expect(try sql(Reminder.Draft.where { $0.title.eq("a") }.finished).hasSuffix("AND (\"reminder\".\"isCompleted\")"))
        let named = SQL.Where<Reminder>.finished
        #expect(try sql(named).hasSuffix("WHERE (\"reminder\".\"isCompleted\")"))
        #expect(try sql(Reminder.Draft.finished).hasSuffix("WHERE (\"reminder\".\"isCompleted\")"))
        let removed = try sql(Reminder.Draft.removed)
        #expect(removed == "DELETE FROM \"reminder\"\nRETURNING \"id\", \"title\", \"isCompleted\"")
        #expect(try sql(Reminder.all.offset(2)).hasSuffix(" OFFSET $1"))
    }

    @Test func `a select adds a column to those it has`() throws {
        let columns = "SELECT \"reminder\".\"id\", \"reminder\".\"title\"\nFROM \"reminder\""
        #expect(try sql(Reminder.select(\.id).select(\.title)) == columns)
        #expect(try sql(Reminder.select(\.id).select { $0.title }) == columns)
        let joined = Reminder.select(\.id).join(Subtask.all) { $0.id.eq($1.reminderID) }.select { $1.name }
        #expect(try sql(joined).hasPrefix("SELECT \"reminder\".\"id\", \"subtask\".\"name\"\n"))
    }

    @Test func `a select reads its columns from another source`() throws {
        var select = Reminder.select(\.title)
        #expect(select.tableReference == nil)
        select.tableReference = "\"elsewhere\""
        #expect(try sql(select) == "SELECT \"reminder\".\"title\"\nFROM \"elsewhere\"")
        #expect(select.tableReference != nil)
        #expect(try sql(select.select { $0.id }) == "SELECT \"reminder\".\"title\", \"reminder\".\"id\"\nFROM \"elsewhere\"")
    }

    @Test func `a select maps the columns it has`() throws {
        let one = Reminder.select(\.id).map { $0 + 1 }
        #expect(try sql(one) == "SELECT (\"reminder\".\"id\") + ($1)\nFROM \"reminder\"")
        let two = Reminder.select { ($0.id, $0.title) }.map { ($1, $0) }
        #expect(try sql(two) == "SELECT \"reminder\".\"title\", \"reminder\".\"id\"\nFROM \"reminder\"")
    }

    @Test func `a select of whole tables maps them`() throws {
        let joined = Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.star()
        let swapped = try sql(joined.map { reminder, subtask in (subtask, reminder) })
        #expect(swapped.hasPrefix("SELECT \"subtask\"."))
        #expect(swapped.contains(", \"reminder\".\"id\""))
        let added = try sql(Reminder.all.star().select { $0.title })
        #expect(added == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"reminder\".\"title\"\nFROM \"reminder\"")
    }

    @Test func `a select that states more values than its clauses have columns is refused when it is mapped`() {
        let pair = Short().select().map { ($1, $0) }
        #expect(throws: ISO.`9075`.`2`.Value.Failure("a selection has no column for one of its values")) { try sql(pair) }
    }

    @Test func `a common table expression can be materialized or not, and holds several tables`() throws {
        let statement = SQL.With {
            Reminder.finished.select { Titled.Columns(id: $0.id, title: $0.title) }.materialized()
            Reminder.finished.select { Titled.Columns(id: $0.id, title: $0.title) }.materialized(.notMaterialized)
            Reminder.finished.select { Titled.Columns(id: $0.id, title: $0.title) }
        } query: {
            Titled.select(\.id)
        }
        let rendered = try sql(statement)
        #expect(rendered.contains("AS MATERIALIZED ("))
        #expect(rendered.contains("AS NOT MATERIALIZED ("))
        #expect(rendered.split(separator: " AS ").count > 3)
        let every = SQL.With {
            Reminder.finished.select { Titled.Columns(id: $0.id, title: $0.title) }
        } query: {
            Titled.all
        }
        #expect(try sql(every).hasSuffix("SELECT \"titled\".\"id\", \"titled\".\"title\"\nFROM \"titled\""))
    }

    @Test func `a case adds a branch for a value and for one that can be absent`() throws {
        let note: String? = nil
        let absent = SQL.Case<Bool, String>().when(Reminder.columns.isCompleted, then: SQL.Expression("\(bind: note)", as: String?.self))
        #expect(try text(absent) == "CASE WHEN \"reminder\".\"isCompleted\" THEN $1 END")
        let wide = absent.when(Reminder.columns.id.eq(1), then: Reminder.columns.title).when(Reminder.columns.id.eq(2), then: absent)
        #expect(try text(wide).split(separator: "WHEN ").count == 5)
    }

    @Test func `text is compared in a collation`() throws {
        #expect(try text(Reminder.columns.title.collate(NoCase())) == #""reminder"."title" COLLATE "nocase""#)
        #expect(SQL.Collations.Named(NoCase()) == SQL.Collations.Named("nocase"))
    }

    @Test func `text is ordered by its bytes in the collation that each engine names in its own way`() throws {
        let bytes = Reminder.columns.title.collate(.bytes)
        #expect(try text(bytes) == #""reminder"."title" COLLATE UCS_BASIC"#)
        #expect(try Bytewise().render(bytes.fragment).sql == #""reminder"."title" COLLATE BINARY"#)
        #expect(SQL.Collations.Bytes().name == "UCS_BASIC")
    }

    @Test func `aggregates render their names, their filter and their window`() throws {
        let row = Reminder.columns
        #expect(try text(row.id.max()) == #"max("reminder"."id")"#)
        #expect(try text(row.id.min(filter: row.isCompleted)) == #"min("reminder"."id") FILTER (WHERE "reminder"."isCompleted")"#)
        #expect(try text(row.id.avg(quantifier: .distinct)) == #"avg(DISTINCT "reminder"."id")"#)
        #expect(try text(SQL.Query.Aggregate<Int>("total", row.id)) == #""total"("reminder"."id")"#)
        #expect(try text(SQL.Query.Aggregate<Int>.count().over { $0.partition(by: row.title) }) == #"count(*) OVER (PARTITION BY "reminder"."title")"#)
    }

    @Test func `a chain of defaults is one coalesce`() throws {
        let kit = Camera.columns
        let last: SQL.Query.Coalesce<Int> = kit.body.spare.focal ?? kit.id
        let filled: SQL.Query.Coalesce<Int> = kit.backup.weight ?? last
        #expect(try text(filled).split(separator: "coalesce(", omittingEmptySubsequences: false).count == 2)
        let other: SQL.Query.Coalesce<Int?> = kit.body.spare.focal ?? kit.backup.weight
        let kept: SQL.Query.Coalesce<Int?> = kit.backup.weight ?? other
        #expect(try text(kept).split(separator: "coalesce(", omittingEmptySubsequences: false).count == 2)
    }

    @Test func `a window takes several partitions and orders, and each frame`() throws {
        let row = Reminder.columns
        let several = SQL.Window.rank().over { $0.partition { (row.title, row.isCompleted) }.order { (row.id, row.title.desc()) } }
        #expect(try text(several) == #"rank() OVER (PARTITION BY "reminder"."title", "reminder"."isCompleted" ORDER BY "reminder"."id", "reminder"."title" DESC)"#)
        #expect(try text(SQL.Window.rank().over { $0.range(.unboundedPreceding) }).contains("RANGE UNBOUNDED PRECEDING"))
        #expect(try text(SQL.Window.rank().over { $0.groups(between: .unboundedPreceding, and: .currentRow) }).contains("GROUPS BETWEEN"))
        #expect(try text(row.title.desc().base) == #""reminder"."title""#)
    }

    @Test func `signs and complements prefix an expression`() throws {
        let sum = Reminder.columns.id + 1
        #expect(try text(-sum) == "-((\"reminder\".\"id\") + ($1))")
        #expect(try text(+sum) == "+((\"reminder\".\"id\") + ($1))")
        #expect(try text(~sum) == "~((\"reminder\".\"id\") + ($1))")
        #expect(try text(Reminder.columns.id.neq(1)) == "(\"reminder\".\"id\") <> ($1)")
    }

    @Test func `a value outside a query's rows is a predicate`() throws {
        #expect(try text(Reminder.columns.id.not(in: Subtask.select(\.reminderID))).contains("NOT IN ("))
        #expect(try text(Reminder.columns.id.not(in: Subtask.none.select(\.reminderID))) == "(1 = 1)")
    }

    @Test func `text, a statement and a value are written into a fragment`() throws {
        let fragment: ISO.`9075`.`2`.Fragment = "\(bind: "a") \(Reminder.select(\.id)) \(3, as: Int.self)"
        let rendering = try Numbered().render(fragment)
        #expect(rendering.values.first == .text("a"))
        #expect(rendering.values.last == .int(3))
        #expect(try text(SQL.Expression<Void>("now()")) == "now()")
    }

    @Test(arguments: [true, false]) func `a predicate is a branch, an optional or a loop`(flag: Bool) throws {
        let branch = Reminder.where { row in
            if flag { row.isCompleted } else { row.id.eq(1) }
        }
        #expect(try sql(branch).hasSuffix(flag ? "WHERE (\"reminder\".\"isCompleted\")" : "WHERE ((\"reminder\".\"id\") = ($1))"))
        let optional = Reminder.where { row in
            if flag { row.isCompleted }
        }
        #expect(try sql(optional).contains("WHERE") == flag)
        let loop = Reminder.where { row in
            for id in 3...4 { row.id.neq(id) }
        }
        #expect(try sql(loop).hasSuffix("WHERE ((\"reminder\".\"id\") <> ($1)) AND ((\"reminder\".\"id\") <> ($2))"))
        #expect(try sql(Reminder.where { _ in nil }) == sql(Reminder.all))
        #expect(try sql(Reminder.all.limit { _ in nil }) == sql(Reminder.all))
    }

    @Test func `rows are given one by one, as lists, in branches and as selections`() throws {
        func values(_ flag: Bool) throws -> String {
            try sql(
                SQL.Values<Int> {
                    [1, 2]
                    if flag { 3 } else { 4 }
                    if #available(macOS 27, *) { 5 }
                    if flag { 6 }
                }
            )
        }
        #expect(try values(true) == "VALUES ($1), ($2), ($3), ($4), ($5)")
        #expect(try values(false) == "VALUES ($1), ($2), ($3), ($4)")
        let drafts = try sql(Reminder.insert { [Reminder.Draft(title: "a"), Reminder.Draft(title: "b")] })
        #expect(drafts.contains("), ("))
        let expressions = try sql(
            Reminder.insert {
                $0.title
            } values: {
                [SQL.Expression<String>("upper('a')")]
            }
        )
        #expect(expressions.hasSuffix("(upper('a'))"))
        let rows = try sql(Reminder.insert { [Reminder(id: 1, title: "a")] })
        #expect(rows.hasSuffix("($1, $2, $3)"))
    }

    @Test func `a predicate can be a function`() throws {
        func open(_ row: Reminder.Definition) -> some SQL.Query.Expression<Bool> { row.isCompleted.eq(false) }
        func joined(_ row: Reminder.Definition, _ task: Subtask.Definition) -> some SQL.Query.Expression<Bool> { row.id.eq(task.id) }
        let filter = "WHERE ((\"reminder\".\"isCompleted\") = ($1))"
        #expect(try sql(Reminder.where(open)).hasSuffix(filter))
        #expect(try sql(Reminder.where(\.isCompleted).where(open)).hasSuffix("AND ((\"reminder\".\"isCompleted\") = ($1))"))
        #expect(try sql(Reminder.delete().where(open)).hasSuffix(filter))
        #expect(try sql(Reminder.update { $0.isCompleted = true }.where(open)).hasSuffix("= ($2))"))
        #expect(try sql(Reminder.join(Subtask.all) { $0.id.eq($1.id) }.where(joined)).hasSuffix("WHERE ((\"reminder\".\"id\") = (\"subtask\".\"id\"))"))
        #expect(try sql(Reminder.select(\.id).and(.where(open))).hasSuffix(filter))
    }

    @Test func `a predicate that can be absent is a filter`() throws {
        #expect(try sql(Reminder.where { SQL.Expression("\($0.isCompleted)", as: Bool?.self) }).hasSuffix("WHERE (\"reminder\".\"isCompleted\")"))
    }

    @Test func `an offset is built from the columns of a table`() throws {
        #expect(try sql(Reminder.offset { _ in 2 }).hasSuffix(" OFFSET $1"))
    }

    @Test func `statements in a block are listed in order`() throws {
        func statements(@SQL.Query.Builder<_StatementClause> _ build: () -> [ISO.`9075`.`2`.Fragment]) -> [ISO.`9075`.`2`.Fragment] { build() }
        let listed = statements {
            Reminder.delete()
            Subtask.delete()
        }
        #expect(try listed.map { try Numbered().render($0).sql } == ["DELETE FROM \"reminder\"", "DELETE FROM \"subtask\""])
    }

    @Test func `values are ordered by a column of their row`() throws {
        let statement = SQL.Select(SQL.Values<Lens> { Lens.Columns(maker: "a", focal: 35) }).order { $0.focal.desc() }
        #expect(try sql(statement).hasSuffix("ORDER BY \"focal\" DESC"))
    }

    @Test func `one value is inserted from an expression`() throws {
        #expect(
            try sql(
                Reminder.insert {
                    $0.title
                } values: {
                    SQL.Expression<String>("upper('a')")
                }
            ).hasSuffix("(upper('a'))")
        )
    }

    @Test func `a field of a selected value is the column that holds it`() throws {
        let statement = SQL.Select(Wrapping(number: 1), 2).where { wrapping, _ in wrapping.number > 0 }
        #expect(try sql(statement).contains("WHERE (($"))
        #expect(Lens?._valuesFieldOffsets == [0, 0])
    }
}
