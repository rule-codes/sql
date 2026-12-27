import SQL_Macros_Implementation
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite struct `MappedMacro Tests` {
    @Test func `a public record gives public members`() {
        expectExpansion(
            of: """
                @Mapped(Note.self)
                public struct Record {
                  @Convert let id: Int
                }
                """,
            to: #"""
                public struct Record {
                  @Convert let id: Int
                }

                extension Record {
                  public struct Fields {
                    public let id = Record.Field(\.id, \.id)
                  }
                  public static var fields: Record.Fields {
                    Record.Fields()
                  }
                  public static var body: SQL::SQL.Mapping<Self, Note> {
                    let fields = Self.fields
                    return SQL::SQL.Mapping(Self.init(id:), value: Note.init(id:)) {
                      fields.id
                    }
                  }
                }
                """#,
            macros: ["Mapped": MappedMacro.self]
        )
    }
}
