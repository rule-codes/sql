import SQL_Macros_Implementation
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite struct `CaseCheckFailMacro Tests` {
    private let macros = ["CaseCheck": CaseCheckFailMacro.self]

    private func refusal(fixIts: [FixItSpec] = []) -> DiagnosticSpec {
        DiagnosticSpec(
            message: "Associated value must not be optional",
            line: 2,
            column: 3,
            notes: [NoteSpec(message: "A 'nil' value is indistinguishable from an absent case", line: 2, column: 3)],
            fixIts: fixIts
        )
    }

    @Test func `an optional associated value is refused, and loses its question mark`() {
        expectExpansion(
            of: """
                enum Kind {
                  @CaseCheck(Int?.self) case a(Int?)
                }
                """,
            to: """
                enum Kind {
                  case a(Int?)
                }
                """,
            macros: macros,
            diagnostics: [refusal(fixIts: [FixItSpec(message: "Replace 'Int?' with 'Int'")])],
            fixing: "Replace 'Int?' with 'Int'",
            to: """
                enum Kind {
                  @CaseCheck(Int?.self) case a(Int)
                }
                """
        )
    }

    @Test func `an optional behind another name is refused without a repair`() {
        expectExpansion(
            of: """
                enum Kind {
                  @CaseCheck(Age.self) case a(Age)
                }
                """,
            to: """
                enum Kind {
                  case a(Age)
                }
                """,
            macros: macros,
            diagnostics: [refusal()]
        )
    }
}
