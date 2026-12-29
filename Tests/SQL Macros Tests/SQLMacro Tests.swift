import SQL_Macros_Implementation
import SwiftDiagnostics
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite struct `SQLMacro Tests` {
    private let macros = ["sql": SQLMacro.self]
    private let silence = "Use 'SQL.Expression.init(_:)' to silence this warning"

    private func warning(_ finding: String, line: Int = 1, column: Int) -> DiagnosticSpec {
        DiagnosticSpec(
            message: "\(finding) in SQL string, producing incomplete fragment; did you mean to make this explicit?",
            line: line,
            column: column,
            severity: .warning,
            fixIts: [FixItSpec(message: silence)]
        )
    }

    private func refusal(column: Int, quote: Int) -> DiagnosticSpec {
        DiagnosticSpec(
            message: #"Bind after opening "'" in SQL string, producing invalid fragment; did you mean to make this explicit? To interpolate raw SQL, use '\(raw:)'."#,
            line: 1,
            column: column,
            notes: [NoteSpec(message: #"Opening "'""#, line: 1, column: quote)],
            fixIts: [FixItSpec(message: "Insert 'raw: '")]
        )
    }

    @Test func `a whole fragment is handed on without a word`() {
        for argument in [
            #""SELECT 1""#, "fragment", #""(a) + (b)""#, #""'it''s (' || \(name)""#, #""1 -- it's (""#, #""a - (b) - c""#,
            ##"#""a)" 'b)' "c'""#"##, #""'\(raw: name)'""#, #""\(name)""#,
        ] {
            expectExpansion(of: "#sql(\(argument))", to: "SQL::SQL.Expression(\(argument))", macros: macros)
        }
    }

    @Test func `a comment in SQL ends with its line`() {
        expectExpansion(
            of: #"""
                #sql("""
                1 -- it's (
                + (2
                """)
                """#,
            to: #"""
                SQL::SQL.Expression("""
                1 -- it's (
                + (2
                """)
                """#,
            macros: macros,
            diagnostics: [warning("Cannot find ')' to match opening '('", line: 3, column: 3)]
        )
    }

    @Test func `a bind inside a quoted string is refused, and is made raw`() {
        expectExpansion(
            of: #"#sql("a = 'b\(name)'")"#,
            to: #"SQL::SQL.Expression("a = 'b\(name)'")"#,
            macros: macros,
            diagnostics: [refusal(column: 13, quote: 11)],
            fixing: "Insert 'raw: '",
            to: #"#sql("a = 'b\(raw: name)'")"#
        )
    }

    @Test func `the first quote that stays open is the one that is named`() {
        expectExpansion(
            of: #"#sql("('a")"#,
            to: #"SQL::SQL.Expression("('a")"#,
            macros: macros,
            diagnostics: [warning(#"Cannot find "'" to match opening "'""#, column: 8)],
            fixing: silence,
            to: #"SQL.Expression("('a")"#
        )
        expectExpansion(
            of: #"#sql("a '''")"#,
            to: #"SQL::SQL.Expression("a '''")"#,
            macros: macros,
            diagnostics: [warning(#"Cannot find "'" to match opening "'""#, column: 9)]
        )
        expectExpansion(
            of: ##"#sql(#"a "b"#)"##,
            to: ##"SQL::SQL.Expression(#"a "b"#)"##,
            macros: macros,
            diagnostics: [warning(#"Cannot find '"' to match opening '"'"#, column: 10)]
        )
    }

    @Test func `a quote that goes on after an interpolation ends at the next quote`() {
        expectExpansion(
            of: #"#sql("'\(raw: a)''\(b)'")"#,
            to: #"SQL::SQL.Expression("'\(raw: a)''\(b)'")"#,
            macros: macros,
            diagnostics: [refusal(column: 19, quote: 18)]
        )
    }

    @Test func `a parenthesis without its pair is named at its place`() {
        expectExpansion(
            of: #"#sql("(a (b)")"#,
            to: #"SQL::SQL.Expression("(a (b)")"#,
            macros: macros,
            diagnostics: [warning("Cannot find ')' to match opening '('", column: 7)]
        )
        expectExpansion(
            of: #"#sql("a - (b")"#,
            to: #"SQL::SQL.Expression("a - (b")"#,
            macros: macros,
            diagnostics: [warning("Cannot find ')' to match opening '('", column: 11)]
        )
        expectExpansion(
            of: #"#sql("(a) b)", as: Int.self)"#,
            to: #"SQL::SQL.Expression("(a) b)")"#,
            macros: macros,
            diagnostics: [warning("Cannot find '(' to match closing ')'", column: 12)],
            fixing: silence,
            to: #"SQL.Expression("(a) b)", as: Int.self)"#
        )
    }
}
