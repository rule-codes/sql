import ISO_9075_2
import SQL
import SQL_Macros
import Testing

@Selection
struct Frame {
    var label: String
    var width: Int
}

@Table
enum Medium {
    case caption(String)
    case frame(Frame)
}

@Selection
struct Mount {
    var medium: Medium
    var frame: Frame
    var depth: Int
}

@Table
struct Exhibit {
    let id: Int
    var mount: Mount
    var spare: Mount?
    var medium: Medium?
}

private enum Other: SQL.Alias {}

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

@Suite struct `SQL.Columns.Nullable Tests` {
    @Test func `the columns of an optional group are read through it`() throws {
        let rendered = try sql(
            Exhibit.select { ($0.spare.depth, $0.spare.frame.width, $0.spare.medium.caption, $0.spare.medium.frame) }
        )
        #expect(rendered.hasPrefix(#"SELECT "exhibit"."depth", "exhibit"."width", "exhibit"."caption""#))
    }

    @Test func `an optional enum group says which case is set`() throws {
        let caption = try sql(Exhibit.where { $0.medium.is(\.caption) })
        let frame = try sql(Exhibit.where { $0.medium.is(\.frame) })
        #expect(caption.contains(#""exhibit"."caption""#))
        #expect(frame.contains(#""exhibit"."label""#))
    }

    @Test func `a left join reads the groups of the joined table`() throws {
        let rendered = try sql(
            Entry.all.join(left: Exhibit.all) { _, _ in true }.select {
                ($1.id, $1.mount.depth, $1.mount.frame.width, $1.mount.medium.caption, $1.mount.medium.frame, $1.spare.depth, $1.medium.caption, $1.medium.frame)
            }
        )
        #expect(rendered.hasPrefix(#"SELECT "exhibit"."id", "exhibit"."depth""#))
    }

    @Test func `a left join reads the cases of a joined enum table`() throws {
        let rendered = try sql(Entry.all.join(left: Medium.all) { _, _ in true }.select { ($1.caption, $1.frame) })
        #expect(rendered.hasPrefix(#"SELECT "medium"."caption", "medium"."label", "medium"."width""#))
    }

    @Test func `an alias reads the case columns of a grouped table`() throws {
        let rendered = try sql(Medium.as(Other.self).select { ($0.caption, $0.frame) })
        #expect(rendered.hasPrefix(#"SELECT "other"."caption", "other"."label""#))
    }

    @Test func `an update of a nested group sets one case and nulls the others`() throws {
        let rendered = try sql(Exhibit.update { $0.mount.medium.caption = #bind("a") })
        #expect(rendered == #"UPDATE "exhibit"\#nSET "caption" = $1, "label" = NULL, "width" = NULL"#)
        let grouped = try sql(Exhibit.update { $0.mount.medium.frame = Frame.Columns(label: "a", width: 1) })
        #expect(grouped == #"UPDATE "exhibit"\#nSET "label" = $1, "width" = $2, "caption" = NULL"#)
    }

    @Test func `an optional expression maps and flat maps through its value`() throws {
        let mapped = try sql(Exhibit.select { $0.spare.depth.map { $0 + 1 } })
        #expect(mapped.contains("CASE WHEN"))
        let flat = try sql(Exhibit.select { $0.spare.depth.flatMap { _ in Int?.none } })
        #expect(flat.hasPrefix("SELECT NULL"))
    }
}
