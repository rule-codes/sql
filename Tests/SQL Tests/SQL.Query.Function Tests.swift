import ISO_9075_2
import SQL
import SQL_Macros
import Testing

@Table
private struct Word {
    let id: Int
    var text: String
    var note: String?
    var size: Int
}

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

@Suite struct `SQL.Query.Function Tests` {
    @Test func `the text functions call their SQL names`() throws {
        let rendered = try sql(
            Word.select {
                ($0.text.lower(), $0.text.upper(), $0.text.ltrim(), $0.text.rtrim("x"), $0.text.trim("x"), $0.text.octets(), $0.text.replace("a", "b"))
            }
        )
        for name in ["lower(", "upper(", "ltrim(", "rtrim(", "trim(", "octet_length(", "replace("] {
            #expect(rendered.contains(name))
        }
    }

    @Test func `a trim takes spaces from its side, or the characters given`() throws {
        let trimmed = try Numbered().render(Word.select { ($0.text.ltrim("x"), $0.text.rtrim(), $0.text.trim()) }.query)
        #expect(trimmed.sql == "SELECT ltrim(\"word\".\"text\", $1), rtrim(\"word\".\"text\"), trim(\"word\".\"text\")\nFROM \"word\"")
        #expect(trimmed.values == [.text("x")])
    }

    @Test func `absolute value, nullif and coalescing call their SQL names`() throws {
        let rendered = try sql(
            Word.select {
                let filled: SQL.Query.Coalesce<String> = $0.note ?? $0.text
                let kept: SQL.Query.Coalesce<String?> = $0.note ?? $0.note
                return ($0.size.abs(), $0.size.nullif(0), filled, kept)
            }
        )
        #expect(rendered.contains("abs("))
        #expect(rendered.contains("nullif("))
        #expect(rendered.split(separator: "coalesce(", omittingEmptySubsequences: false).count == 3)
    }

    @Test func `signs and complement prefix their operand`() throws {
        let rendered = try sql(Word.select { (-$0.size, +$0.size, ~$0.size) })
        #expect(rendered.hasPrefix(#"SELECT -("word"."size"), +("word"."size"), ~("word"."size")"#))
    }

    @Test func `membership, ranges and text tests become predicates`() throws {
        #expect(try sql(Word.where { $0.size.not(in: [1, 2]) }).contains("NOT IN"))
        #expect(try sql(Word.where { $0.size.between(1, and: 2) }).contains("BETWEEN $1 AND $2"))
        #expect(try sql(Word.where { $0.text.contains(literal: "a%") }).contains("LIKE"))
        #expect(try sql(Word.where { $0.note.neq("a") }).contains("<>"))
        #expect(try sql(Word.where { _ in Word.exists() }).contains("EXISTS"))
    }

    @Test(arguments: ["%", "_", "\\"], ["\u{301}", "\u{200D}"])
    func `a wildcard of a literal is escaped whatever scalar follows it`(wildcard: String, joined: String) {
        let word = SQL.Expression("w", as: String.self)
        let literal = wildcard + joined
        #expect(word.contains(literal: literal).fragment.segments.contains(.value(.text("%\\" + literal + "%"))))
        #expect(word.hasPrefix(literal).fragment.segments.contains(.value(.text("\\" + literal + "%"))))
    }

    @Test func `an expression is appended to in place`() throws {
        let rendered = try sql(
            Word.update {
                $0.text += "a"
                $0.text.append("b")
                $0.text.append(contentsOf: "c")
            }
        )
        #expect(rendered.split(separator: "||", omittingEmptySubsequences: false).count == 4)
    }
}
