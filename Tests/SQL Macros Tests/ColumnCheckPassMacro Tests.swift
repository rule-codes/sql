import SQL_Macros_Implementation
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite struct `ColumnCheckPassMacro Tests` {
    @Test func `a column that can be stored gives nothing`() {
        expectExpansion(
            of: "@ColumnCheck(Int.self) @Column @Convert @Ephemeral let id: Int",
            to: "let id: Int",
            macros: [
                "ColumnCheck": ColumnCheckPassMacro.self, "Column": ColumnMacro.self, "Convert": ConvertMacro.self,
                "Ephemeral": EphemeralMacro.self,
            ]
        )
    }
}
