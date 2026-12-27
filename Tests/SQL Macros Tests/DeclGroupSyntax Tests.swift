import SQL_Macros_Implementation
import SwiftParser
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacros
import Testing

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

@Suite struct `DeclGroupSyntax Tests` {
    @Test func `a table inside a private type gives its members to the file`() {
        for outer in ["struct", "enum", "class", "actor", "extension"] {
            for access in ["private", "fileprivate"] {
                let hidden = expansion(of: "\(access) \(outer) Outer { @Table struct Box { let id: Int } }")
                #expect(hidden.contains("fileprivate nonisolated static var primary"))
            }
            let open = expansion(of: "public \(outer) Outer { @Table struct Box { let id: Int } }")
            #expect(!open.contains("fileprivate"))
        }
    }

    @Test func `the access of a table is found among its other modifiers`() {
        let expanded = expansion(of: "nonisolated package struct Other {}\n@Table nonisolated package struct Box { let id: Int }")
        #expect(expanded.contains("package nonisolated static var primary"))
    }

    @Test func `a column stated as the primary key takes the place of the one named id`() {
        for (argument, key) in [("primaryKey: true", "code"), ("primaryKey: false", "id")] {
            let expanded = expansion(of: "@Table struct Box { let id: Int; @Column(\(argument)) let code: Int }")
            #expect(
                expanded.contains(
                    #"_PrimaryKeyDefault var primaryKey = SQL::_TableColumn<QueryValue, Int>.for("\#(key)", keyPath: \QueryValue.\#(key))"#
                )
            )
        }
    }

    @Test func `a property that is computed or left out is no column`() {
        let expanded = expansion(
            of: """
                @Table struct Box {
                  let id: Int
                  var twice: Int { get { id } set {} }
                  var whole: Int { id }
                  @MainActor @Ephemeral var seen = false
                  var kept: Int { didSet {} }
                }
                """
        )
        for name in ["twice", "whole", "seen"] {
            #expect(!expanded.contains(#""\#(name)""#))
        }
        #expect(expanded.contains(#""kept""#))
    }

    @Test func `a column named by a keyword is stored without its backticks`() {
        let expanded = expansion(of: "@Table struct Box { let id: Int; let `default`: Int }")
        #expect(expanded.contains(#""default""#))
        #expect(!expanded.contains(#""`default`""#))
    }

    @Test func `Self in a column becomes the name of the table`() {
        let expanded = expansion(of: "@Table struct Box { let id: Int; var make: () -> Self = Self.made }")
        #expect(expanded.contains("() -> Box = Box.made"))
    }
}
