import SQL_Macros_Implementation
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite struct `MatchingMacro Tests` {
    private let macros = ["matching": MatchingMacro.self]

    private func expectRefusal(of arguments: String, _ message: String) {
        expectExpansion(
            of: "#matching(\(arguments))",
            to: "#matching(\(arguments))",
            macros: macros,
            diagnostics: [DiagnosticSpec(message: message, line: 1, column: 1)]
        )
    }

    @Test func `a call that names no record or no field is refused`() {
        for arguments in ["asked", "asked, Record.self", #"asked, Record, \.name"#, #"asked, Record.type, \.name"#, #"asked, .self, \.name"#] {
            expectRefusal(
                of: arguments,
                #"'#matching' takes what is asked, the record's type and every field of what is asked, as in '#matching(asked, Record.self, \.name)'"#
            )
        }
    }

    @Test func `a field that is no key path of one step is refused`() {
        for field in ["name", #"\.name.first"#, #"\.[0]"#] {
            expectRefusal(
                of: "asked, Record.self, \(field)",
                #"'#matching' names each field by a key path of one step, as in '\.name'"#
            )
        }
    }

    @Test func `a field that is set apart is one of the fields`() {
        expectRefusal(
            of: #"asked, Record.self, \.name, except: \.state"#,
            "'#matching' sets 'state' apart, which its list of fields does not name"
        )
    }

    @Test func `fields without one set apart are all matched`() {
        expectExpansion(
            of: #"#matching(asked, Record.self, \.name)"#,
            to: "SQL::SQL.Where<Record>(every: type(of: asked).init(name:), of: asked, Record.fields.name.rows(holding: asked.name, in: Record.columns.name))",
            macros: macros
        )
    }

    @Test func `a label on what is asked or on the record changes nothing`() {
        for arguments in [#"asked: asked, Record.self, \.name"#, #"asked, record: Record.self, \.name"#] {
            expectExpansion(
                of: "#matching(\(arguments))",
                to: "SQL::SQL.Where<Record>(every: type(of: asked).init(name:), of: asked, Record.fields.name.rows(holding: asked.name, in: Record.columns.name))",
                macros: macros
            )
        }
    }
}
