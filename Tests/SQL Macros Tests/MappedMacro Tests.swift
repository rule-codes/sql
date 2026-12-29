import SQL_Macros_Implementation
import SwiftSyntaxBuilder
import SwiftSyntaxMacroExpansion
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

    @Test func `a package record gives package members`() {
        expectExpansion(
            of: """
                @Mapped(Note.self)
                package struct Record {
                  let id: Int
                }
                """,
            to: #"""
                package struct Record {
                  let id: Int
                }

                extension Record {
                  package struct Fields {
                    package let id = Record.Field(\.id, \.id)
                  }
                  package static var fields: Record.Fields {
                    Record.Fields()
                  }
                  package static var body: SQL::SQL.Mapping<Self, Note> {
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

    @Test func `a record that lacks the conformance is given it`() {
        expectExpansion(
            of: """
                @Mapped(Note.self)
                struct Record {
                  let id: Int
                }
                """,
            to: #"""
                struct Record {
                  let id: Int
                }

                extension Record: SQL::SQL.Mapped {
                  struct Fields {
                    let id = Record.Field(\.id, \.id)
                  }
                  static var fields: Record.Fields {
                    Record.Fields()
                  }
                  static var body: SQL::SQL.Mapping<Self, Note> {
                    let fields = Self.fields
                    return SQL::SQL.Mapping(Self.init(id:), value: Note.init(id:)) {
                      fields.id
                    }
                  }
                }
                """#,
            specs: ["Mapped": MacroSpec(type: MappedMacro.self, conformances: ["SQL.Mapped"])]
        )
    }
}
