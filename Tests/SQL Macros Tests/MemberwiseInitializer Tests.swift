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
    )
    .description
}

private func initializer(ofDraftFrom properties: String, access: String = "public") -> [String] {
    expansion(of: "@Table \(access) struct Box { \(access) let id: Int; \(properties) }")
        .split(separator: "\n")
        .drop { !$0.contains("struct Draft") }
        .prefix { !$0.contains("extension Box") }
        .drop { !$0.contains("init(") }
        .prefix { !$0.contains("}") }
        .map { String($0.drop(while: \.isWhitespace)) }
}

@Suite struct `MemberwiseInitializer Tests` {
    @Test func `a property that can change has the default it is written with`() {
        #expect(
            initializer(
                ofDraftFrom: """
                    public var count = 1; public var share = 0.5; public var seen = false; public var note: String?; \
                    public var limit = Optional(3); public var made: () -> Void = run; public let code: String
                    """
            ) == [
                "public init(",
                "id: Int? = nil,",
                "count: Swift.Int = 1,",
                "share: Swift.Double = 0.5,",
                "seen: Swift.Bool = false,",
                "note: String? = nil,",
                "limit: Swift.Optional<Swift.Int> = Optional(3),",
                "made: @escaping () -> Void = run,",
                "code: String",
                ") {",
                "self.id = id",
                "self.count = count",
                "self.share = share",
                "self.seen = seen",
                "self.note = note",
                "self.limit = limit",
                "self.made = made",
                "self.code = code",
            ]
        )
    }

    @Test func `a function with attributes of its own escapes too`() {
        #expect(
            initializer(ofDraftFrom: "public var made: @Sendable () -> Void; public var name: String!").prefix(4) == [
                "public init(", "id: Int? = nil,", "made: @escaping @Sendable () -> Void,", "name: String! = nil",
            ]
        )
    }

    @Test func `a constant with a value is no parameter`() {
        #expect(
            initializer(ofDraftFrom: "public let kind = 1") == [
                "public init(", "id: Int? = nil", ") {", "self.id = id",
            ]
        )
    }

    @Test func `a draft without a column to set is made from nothing`() {
        let expanded = expansion(of: "@Table public struct Box { @Column(primaryKey: true, generated: .virtual) public let id: Int }")
        #expect(expanded.contains("public init() {"))
    }

    @Test func `a package draft takes public and package properties`() {
        #expect(
            initializer(ofDraftFrom: "public var count: Int", access: "package") == [
                "package init(", "id: Int? = nil,", "count: Int", ") {", "self.id = id", "self.count = count",
            ]
        )
    }

    @Test func `a property that the initializer cannot set as written leaves it out`() {
        for property in [
            "package var count: Int", "private(set) var count: Int",
            "@Clamped public var count: Int", "public var count = make()", "public var count = Optional.some(1)",
            "public var count = Optional(make())", "public var count = Optional(some: 1)",
        ] {
            #expect(initializer(ofDraftFrom: property) == [])
        }
        #expect(initializer(ofDraftFrom: "public private(set) var count: Int").contains("count: Int"))
    }
}
