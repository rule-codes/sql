import SQL_Macros_Implementation
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite struct `ColumnCheckGroupMacro Tests` {
    private let macros = ["ColumnCheck": ColumnCheckGroupMacro.self]

    private func refusal(_ message: String, column: Int, fixIt: String) -> DiagnosticSpec {
        DiagnosticSpec(message: message, line: 1, column: column, fixIts: [FixItSpec(message: fixIt)])
    }

    @Test func `a name for a group of columns is refused, and goes with its parentheses`() {
        expectExpansion(
            of: #"@ColumnCheck(Name.self) @Other @Column("n") let name: Name"#,
            to: #"@Other @Column("n") let name: Name"#,
            macros: macros,
            diagnostics: [
                refusal("Column name cannot be applied to a column group", column: 40, fixIt: #"Remove '"n"'"#)
            ],
            fixing: #"Remove '"n"'"#,
            to: "@ColumnCheck(Name.self) @Other @Column let name: Name"
        )
    }

    @Test func `each argument that a group cannot have goes alone`() {
        let source = #"@ColumnCheck(Name.self) @Column("n", as: Name.self, generated: .stored) let name: Name"#
        let expansion = #"@Column("n", as: Name.self, generated: .stored) let name: Name"#
        let diagnostics = [
            refusal("Column name cannot be applied to a column group", column: 33, fixIt: #"Remove '"n"'"#),
            refusal(
                "Argument 'generated' cannot be applied to a column group",
                column: 53,
                fixIt: "Remove 'generated: .stored'"
            ),
        ]
        expectExpansion(
            of: source,
            to: expansion,
            macros: macros,
            diagnostics: diagnostics,
            fixing: #"Remove '"n"'"#,
            to: "@ColumnCheck(Name.self) @Column(as: Name.self, generated: .stored) let name: Name"
        )
        expectExpansion(
            of: source,
            to: expansion,
            macros: macros,
            diagnostics: diagnostics,
            fixing: "Remove 'generated: .stored'",
            to: #"@ColumnCheck(Name.self) @Column("n", as: Name.self) let name: Name"#
        )
    }

    @Test func `a group without a name of its own is accepted, and so is a case`() {
        expectExpansion(
            of: """
                @ColumnCheck(Name.self) @Column let name: Name
                enum Kind {
                  @ColumnCheck(Name.self) @Column("n") case name(Name)
                }
                """,
            to: """
                @Column let name: Name
                enum Kind {
                  @Column("n") case name(Name)
                }
                """,
            macros: macros
        )
    }
}
