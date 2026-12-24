import ISO_9075_2
import SQL
import SQL_Macros
import Testing

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

private func conflict(_ statement: some SQL.Statement) throws -> String {
    let rendered = try sql(statement)
    guard let start = rendered.firstRange(of: "ON CONFLICT") else { return "" }
    return String(rendered[start.lowerBound...])
}

@Suite struct `InsertValues Defaults Tests` {
    let title = #"DO UPDATE SET "title" = "excluded"."title""#
    let done = #"DO UPDATE SET "isCompleted" = $"#

    @Test func `a row with a conflict update and no filter updates every conflict`() throws {
        #expect(try conflict(Reminder.insert(values: { Reminder.Draft(title: "a") }, onConflictDoUpdate: { $0.title = $1.title })) == "ON CONFLICT " + title)
        #expect(try conflict(Reminder.insert(values: { Reminder.Draft(title: "a") }, onConflictDoUpdate: { $0.isCompleted = true })) == "ON CONFLICT " + done + "3")
        #expect(try conflict(Reminder.insert(values: { Reminder.Draft(title: "a") })).isEmpty)
    }

    @Test func `a row with a conflict target and no filter updates every conflict on it`() throws {
        #expect(try conflict(Reminder.insert(values: { Reminder.Draft(title: "a") }, existing: { $0.id }, doUpdate: { $0.title = $1.title })) == "ON CONFLICT (\"id\")\n" + title)
        #expect(try conflict(Reminder.insert(values: { Reminder.Draft(title: "a") }, existing: { $0.id }, doUpdate: { $0.isCompleted = true })) == "ON CONFLICT (\"id\")\n" + done + "3")
        #expect(try conflict(Reminder.insert(values: { Reminder.Draft(title: "a") }, existing: { ($0.id, $0.title) })) == "ON CONFLICT (\"id\", \"title\")\nDO NOTHING")
    }

    @Test func `given columns with a conflict update and no filter update every conflict`() throws {
        #expect(
            try conflict(
                Reminder.insert {
                    ($0.id, $0.title)
                } values: {
                    (1, "a")
                } onConflictDoUpdate: {
                    $0.title = $1.title
                }
            ) == "ON CONFLICT " + title
        )
        #expect(
            try conflict(
                Reminder.insert {
                    ($0.id, $0.title)
                } values: {
                    (1, "a")
                } onConflictDoUpdate: {
                    $0.isCompleted = true
                }
            ) == "ON CONFLICT " + done + "3"
        )
        #expect(
            try conflict(
                Reminder.insert {
                    ($0.id, $0.title)
                } values: {
                    (1, "a")
                }
            ).isEmpty
        )
    }

    @Test func `given columns with a conflict target and no filter update every conflict on it`() throws {
        #expect(
            try conflict(
                Reminder.insert {
                    ($0.id, $0.title)
                } values: {
                    (1, "a")
                } existing: {
                    $0.id
                } doUpdate: {
                    $0.title = $1.title
                }
            ) == "ON CONFLICT (\"id\")\n" + title
        )
        #expect(
            try conflict(
                Reminder.insert {
                    ($0.id, $0.title)
                } values: {
                    (1, "a")
                } existing: {
                    $0.id
                } doUpdate: {
                    $0.isCompleted = true
                }
            ) == "ON CONFLICT (\"id\")\n" + done + "3"
        )
        #expect(
            try conflict(
                Reminder.insert {
                    ($0.id, $0.title)
                } values: {
                    (1, "a")
                } existing: {
                    $0.id
                }
            ) == "ON CONFLICT (\"id\")\nDO NOTHING"
        )
    }

    @Test func `a select with a conflict update and no filter updates every conflict`() throws {
        let filter = Subtask.where { $0.id > 1 }
        #expect(
            try conflict(
                Reminder.insert {
                    ($0.id, $0.title)
                } select: {
                    filter.select { ($0.id, $0.name) }
                } onConflictDoUpdate: {
                    $0.title = $1.title
                }
            ) == "ON CONFLICT " + title
        )
        #expect(
            try conflict(
                Reminder.insert {
                    ($0.id, $0.title)
                } select: {
                    filter.select { ($0.id, $0.name) }
                } onConflictDoUpdate: {
                    $0.isCompleted = true
                }
            ) == "ON CONFLICT " + done + "2"
        )
        #expect(
            try conflict(
                Reminder.insert {
                    $0.title
                } select: {
                    filter.select(\.name)
                } onConflictDoUpdate: {
                    $0.title = $1.title
                }
            ) == "ON CONFLICT " + title
        )
    }

    @Test func `a select with a conflict target and no filter updates every conflict on it`() throws {
        let filter = Subtask.where { $0.id > 1 }
        let target = "ON CONFLICT (\"id\")\n"
        #expect(
            try conflict(
                Reminder.insert {
                    ($0.id, $0.title)
                } select: {
                    filter.select { ($0.id, $0.name) }
                } existing: {
                    $0.id
                } doUpdate: {
                    $0.title = $1.title
                }
            ) == target + title
        )
        #expect(
            try conflict(
                Reminder.insert {
                    ($0.id, $0.title)
                } select: {
                    filter.select { ($0.id, $0.name) }
                } existing: {
                    $0.id
                } doUpdate: {
                    $0.isCompleted = true
                }
            ) == target + done + "2"
        )
        #expect(
            try conflict(
                Reminder.insert {
                    ($0.id, $0.title)
                } select: {
                    filter.select { ($0.id, $0.name) }
                } existing: {
                    $0.id
                }
            ) == target + "DO NOTHING"
        )
        #expect(
            try conflict(
                Reminder.insert {
                    $0.title
                } select: {
                    filter.select(\.name)
                } existing: {
                    $0.id
                } doUpdate: {
                    $0.title = $1.title
                }
            ) == target + title
        )
        #expect(
            try conflict(
                Reminder.insert {
                    $0.title
                } select: {
                    filter.select(\.name)
                } existing: {
                    $0.id
                } doUpdate: {
                    $0.isCompleted = true
                }
            ) == target + done + "2"
        )
        #expect(
            try conflict(
                Reminder.insert {
                    $0.title
                } select: {
                    filter.select(\.name)
                } existing: {
                    $0.id
                }
            ) == target + "DO NOTHING"
        )
    }

    @Test func `an insert from a whole table separates its select from the conflict`() throws {
        let plain = try sql(
            Reminder.insert {
                $0.title
            } select: {
                Subtask.select(\.name)
            } onConflictDoUpdate: {
                $0.title = $1.title
            }
        )
        #expect(plain.contains("\nWHERE TRUE\nON CONFLICT"))
        let union = try sql(
            Reminder.insert {
                $0.title
            } select: {
                Subtask.select(\.name).union(Subtask.select(\.name))
            } onConflictDoUpdate: {
                $0.title = $1.title
            }
        )
        #expect(union.contains("\nWHERE TRUE\nON CONFLICT"))
        let with = try sql(
            Reminder.insert {
                $0.title
            } select: {
                SQL.With {
                    Subtask.select { Lens.Columns(maker: $0.name, focal: $0.id) }
                } query: {
                    Subtask.select(\.name)
                }
            } onConflictDoUpdate: {
                $0.title = $1.title
            }
        )
        #expect(with.contains("\nWHERE TRUE\nON CONFLICT"))
    }
}
