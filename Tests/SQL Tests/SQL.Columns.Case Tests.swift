import ISO_9075_2
import SQL
import SQL_Macros
import Testing

@Selection
struct Picture {
    var url: String
    var width: Int
}

@Table
enum Post {
    case title(String)
    case views(Int)
    case picture(Picture)
}

@Table
struct Entry {
    let id: Int
    var post: Post
}

private enum Twin: SQL.Alias {}

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

@Suite struct `SQL.Columns.Case Tests` {
    @Test func `an update that sets a case nulls the other cases`() throws {
        let rendered = try sql(Post.update { $0.title = #bind("Hello") })
        #expect(rendered == #"UPDATE "post"\#nSET "title" = $1, "views" = NULL, "url" = NULL, "width" = NULL"#)
    }

    @Test func `an update that sets a case with a group writes the group and nulls the rest`() throws {
        let rendered = try sql(Post.update { $0.picture = Picture.Columns(url: "a", width: 1) })
        #expect(rendered == #"UPDATE "post"\#nSET "url" = $1, "width" = $2, "title" = NULL, "views" = NULL"#)
    }

    @Test func `an update of an enum column group sets one case and nulls the others`() throws {
        let rendered = try sql(Entry.update { $0.post.views = #bind(2) })
        #expect(rendered == #"UPDATE "entry"\#nSET "views" = $1, "title" = NULL, "url" = NULL, "width" = NULL"#)
    }

    @Test func `an alias reads the case columns under its name`() throws {
        let rendered = try sql(Post.as(Twin.self).select { ($0.title, $0.picture) })
        #expect(rendered == #"SELECT "twin"."title", "twin"."url", "twin"."width"\#nFROM "post" AS "twin""#)
    }

    @Test func `a grouped enum column reads its cases`() throws {
        let rendered = try sql(Entry.select { ($0.post.title, $0.post.picture) })
        #expect(rendered == #"SELECT "entry"."title", "entry"."url", "entry"."width"\#nFROM "entry""#)
    }

    @Test func `an update of an enum column group writes a case with a group and nulls the rest`() throws {
        let rendered = try sql(Entry.update { $0.post.picture = Picture.Columns(url: "a", width: 1) })
        #expect(rendered == #"UPDATE "entry"\#nSET "url" = $1, "width" = $2, "title" = NULL, "views" = NULL"#)
    }

    @Test func `a case can be set from its own column`() throws {
        let rendered = try sql(Post.update { $0.title = $0.title })
        #expect(rendered == #"UPDATE "post"\#nSET "title" = "post"."title", "views" = NULL, "url" = NULL, "width" = NULL"#)
    }

    @Test func `a left join reads the case columns of the joined table`() throws {
        let statement = Entry.all.join(left: Post.all) { _, _ in true }.select { ($1.title, $1.picture) }
        let rendered = try sql(statement)
        #expect(rendered.hasPrefix(#"SELECT "post"."title", "post"."url", "post"."width""#))
    }

    @Test func `a case is written from what an update reads of it`() throws {
        let payload = try sql(Post.update { $0.picture = $0.picture })
        #expect(payload == #"UPDATE "post"\#nSET "url" = "post"."url", "width" = "post"."width", "title" = NULL, "views" = NULL"#)
        let column = try sql(Entry.update { $0.post.title = $0.post.title })
        #expect(column == #"UPDATE "entry"\#nSET "title" = "entry"."title", "views" = NULL, "url" = NULL, "width" = NULL"#)
        let group = try sql(Entry.update { $0.post.picture = $0.post.picture })
        #expect(group == #"UPDATE "entry"\#nSET "url" = "entry"."url", "width" = "entry"."width", "title" = NULL, "views" = NULL"#)
    }

    @Test func `an update reads a case as a value that can be absent`() throws {
        var read: [String] = []
        _ = Post.update { row in
            let title: any SQL.Query.Expression<String?> = row.title
            read.append(title.fragment.debugDescription)
            read.append(row.picture.fragment.debugDescription)
        }
        _ = Entry.update { row in
            let title: any SQL.Query.Expression<String?> = row.post.title
            read.append(title.fragment.debugDescription)
        }
        #expect(read == [#""post"."title""#, #""post"."url", "post"."width""#, #""entry"."title""#])
    }
}
