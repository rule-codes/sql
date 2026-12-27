import SQL_Macros_Implementation
import SwiftSyntaxMacros
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite struct `ColumnDefinitionMacro Tests` {
    private let macros: [String: any Macro.Type] = [
        "Default": ColumnDefaultMacro.self, "Definition": ColumnDefinitionMacro.self, "Key": PrimaryKeyDefaultMacro.self,
    ]

    @Test func `a column's accessor answers its initializer`() {
        for name in ["Default", "Definition"] {
            expectExpansion(
                of: "@\(name) var id = Column(1)",
                to: """
                    var id {
                      get {
                        Column(1)
                      }
                    }
                    """,
                macros: macros
            )
        }
    }

    @Test func `a primary key's accessor answers the last step of its key path`() {
        expectExpansion(
            of: #"@Key var primary = Column("id", keyPath: \Self.key.id)"#,
            to: """
                var primary {
                  get {
                    id
                  }
                }
                """,
            macros: macros
        )
    }

    @Test func `a property without what the accessor answers is refused`() {
        for (name, property, message) in [
            ("Default", "var id: Int", "'@_ColumnDefault' must be applied to a property with an initializer"),
            ("Definition", "var id: Int", "'@_ColumnDefinition' must be applied to an initialized property"),
            (
                "Key", #"var id = Column("id", \Self.id)"#,
                "'@_PrimaryKeyDefault' must be applied to a column property initialized with a 'keyPath' argument"
            ),
        ] {
            expectExpansion(
                of: "@\(name) \(property)",
                to: property,
                macros: macros,
                diagnostics: [DiagnosticSpec(message: message, line: 1, column: 1)]
            )
        }
    }
}
