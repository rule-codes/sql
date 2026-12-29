import SQL_Macros_Implementation
import SwiftParser
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacros
import Testing

private func expansion(of source: String, lacking: [TypeSyntax] = []) -> String {
    let file = Parser.parse(source: source)
    let context = BasicMacroExpansionContext(
        sourceFiles: [file: .init(moduleName: "TestModule", fullFilePath: "test.swift")]
    )
    let spec = MacroSpec(type: TableMacro.self, conformances: lacking)
    return file.expand(
        macroSpecs: ["Table": spec, "Selection": spec],
        contextGenerator: { syntax in
            BasicMacroExpansionContext(sharingWith: context, lexicalContext: syntax.allMacroLexicalContexts())
        }
    ).description
}

private func type(_ name: String) -> TypeSyntax {
    TypeSyntax(IdentifierTypeSyntax(name: .identifier(name)))
}

private let notCodable = [type("Decodable"), type("Encodable")]

@Suite struct `TableMacro.codingMembers Tests` {
    @Test func `a renamed column gives coding keys with the column names`() {
        for attribute in ["@Table", "@Selection"] {
            let expanded = expansion(of: #"\#(attribute) struct Parcel { let id: Int; @Column("sent_to") var recipient: String }"#)
            #expect(expanded.contains("private enum CodingKeys: Swift.String, Swift.CodingKey"))
            #expect(expanded.contains("case id\n"))
            #expect(expanded.contains(#"case recipient = "sent_to""#))
            #expect(!expanded.contains("init(from decoder"))
        }
    }

    @Test func `an enum table with a renamed column codes one key for each case`() {
        let source = #"@Table enum Contact { @Column("phone_number") case phone(String); case mail(address: String) }"#
        let expanded = expansion(of: source)
        #expect(expanded.contains(#"case phone = "phone_number""#))
        #expect(expanded.contains("self = .phone(value)"))
        #expect(expanded.contains("self = .mail(address: value)"))
        #expect(expanded.contains("try container.encode(value, forKey: .mail)"))

        let decodable = expansion(of: source, lacking: [type("Encodable")])
        #expect(decodable.contains("init(from decoder"))
        #expect(!decodable.contains("func encode(to encoder"))

        let encodable = expansion(of: source, lacking: [type("Decodable")])
        #expect(!encodable.contains("init(from decoder"))
        #expect(encodable.contains("func encode(to encoder"))
    }

    @Test func `a type with coding keys of its own keeps its coding`() {
        for source in [
            #"@Table struct Parcel { @Column("sent_to") var recipient: String; enum CodingKeys: CodingKey { case recipient } }"#,
            #"@Table enum Contact { @Column("phone_number") case phone(String); enum CodingKeys: CodingKey { case phone } }"#,
        ] {
            let expanded = expansion(of: source)
            #expect(expanded.split(separator: "enum CodingKeys", omittingEmptySubsequences: false).count == 2)
            #expect(!expanded.contains("init(from decoder"))
            #expect(!expanded.contains("func encode(to encoder"))
        }
    }

    @Test func `an encoder of a table's own is told from another function by its name and label`() {
        for (function, count) in [("encode(to", 0), ("encode(with", 1), ("write(to", 1)] {
            let expanded = expansion(
                of: #"@Table enum Contact { @Column("phone_number") case phone(String); func \#(function) other: Int) {} }"#
            )
            #expect(expanded.split(separator: "\n").count { $0.contains("func encode(to encoder") } == count)
        }
    }

    @Test func `a table without a renamed column, or not Codable, gets no coding members`() {
        for source in [
            "@Table struct Parcel { let id: Int; var recipient: String }",
            "@Table enum Contact { case phone(String) }",
        ] {
            #expect(expansion(of: source) == expansion(of: source, lacking: notCodable))
            #expect(!expansion(of: source).contains("CodingKeys"))
        }
        for source in [
            #"@Table struct Parcel { @Column("sent_to") var recipient: String }"#,
            #"@Table enum Contact { @Column("phone_number") case phone(String) }"#,
        ] {
            let expanded = expansion(of: source, lacking: notCodable)
            #expect(!expanded.contains("CodingKeys"))
            #expect(!expanded.contains("init(from decoder"))
            #expect(!expanded.contains("func encode(to encoder"))
        }
    }
}
