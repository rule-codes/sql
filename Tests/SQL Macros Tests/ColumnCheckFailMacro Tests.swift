import SQL_Macros_Implementation
import SwiftSyntaxMacros
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite struct `ColumnCheckFailMacro Tests` {
    private let macros: [String: any Macro.Type] = [
        "ColumnCheck": ColumnCheckFailMacro.self, "Raw": ColumnCheckFailRawRepresentableMacro.self,
    ]
    private let apply = "Apply '@Column(as:)' to specify a representation"
    private let exclude = "Apply '@Ephemeral' to exclude from table"

    private func refusal(_ message: String, _ fixIts: String...) -> DiagnosticSpec {
        DiagnosticSpec(message: message, line: 1, column: 1, fixIts: fixIts.map { FixItSpec(message: $0) })
    }

    @Test func `a type that no column holds is refused, and is given a representation or left out`() {
        let message = "'Shape' is not representable as a column"
        expectExpansion(
            of: #"@ColumnCheck(Shape.self) @Other @Column("s") public let shape: Shape"#,
            to: #"@Other @Column("s") public let shape: Shape"#,
            macros: macros,
            diagnostics: [refusal(message, apply, exclude)],
            fixing: apply,
            to: "@Column(as: <#SQL.Query.Representable.Type#>) @Other public let shape: Shape"
        )
        expectExpansion(
            of: "@ColumnCheck(Shape.self) let shape: Shape",
            to: "let shape: Shape",
            macros: macros,
            diagnostics: [refusal(message, apply, exclude)],
            fixing: exclude,
            to: "@Ephemeral let shape: Shape"
        )
    }

    @Test func `a value without a stated type is named by its initializer`() {
        expectExpansion(
            of: "@ColumnCheck(Shape()) var shape = Shape()",
            to: "var shape = Shape()",
            macros: macros,
            diagnostics: [refusal("'Shape()' is not a '@Selection' or representable as a column", apply, exclude)]
        )
        for argument in ["shape", "Shape.other", ".self"] {
            expectExpansion(
                of: "@ColumnCheck(\(argument)) var shape: Shape",
                to: "var shape: Shape",
                macros: macros,
                diagnostics: [refusal("Type is not a '@Selection' or representable as a column", apply, exclude)]
            )
        }
    }

    @Test func `an attribute behind a condition stays when a column is left out`() {
        expectExpansion(
            of: "@ColumnCheck(Shape.self)\n#if DEBUG\n@Other\n#endif\nlet shape: Shape",
            to: "#if DEBUG\n@Other\n#endif\nlet shape: Shape",
            macros: macros,
            diagnostics: [refusal("'Shape' is not representable as a column", apply, exclude)],
            fixing: exclude,
            to: "@Ephemeral \n#if DEBUG\n@Other\n#endif\nlet shape: Shape"
        )
    }

    @Test func `a check without a type says nothing`() {
        for check in ["@ColumnCheck", "@ColumnCheck()"] {
            expectExpansion(of: "\(check) let shape: Shape", to: "let shape: Shape", macros: macros)
        }
    }

    @Test func `a type with a raw value is offered its raw representation first`() {
        let raw = "Apply '@Column(as: Color.RawRepresentation.self)' to store as its raw value"
        expectExpansion(
            of: "@Raw(Color.self) let color: Color",
            to: "let color: Color",
            macros: macros,
            diagnostics: [
                refusal(
                    "'Color' is not representable as a column; conform it to 'SQL.Query.Bindable' to store it as its raw value",
                    raw,
                    apply,
                    exclude
                )
            ],
            fixing: raw,
            to: "@Column(as: Color.RawRepresentation.self) @Raw(Color.self) let color: Color"
        )
        expectExpansion(
            of: "@Raw(Color.red) var color = Color.red",
            to: "var color = Color.red",
            macros: macros,
            diagnostics: [
                refusal(
                    "'Color.red' is not representable as a column; conform it to 'SQL.Query.Bindable' to store it as its raw value",
                    apply,
                    exclude
                )
            ]
        )
    }

    @Test func `an enum case cannot be left out`() {
        expectExpansion(
            of: """
                enum Kind {
                  @CaseCheck(Shape.self) @ColumnCheck(Shape.self) case shape(Shape)
                }
                """,
            to: """
                enum Kind {
                  @CaseCheck(Shape.self) case shape(Shape)
                }
                """,
            macros: macros,
            diagnostics: [
                DiagnosticSpec(
                    message: "'Shape' is not representable as a column",
                    line: 2,
                    column: 3,
                    fixIts: [FixItSpec(message: apply)]
                )
            ],
            fixing: apply,
            to: """
                enum Kind {
                  @Column(as: <#SQL.Query.Representable.Type#>) case shape(Shape)
                }
                """
        )
    }

    @Test func `a declaration that is no column stays as it is`() {
        expectExpansion(
            of: "@ColumnCheck(Shape.self) func shape() {}",
            to: "func shape() {}",
            macros: macros,
            diagnostics: [refusal("'Shape' is not representable as a column", apply, exclude)],
            fixing: exclude,
            to: "@ColumnCheck(Shape.self) func shape() {}"
        )
    }
}
