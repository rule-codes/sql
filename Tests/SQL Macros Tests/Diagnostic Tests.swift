import SQL_Macros_Implementation
import SwiftDiagnostics
import SwiftParser
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacros
import Testing

private func messages(
    of source: String,
    macros: [String: any Macro.Type] = ["Table": TableMacro.self, "Selection": TableMacro.self, "sql": SQLMacro.self]
) -> [String] {
    let file = Parser.parse(source: source)
    let context = BasicMacroExpansionContext(
        sourceFiles: [file: .init(moduleName: "TestModule", fullFilePath: "test.swift")]
    )
    _ = file.expand(
        macros: macros,
        contextGenerator: { syntax in
            BasicMacroExpansionContext(sharingWith: context, lexicalContext: syntax.allMacroLexicalContexts())
        }
    )
    return context.diagnostics.map(\.message)
}

private func fixes(of source: String) -> [String] {
    let file = Parser.parse(source: source)
    let context = BasicMacroExpansionContext(
        sourceFiles: [file: .init(moduleName: "TestModule", fullFilePath: "test.swift")]
    )
    _ = file.expand(
        macros: ["Table": TableMacro.self],
        contextGenerator: { syntax in
            BasicMacroExpansionContext(sharingWith: context, lexicalContext: syntax.allMacroLexicalContexts())
        }
    )
    return context.diagnostics.flatMap(\.fixIts).flatMap(\.changes).compactMap { change in
        guard case .replace(_, let new) = change else { return nil }
        return new.trimmedDescription
    }
}

private func expansion(of source: String) -> String {
    let file = Parser.parse(source: source)
    let context = BasicMacroExpansionContext(
        sourceFiles: [file: .init(moduleName: "TestModule", fullFilePath: "test.swift")]
    )
    return file.expand(
        macros: ["Table": TableMacro.self],
        contextGenerator: { syntax in
            BasicMacroExpansionContext(sharingWith: context, lexicalContext: syntax.allMacroLexicalContexts())
        }
    ).description
}

extension `SQL Macros Tests` {
    @Suite
    struct `Table macro diagnostics` {
        @Test func `a table and a selection on one type warn`() {
            let found = messages(of: "@Table @Selection struct Pair { let id: Int }")
            #expect(found.contains { $0.hasPrefix("'@Table' and '@Selection' should not be applied together") })
        }

        @Test func `a mapping on a class, or without its value's type, is refused`() {
            let refusal = "'@Mapped' takes the value's type, as in '@Mapped(Value.self)', and stands on a struct"
            for source in ["@Mapped(Note.self) class Box { let id = 0 }", "@Mapped(Note) struct Box { let id: Int }", "@Mapped struct Box { let id: Int }"] {
                #expect(messages(of: source, macros: ["Mapped": MappedMacro.self]) == [refusal])
            }
        }

        @Test func `a table on a class is refused`() {
            #expect(messages(of: "@Table class Box { var id = 0 }").contains("'@Table' can only be applied to struct and enum types"))
        }

        @Test func `a table name that is not a non-empty string literal is refused`() {
            for name in [#""""#, "name", #""box\(1)""#] {
                #expect(messages(of: "@Table(\(name)) struct Box { let id: Int }").contains("Argument must be a non-empty string literal"))
            }
        }

        @Test func `a schema that is not a non-empty string literal is refused`() {
            #expect(messages(of: #"@Table(schema: "") struct Box { let id: Int }"#).contains("Argument must be a non-empty string literal"))
        }

        @Test func `an unknown argument of the table is refused`() {
            #expect(messages(of: #"@Table(kind: "x") struct Box { let id: Int }"#).contains("Unexpected argument: kind"))
        }

        @Test func `a property with two bindings is refused`() {
            let found = messages(of: "@Table struct Box { let id: Int; let a: Int, b: Int }")
            #expect(found.contains("Table property must contain a single value representing one or more columns"))
        }

        @Test func `a table that declares its primary keeps it`() {
            let declared = expansion(of: #"@Table struct Box { static var primary: SQL.Primary { SQL.Primary(name: "b") }; let id: Int }"#)
            #expect(declared.split(separator: "static var primary", omittingEmptySubsequences: false).count == 2)
            let derived = expansion(of: "@Table struct Box { let id: Int }")
            #expect(derived.contains(#"SQL.Primary(name: "box")"#))
        }

        @Test func `a column whose Swift name is a member of every table is refused`() {
            for name in ["primary", "field", "fragment", "output"] {
                let found = messages(of: "@Table struct Box { let id: Int; let \(name): Int }")
                #expect(found.contains { $0.hasPrefix("'\(name)' is a member of every table and column") })
            }
            #expect(messages(of: "@Table enum Kind { case primary(Int) }").contains { $0.hasPrefix("'primary' is a member") })
        }

        @Test func `a column name that is not a non-empty string literal is refused`() {
            #expect(messages(of: #"@Table struct Box { let id: Int; @Column("") let a: Int }"#).contains("Argument must be a non-empty string literal"))
        }

        @Test func `a column representation that is not a type literal is refused`() {
            for argument in ["Int", "Int.Type", ".self"] {
                #expect(messages(of: "@Table struct Box { let id: Int; @Column(as: \(argument)) let a: Int }") == ["Argument 'as' must be a type literal"])
            }
        }

        @Test func `a second primary key is refused`() {
            let found = messages(of: "@Table struct Box { @Column(primaryKey: true) let a: Int; @Column(primaryKey: true) let b: Int }")
            #expect(found.contains { $0.hasPrefix("'@Table' only supports a single primary key field") })
        }

        @Test func `the fix for a second primary key takes the argument away, and empty parentheses with it`() {
            #expect(fixes(of: "@Table struct Box { @Column(primaryKey: true) let a: Int; @Column(primaryKey: true) let b: Int }") == ["@Column"])
            #expect(
                fixes(of: #"@Table struct Box { @Column(primaryKey: true) let a: Int; @Column("c", primaryKey: true) let b: Int }"#) == [#"@Column("c")"#]
            )
        }

        @Test func `the fix for lazyInitializable on an optional column takes the argument away`() {
            #expect(fixes(of: "@Table struct Box { let id: Int; @Column(lazyInitializable: true) var a: Int? }") == ["@Column"])
            #expect(fixes(of: #"@Table struct Box { let id: Int; @Column("b", lazyInitializable: true) var a: Int? }"#) == [#"@Column("b")"#])
        }

        @Test func `a draft of something that is no type literal is refused`() {
            for source in ["@_Draft(5) struct Box { let id: Int }", "@_Draft(note) struct Box { let id: Int }"] {
                #expect(messages(of: source, macros: ["_Draft": TableMacro.self]).contains("Argument must be a type literal"))
            }
        }

        @Test func `a generated column declared with var is refused`() {
            let found = messages(of: "@Table struct Box { let id: Int; @Column(generated: .stored) var a: Int }")
            #expect(found.contains("Generated column property must be declared with a 'let'"))
        }

        @Test func `lazyInitializable on an optional column warns that it has no effect`() {
            let found = messages(of: "@Table struct Box { let id: Int; @Column(lazyInitializable: true) var a: Int? }")
            #expect(found.contains("Argument 'lazyInitializable' has no effect on optional column 'a'"))
        }

        @Test func `an unknown argument of a column is refused`() {
            #expect(messages(of: "@Table struct Box { let id: Int; @Column(width: 1) let a: Int }") == ["Unexpected argument: width"])
        }

        @Test func `a property without a type or a value has nothing to check`() {
            #expect(!expansion(of: "@Table struct Box { let id }").contains("ColumnCheck("))
        }

        @Test func `a struct without a stored column is refused`() {
            let found = messages(of: "@Table struct Box { var id: Int { 0 } }")
            #expect(found.contains("'@Table' requires at least one stored column property to be defined on 'Box'"))
        }

        @Test func `an enum without a case is refused`() {
            #expect(messages(of: "@Table enum Kind {}").contains("'@Table' requires at least one case to be defined on 'Kind'"))
        }

        @Test func `an enum case without a single associated value is refused`() {
            let found = messages(of: "@Table enum Kind { case a(Int, Int) }")
            #expect(found.contains("Table case must contain a single associated value representing one or more columns"))
        }

        @Test func `an ephemeral enum case is refused`() {
            #expect(messages(of: "@Table enum Kind { @Ephemeral case a(Int) }").contains("Table case cannot be ephemeral"))
        }

        @Test func `an enum column name that is not a non-empty string literal is refused`() {
            #expect(messages(of: #"@Table enum Kind { @Column("") case a(Int) }"#).contains("Argument must be a non-empty string literal"))
        }

        @Test func `an enum column representation that is not a type literal is refused`() {
            for argument in ["Int", "Int.Type", ".self"] {
                #expect(messages(of: "@Table enum Kind { @Column(as: \(argument)) case a(Int) }") == ["Argument 'as' must be a type literal"])
            }
        }

        @Test func `a primary key on an enum column is refused`() {
            let found = messages(of: "@Table enum Kind { @Column(primaryKey: true) case a(Int) }")
            #expect(found.contains("Argument 'primaryKey' is not supported on enum table columns"))
        }

        @Test func `a generated enum column is refused`() {
            let found = messages(of: "@Table enum Kind { @Column(generated: .stored) case a(Int) }")
            #expect(found.contains("Argument 'generated' is not supported on enum table columns"))
        }

        @Test func `lazyInitializable on an enum column is refused`() {
            let found = messages(of: "@Table enum Kind { @Column(lazyInitializable: true) case a(Int) }")
            #expect(found.contains("Argument 'lazyInitializable' is not supported on enum table columns"))
        }

        @Test func `an unknown argument of an enum column is refused`() {
            #expect(messages(of: "@Table enum Kind { @Column(width: 1) case a(Int) }") == ["Unexpected argument: width"])
        }
    }
}

extension `SQL Macros Tests` {
    @Suite
    struct `SQL macro diagnostics` {
        @Test func `sql without an argument is refused`() {
            #expect(messages(of: "let a = #sql()").contains("#sql requires at least one argument"))
        }

        @Test func `a bind inside a quoted string is refused`() {
            let found = messages(of: #"let a = #sql("SELECT 'a\(name)'")"#)
            #expect(found.contains { $0.hasPrefix(#"Bind after opening "'" in SQL string, producing invalid fragment"#) })
        }

        @Test func `an unclosed delimiter warns`() {
            let found = messages(of: #"let a = #sql("SELECT (1")"#)
            #expect(found.contains { $0.hasPrefix("Cannot find ')' to match opening '(' in SQL string") })
        }

        @Test func `an unopened delimiter warns`() {
            let found = messages(of: #"let a = #sql("SELECT 1)")"#)
            #expect(found.contains { $0.hasPrefix("Cannot find '(' to match closing ')' in SQL string") })
        }
    }
}
