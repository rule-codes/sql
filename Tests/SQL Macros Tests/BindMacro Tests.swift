import SQL_Macros_Implementation
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite struct `BindMacro Tests` {
    private let macros = ["bind": BindMacro.self]

    @Test func `a value is bound, with the type it is bound as`() {
        expectExpansion(of: "#bind(now)", to: "SQL::SQL.Query.Binding(now)", macros: macros)
        expectExpansion(of: "#bind(now, as: Day.self)", to: "SQL::SQL.Query.Binding(now, as: Day.self)", macros: macros)
    }

    @Test func `a bind without a value is refused`() {
        expectExpansion(
            of: "#bind()",
            to: "#bind()",
            macros: macros,
            diagnostics: [DiagnosticSpec(message: "#bind takes one argument.", line: 1, column: 1)]
        )
    }
}
