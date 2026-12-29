import SQL_Macros_Implementation
import SwiftParser
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacros
import SwiftSyntaxMacrosGenericTestSupport
import Testing

func expectExpansion(
    of source: String,
    to expansion: String,
    macros: [String: any Macro.Type],
    diagnostics: [DiagnosticSpec] = [],
    fixing: String? = nil,
    to fixed: String? = nil,
    fileID: StaticString = #fileID,
    file: StaticString = #filePath,
    line: UInt = #line,
    column: UInt = #column
) {
    expectExpansion(
        of: source,
        to: expansion,
        specs: macros.mapValues { MacroSpec(type: $0) },
        diagnostics: diagnostics,
        fixing: fixing,
        to: fixed,
        fileID: fileID,
        file: file,
        line: line,
        column: column
    )
}

func expectExpansion(
    of source: String,
    to expansion: String,
    specs: [String: MacroSpec],
    diagnostics: [DiagnosticSpec] = [],
    fixing: String? = nil,
    to fixed: String? = nil,
    fileID: StaticString = #fileID,
    file: StaticString = #filePath,
    line: UInt = #line,
    column: UInt = #column
) {
    assertMacroExpansion(
        source,
        expandedSource: expansion,
        diagnostics: diagnostics,
        macroSpecs: specs,
        applyFixIts: fixing.map { [$0] },
        fixedSource: fixed,
        indentationWidth: .spaces(2),
        failureHandler: { failure in
            Issue.record(
                Comment(rawValue: failure.message),
                sourceLocation: SourceLocation(
                    fileID: failure.location.fileID,
                    filePath: failure.location.filePath,
                    line: failure.location.line,
                    column: failure.location.column
                )
            )
        },
        fileID: fileID,
        filePath: file,
        line: line,
        column: column
    )
}

private func assertTableMacro(
    _ source: () -> String,
    macros: [String: MacroSpec] = ["Table": MacroSpec(type: TableMacro.self)],
    expansion: () -> String,
    fileID: StaticString = #fileID,
    file: StaticString = #filePath,
    line: UInt = #line,
    column: UInt = #column
) {
    expectExpansion(of: source(), to: expansion(), specs: macros, fileID: fileID, file: file, line: line, column: column)
}

enum `SQL Macros Tests` {}

extension `SQL Macros Tests` {
    @Suite
    struct `Table macro` {
        @Test func `availability inside a condition stands on its own lines before the extension`() {
            let file = Parser.parse(
                source: """
                    #if os(iOS)
                    @available(iOS 18, *)
                    #endif
                    @Table
                    struct Reminder {
                      let id: Int
                    }
                    """
            )
            let context = BasicMacroExpansionContext(
                sourceFiles: [file: .init(moduleName: "Module", fullFilePath: "/Reminder.swift")]
            )
            let expansion = file.expand(
                macroSpecs: ["Table": MacroSpec(type: TableMacro.self)],
                contextGenerator: { _ in context }
            )

            #expect(expansion.description.contains("#if os(iOS)\n@available(iOS 18, *)\n#endif\nnonisolated extension"))
        }

        @Test func `a table names its columns through SQL module selectors`() {
            assertTableMacro {
                """
                @Table
                struct Reminder {
                  let id: Int
                }
                """
            } expansion: {
                #"""
                struct Reminder {
                  @SQL_Macros::ColumnCheck(Int.self)
                  let id: Int

                  nonisolated struct Definition: SQL::SQL.Definition, SQL::SQL.Keyed.Definition {
                    typealias QueryValue = Reminder
                    typealias PrimaryKey = Int
                    @SQL_Macros::_ColumnDefinition var id = SQL::_TableColumn<QueryValue, Int>.for("id", keyPath: \QueryValue.id)
                    @SQL_Macros::_PrimaryKeyDefault var primaryKey = SQL::_TableColumn<QueryValue, Int>.for("id", keyPath: \QueryValue.id)
                    @_optimize(none)
                    static var all: [SQL::SQL.Column<QueryValue>] {
                      var all: [SQL::SQL.Column<QueryValue>] = []
                      all.append(contentsOf: QueryValue.columns.id._columns)
                      return all
                    }
                    @_optimize(none)
                    static var writable: [SQL::SQL.Column<QueryValue>] {
                      var writable: [SQL::SQL.Column<QueryValue>] = []
                      writable.append(contentsOf: QueryValue.columns.id._writableColumns)
                      return writable
                    }
                    var fragment: ISO.`9075`.`2`.Fragment {
                      "\(self.id)"
                    }
                  }

                  nonisolated struct Selection: SQL::SQL.Selection {
                    typealias QueryValue = Reminder
                    let all: [ISO.`9075`.`2`.Fragment]
                    init(
                      id: some SQL::SQL.Query.Expression<Int>
                    ) {
                      var all: [ISO.`9075`.`2`.Fragment] = []
                      all.append(contentsOf: id._allFragments)
                      self.all = all
                    }
                  }

                  @_Draft(Reminder.self)
                  struct Draft: SQL::SQL.Draft, SQL::SQL.Query.Partial {
                    typealias SourceTable = Reminder
                    var id: Int?
                  }

                  typealias QueryValue = Self

                  typealias From = Swift.Never

                  nonisolated static var columns: Self.Definition {
                    Self.Definition()
                  }

                  nonisolated static var _columnWidth: Cardinal::Cardinal {
                    var columnWidth: Cardinal::Cardinal = 0
                    columnWidth = columnWidth.add.saturating(Int._columnWidth)
                    return columnWidth
                  }

                  nonisolated static var primary: SQL::SQL.Primary {
                    SQL::SQL.Primary(name: "reminder")
                  }
                }

                nonisolated extension Reminder: SQL::SQL.Table, SQL::SQL.Keyed.Table, SQL::SQL.Query.Partial, SQL::_SelectSource {
                  nonisolated init(decoder: inout some SQL::SQL.Query.Decoder & ~Swift.Escapable) throws(SQL::SQL.Query.Decoding.Error) {
                    let id = try decoder.decode(Self.columns.id)
                    guard let id else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    self.id = id
                  }
                }
                """#
            }
        }

        @Test func `a public draft spells its memberwise initializer publicly`() {
            assertTableMacro {
                """
                @Table
                public struct Reminder {
                  public let id: Int
                  public let listID: Int
                  public var title: String = "Untitled"
                  public var notes: String?
                  public var priority: Optional<Int>
                  public var isCompleted = false
                  public var isOverdue: Bool { false }
                  public static let limit = 10
                }
                """
            } expansion: {
                #"""
                public struct Reminder {
                  @SQL_Macros::ColumnCheck(Int.self)
                  public let id: Int
                  @SQL_Macros::ColumnCheck(Int.self)
                  public let listID: Int
                  @SQL_Macros::ColumnCheck(String.self)
                  public var title: String = "Untitled"
                  @SQL_Macros::ColumnCheck(String?.self)
                  public var notes: String?
                  @SQL_Macros::ColumnCheck(Optional<Int>.self)
                  public var priority: Optional<Int>
                  @SQL_Macros::ColumnCheck(Swift.Bool.self)
                  public var isCompleted = false
                  public var isOverdue: Bool { false }
                  public static let limit = 10

                  public nonisolated struct Definition: SQL::SQL.Definition, SQL::SQL.Keyed.Definition {
                    public typealias QueryValue = Reminder
                    public typealias PrimaryKey = Int
                    @SQL_Macros::_ColumnDefinition public var id = SQL::_TableColumn<QueryValue, Int>.for("id", keyPath: \QueryValue.id)
                    @SQL_Macros::_PrimaryKeyDefault public var primaryKey = SQL::_TableColumn<QueryValue, Int>.for("id", keyPath: \QueryValue.id)
                    @SQL_Macros::_ColumnDefinition public var listID = SQL::_TableColumn<QueryValue, Int>.for("listID", keyPath: \QueryValue.listID)
                    @SQL_Macros::_ColumnDefinition public var title = SQL::_TableColumn<QueryValue, String>.for("title", keyPath: \QueryValue.title)
                    @SQL_Macros::_ColumnDefinition public var notes = SQL::_TableColumn<QueryValue, String?>.for("notes", keyPath: \QueryValue.notes)
                    @SQL_Macros::_ColumnDefinition public var priority = SQL::_TableColumn<QueryValue, Optional<Int>>.for("priority", keyPath: \QueryValue.priority)
                    @SQL_Macros::_ColumnDefinition public var isCompleted = SQL::_TableColumn<QueryValue, Swift.Bool>.for("isCompleted", keyPath: \QueryValue.isCompleted)
                    @_optimize(none)
                    public static var all: [SQL::SQL.Column<QueryValue>] {
                      var all: [SQL::SQL.Column<QueryValue>] = []
                      all.append(contentsOf: QueryValue.columns.id._columns)
                      all.append(contentsOf: QueryValue.columns.listID._columns)
                      all.append(contentsOf: QueryValue.columns.title._columns)
                      all.append(contentsOf: QueryValue.columns.notes._columns)
                      all.append(contentsOf: QueryValue.columns.priority._columns)
                      all.append(contentsOf: QueryValue.columns.isCompleted._columns)
                      return all
                    }
                    @_optimize(none)
                    public static var writable: [SQL::SQL.Column<QueryValue>] {
                      var writable: [SQL::SQL.Column<QueryValue>] = []
                      writable.append(contentsOf: QueryValue.columns.id._writableColumns)
                      writable.append(contentsOf: QueryValue.columns.listID._writableColumns)
                      writable.append(contentsOf: QueryValue.columns.title._writableColumns)
                      writable.append(contentsOf: QueryValue.columns.notes._writableColumns)
                      writable.append(contentsOf: QueryValue.columns.priority._writableColumns)
                      writable.append(contentsOf: QueryValue.columns.isCompleted._writableColumns)
                      return writable
                    }
                    public var fragment: ISO.`9075`.`2`.Fragment {
                      "\(self.id), \(self.listID), \(self.title), \(self.notes), \(self.priority), \(self.isCompleted)"
                    }
                  }

                  public nonisolated struct Selection: SQL::SQL.Selection {
                    public typealias QueryValue = Reminder
                    public let all: [ISO.`9075`.`2`.Fragment]
                    public init(
                      id: some SQL::SQL.Query.Expression<Int>,
                      listID: some SQL::SQL.Query.Expression<Int>,
                      title: some SQL::SQL.Query.Expression<String> = String(output: "Untitled"),
                      notes: some SQL::SQL.Query.Expression<String?> = Optional<String>(output: nil),
                      priority: some SQL::SQL.Query.Expression<Optional<Int>> = Optional<Int>(output: nil),
                      isCompleted: some SQL::SQL.Query.Expression<Swift.Bool> = Swift.Bool(output: false)
                    ) {
                      var all: [ISO.`9075`.`2`.Fragment] = []
                      all.append(contentsOf: id._allFragments)
                      all.append(contentsOf: listID._allFragments)
                      all.append(contentsOf: title._allFragments)
                      all.append(contentsOf: notes._allFragments)
                      all.append(contentsOf: priority._allFragments)
                      all.append(contentsOf: isCompleted._allFragments)
                      self.all = all
                    }
                  }

                  @_Draft(Reminder.self)
                  public struct Draft: SQL::SQL.Draft, SQL::SQL.Query.Partial {
                    public typealias SourceTable = Reminder
                    public var id: Int?
                    public let listID: Int
                    public var title: String = "Untitled"
                    public var notes: String?
                    public var priority: Optional<Int>
                    public var isCompleted = false
                    public init(
                      id: Int? = nil,
                      listID: Int,
                      title: String = "Untitled",
                      notes: String? = nil,
                      priority: Optional<Int>,
                      isCompleted: Swift.Bool = false
                    ) {
                      self.id = id
                      self.listID = listID
                      self.title = title
                      self.notes = notes
                      self.priority = priority
                      self.isCompleted = isCompleted
                    }
                  }

                  public typealias QueryValue = Self

                  public typealias From = Swift.Never

                  public nonisolated static var columns: Self.Definition {
                    Self.Definition()
                  }

                  public nonisolated static var _columnWidth: Cardinal::Cardinal {
                    var columnWidth: Cardinal::Cardinal = 0
                    columnWidth = columnWidth.add.saturating(Int._columnWidth)
                    columnWidth = columnWidth.add.saturating(Int._columnWidth)
                    columnWidth = columnWidth.add.saturating(String._columnWidth)
                    columnWidth = columnWidth.add.saturating(Optional<String>._columnWidth)
                    columnWidth = columnWidth.add.saturating(Optional<Int>._columnWidth)
                    columnWidth = columnWidth.add.saturating(Swift.Bool._columnWidth)
                    return columnWidth
                  }

                  public nonisolated static var primary: SQL::SQL.Primary {
                    SQL::SQL.Primary(name: "reminder")
                  }
                }

                nonisolated extension Reminder: SQL::SQL.Table, SQL::SQL.Keyed.Table, SQL::SQL.Query.Partial, SQL::_SelectSource {
                  public nonisolated init(decoder: inout some SQL::SQL.Query.Decoder & ~Swift.Escapable) throws(SQL::SQL.Query.Decoding.Error) {
                    let id = try decoder.decode(Self.columns.id)
                    let listID = try decoder.decode(Self.columns.listID)
                    let title = try decoder.decode(Self.columns.title)
                    self.notes = try decoder.decode(Self.columns.notes)
                    self.priority = try decoder.decode(Self.columns.priority)
                    let isCompleted = try decoder.decode(Self.columns.isCompleted)
                    guard let id else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    guard let listID else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    guard let title else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    guard let isCompleted else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    self.id = id
                    self.listID = listID
                    self.title = title
                    self.isCompleted = isCompleted
                  }
                }
                """#
            }
        }

        @Test func `an internal draft keeps the implicit memberwise initializer`() {
            assertTableMacro {
                """
                @Table
                struct Reminder {
                  let id: Int
                  var title = ""
                  var notes: String?
                }
                """
            } expansion: {
                #"""
                struct Reminder {
                  @SQL_Macros::ColumnCheck(Int.self)
                  let id: Int
                  @SQL_Macros::ColumnCheck(Swift.String.self)
                  var title = ""
                  @SQL_Macros::ColumnCheck(String?.self)
                  var notes: String?

                  nonisolated struct Definition: SQL::SQL.Definition, SQL::SQL.Keyed.Definition {
                    typealias QueryValue = Reminder
                    typealias PrimaryKey = Int
                    @SQL_Macros::_ColumnDefinition var id = SQL::_TableColumn<QueryValue, Int>.for("id", keyPath: \QueryValue.id)
                    @SQL_Macros::_PrimaryKeyDefault var primaryKey = SQL::_TableColumn<QueryValue, Int>.for("id", keyPath: \QueryValue.id)
                    @SQL_Macros::_ColumnDefinition var title = SQL::_TableColumn<QueryValue, Swift.String>.for("title", keyPath: \QueryValue.title)
                    @SQL_Macros::_ColumnDefinition var notes = SQL::_TableColumn<QueryValue, String?>.for("notes", keyPath: \QueryValue.notes)
                    @_optimize(none)
                    static var all: [SQL::SQL.Column<QueryValue>] {
                      var all: [SQL::SQL.Column<QueryValue>] = []
                      all.append(contentsOf: QueryValue.columns.id._columns)
                      all.append(contentsOf: QueryValue.columns.title._columns)
                      all.append(contentsOf: QueryValue.columns.notes._columns)
                      return all
                    }
                    @_optimize(none)
                    static var writable: [SQL::SQL.Column<QueryValue>] {
                      var writable: [SQL::SQL.Column<QueryValue>] = []
                      writable.append(contentsOf: QueryValue.columns.id._writableColumns)
                      writable.append(contentsOf: QueryValue.columns.title._writableColumns)
                      writable.append(contentsOf: QueryValue.columns.notes._writableColumns)
                      return writable
                    }
                    var fragment: ISO.`9075`.`2`.Fragment {
                      "\(self.id), \(self.title), \(self.notes)"
                    }
                  }

                  nonisolated struct Selection: SQL::SQL.Selection {
                    typealias QueryValue = Reminder
                    let all: [ISO.`9075`.`2`.Fragment]
                    init(
                      id: some SQL::SQL.Query.Expression<Int>,
                      title: some SQL::SQL.Query.Expression<Swift.String> = Swift.String(output: ""),
                      notes: some SQL::SQL.Query.Expression<String?> = Optional<String>(output: nil)
                    ) {
                      var all: [ISO.`9075`.`2`.Fragment] = []
                      all.append(contentsOf: id._allFragments)
                      all.append(contentsOf: title._allFragments)
                      all.append(contentsOf: notes._allFragments)
                      self.all = all
                    }
                  }

                  @_Draft(Reminder.self)
                  struct Draft: SQL::SQL.Draft, SQL::SQL.Query.Partial {
                    typealias SourceTable = Reminder
                    var id: Int?
                    var title = ""
                    var notes: String?
                  }

                  typealias QueryValue = Self

                  typealias From = Swift.Never

                  nonisolated static var columns: Self.Definition {
                    Self.Definition()
                  }

                  nonisolated static var _columnWidth: Cardinal::Cardinal {
                    var columnWidth: Cardinal::Cardinal = 0
                    columnWidth = columnWidth.add.saturating(Int._columnWidth)
                    columnWidth = columnWidth.add.saturating(Swift.String._columnWidth)
                    columnWidth = columnWidth.add.saturating(Optional<String>._columnWidth)
                    return columnWidth
                  }

                  nonisolated static var primary: SQL::SQL.Primary {
                    SQL::SQL.Primary(name: "reminder")
                  }
                }

                nonisolated extension Reminder: SQL::SQL.Table, SQL::SQL.Keyed.Table, SQL::SQL.Query.Partial, SQL::_SelectSource {
                  nonisolated init(decoder: inout some SQL::SQL.Query.Decoder & ~Swift.Escapable) throws(SQL::SQL.Query.Decoding.Error) {
                    let id = try decoder.decode(Self.columns.id)
                    let title = try decoder.decode(Self.columns.title)
                    self.notes = try decoder.decode(Self.columns.notes)
                    guard let id else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    guard let title else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    self.id = id
                    self.title = title
                  }
                }
                """#
            }
        }

        @Test func `a package draft infers literal and optional literal types`() {
            assertTableMacro {
                """
                @Table
                package struct Counter {
                  package var id = 1
                  package var label = "count"
                  package var ratio = 0.5
                  package var isActive = true
                }
                """
            } expansion: {
                #"""
                package struct Counter {
                  @SQL_Macros::ColumnCheck(Swift.Int.self)
                  package var id = 1
                  @SQL_Macros::ColumnCheck(Swift.String.self)
                  package var label = "count"
                  @SQL_Macros::ColumnCheck(Swift.Double.self)
                  package var ratio = 0.5
                  @SQL_Macros::ColumnCheck(Swift.Bool.self)
                  package var isActive = true

                  package nonisolated struct Definition: SQL::SQL.Definition, SQL::SQL.Keyed.Definition {
                    package typealias QueryValue = Counter
                    package typealias PrimaryKey = Swift.Int
                    @SQL_Macros::_ColumnDefinition package var id = SQL::_TableColumn<QueryValue, Swift.Int>.for("id", keyPath: \QueryValue.id)
                    @SQL_Macros::_PrimaryKeyDefault package var primaryKey = SQL::_TableColumn<QueryValue, Swift.Int>.for("id", keyPath: \QueryValue.id)
                    @SQL_Macros::_ColumnDefinition package var label = SQL::_TableColumn<QueryValue, Swift.String>.for("label", keyPath: \QueryValue.label)
                    @SQL_Macros::_ColumnDefinition package var ratio = SQL::_TableColumn<QueryValue, Swift.Double>.for("ratio", keyPath: \QueryValue.ratio)
                    @SQL_Macros::_ColumnDefinition package var isActive = SQL::_TableColumn<QueryValue, Swift.Bool>.for("isActive", keyPath: \QueryValue.isActive)
                    @_optimize(none)
                    package static var all: [SQL::SQL.Column<QueryValue>] {
                      var all: [SQL::SQL.Column<QueryValue>] = []
                      all.append(contentsOf: QueryValue.columns.id._columns)
                      all.append(contentsOf: QueryValue.columns.label._columns)
                      all.append(contentsOf: QueryValue.columns.ratio._columns)
                      all.append(contentsOf: QueryValue.columns.isActive._columns)
                      return all
                    }
                    @_optimize(none)
                    package static var writable: [SQL::SQL.Column<QueryValue>] {
                      var writable: [SQL::SQL.Column<QueryValue>] = []
                      writable.append(contentsOf: QueryValue.columns.id._writableColumns)
                      writable.append(contentsOf: QueryValue.columns.label._writableColumns)
                      writable.append(contentsOf: QueryValue.columns.ratio._writableColumns)
                      writable.append(contentsOf: QueryValue.columns.isActive._writableColumns)
                      return writable
                    }
                    package var fragment: ISO.`9075`.`2`.Fragment {
                      "\(self.id), \(self.label), \(self.ratio), \(self.isActive)"
                    }
                  }

                  package nonisolated struct Selection: SQL::SQL.Selection {
                    package typealias QueryValue = Counter
                    package let all: [ISO.`9075`.`2`.Fragment]
                    package init(
                      id: some SQL::SQL.Query.Expression<Swift.Int> = Swift.Int(output: 1),
                      label: some SQL::SQL.Query.Expression<Swift.String> = Swift.String(output: "count"),
                      ratio: some SQL::SQL.Query.Expression<Swift.Double> = Swift.Double(output: 0.5),
                      isActive: some SQL::SQL.Query.Expression<Swift.Bool> = Swift.Bool(output: true)
                    ) {
                      var all: [ISO.`9075`.`2`.Fragment] = []
                      all.append(contentsOf: id._allFragments)
                      all.append(contentsOf: label._allFragments)
                      all.append(contentsOf: ratio._allFragments)
                      all.append(contentsOf: isActive._allFragments)
                      self.all = all
                    }
                  }

                  @_Draft(Counter.self)
                  package struct Draft: SQL::SQL.Draft, SQL::SQL.Query.Partial {
                    package typealias SourceTable = Counter
                    package var id = Optional(1)
                    package var label = "count"
                    package var ratio = 0.5
                    package var isActive = true
                    package init(
                      id: Swift.Optional<Swift.Int> = Optional(1),
                      label: Swift.String = "count",
                      ratio: Swift.Double = 0.5,
                      isActive: Swift.Bool = true
                    ) {
                      self.id = id
                      self.label = label
                      self.ratio = ratio
                      self.isActive = isActive
                    }
                  }

                  package typealias QueryValue = Self

                  package typealias From = Swift.Never

                  package nonisolated static var columns: Self.Definition {
                    Self.Definition()
                  }

                  package nonisolated static var _columnWidth: Cardinal::Cardinal {
                    var columnWidth: Cardinal::Cardinal = 0
                    columnWidth = columnWidth.add.saturating(Swift.Int._columnWidth)
                    columnWidth = columnWidth.add.saturating(Swift.String._columnWidth)
                    columnWidth = columnWidth.add.saturating(Swift.Double._columnWidth)
                    columnWidth = columnWidth.add.saturating(Swift.Bool._columnWidth)
                    return columnWidth
                  }

                  package nonisolated static var primary: SQL::SQL.Primary {
                    SQL::SQL.Primary(name: "counter")
                  }
                }

                nonisolated extension Counter: SQL::SQL.Table, SQL::SQL.Keyed.Table, SQL::SQL.Query.Partial, SQL::_SelectSource {
                  package nonisolated init(decoder: inout some SQL::SQL.Query.Decoder & ~Swift.Escapable) throws(SQL::SQL.Query.Decoding.Error) {
                    let id = try decoder.decode(Self.columns.id)
                    let label = try decoder.decode(Self.columns.label)
                    let ratio = try decoder.decode(Self.columns.ratio)
                    let isActive = try decoder.decode(Self.columns.isActive)
                    guard let id else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    guard let label else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    guard let ratio else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    guard let isActive else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    self.id = id
                    self.label = label
                    self.ratio = ratio
                    self.isActive = isActive
                  }
                }
                """#
            }
        }

        @Test func `a draft with an unspellable property type keeps the implicit initializer`() {
            assertTableMacro {
                """
                @Table
                public struct Reminder {
                  public let id: Int
                  public var title = String(repeating: "a", count: 2)
                }
                """
            } expansion: {
                #"""
                public struct Reminder {
                  @SQL_Macros::ColumnCheck(Int.self)
                  public let id: Int
                  @SQL_Macros::ColumnCheck(String(repeating: "a", count: 2))
                  public var title = String(repeating: "a", count: 2)

                  public protocol _$ColumnTypes {
                    associatedtype title
                    static var titleDefault: title {
                      get
                    }
                  }

                  public nonisolated enum _$ColumnWitness: _$ColumnTypes {
                    @SQL_Macros::_ColumnDefault
                    public static var titleDefault = String(repeating: "a", count: 2)
                  }

                  public nonisolated struct Definition: SQL::SQL.Definition, SQL::SQL.Keyed.Definition {
                    public typealias QueryValue = Reminder
                    public typealias PrimaryKey = Int
                    @SQL_Macros::_ColumnDefinition public var id = SQL::_TableColumn<QueryValue, Int>.for("id", keyPath: \QueryValue.id)
                    @SQL_Macros::_PrimaryKeyDefault public var primaryKey = SQL::_TableColumn<QueryValue, Int>.for("id", keyPath: \QueryValue.id)
                    @SQL_Macros::_ColumnDefinition public var title = SQL::_TableColumn<QueryValue, _>.for("title", keyPath: \QueryValue.title)
                    @_optimize(none)
                    public static var all: [SQL::SQL.Column<QueryValue>] {
                      var all: [SQL::SQL.Column<QueryValue>] = []
                      all.append(contentsOf: QueryValue.columns.id._columns)
                      all.append(contentsOf: QueryValue.columns.title._columns)
                      return all
                    }
                    @_optimize(none)
                    public static var writable: [SQL::SQL.Column<QueryValue>] {
                      var writable: [SQL::SQL.Column<QueryValue>] = []
                      writable.append(contentsOf: QueryValue.columns.id._writableColumns)
                      writable.append(contentsOf: QueryValue.columns.title._writableColumns)
                      return writable
                    }
                    public var fragment: ISO.`9075`.`2`.Fragment {
                      "\(self.id), \(self.title)"
                    }
                  }

                  public nonisolated struct Selection: SQL::SQL.Selection {
                    public typealias QueryValue = Reminder
                    public let all: [ISO.`9075`.`2`.Fragment]
                    public init(
                      id: some SQL::SQL.Query.Expression<Int>,
                      title: some SQL::SQL.Query.Expression<_$ColumnWitness.title> = _$ColumnWitness.title(output: String(repeating: "a", count: 2))
                    ) {
                      var all: [ISO.`9075`.`2`.Fragment] = []
                      all.append(contentsOf: id._allFragments)
                      all.append(contentsOf: title._allFragments)
                      self.all = all
                    }
                  }

                  @_Draft(Reminder.self)
                  public struct Draft: SQL::SQL.Draft, SQL::SQL.Query.Partial {
                    public typealias SourceTable = Reminder
                    public var id: Int?
                    public var title = String(repeating: "a", count: 2)
                  }

                  public typealias QueryValue = Self

                  public typealias From = Swift.Never

                  public nonisolated static var columns: Self.Definition {
                    Self.Definition()
                  }

                  public nonisolated static var _columnWidth: Cardinal::Cardinal {
                    var columnWidth: Cardinal::Cardinal = 0
                    columnWidth = columnWidth.add.saturating(Int._columnWidth)
                    columnWidth = columnWidth.add.saturating(SQL::_columnWidth(\Self.title))
                    return columnWidth
                  }

                  public nonisolated static var primary: SQL::SQL.Primary {
                    SQL::SQL.Primary(name: "reminder")
                  }
                }

                nonisolated extension Reminder: SQL::SQL.Table, SQL::SQL.Keyed.Table, SQL::SQL.Query.Partial, SQL::_SelectSource {
                  public nonisolated init(decoder: inout some SQL::SQL.Query.Decoder & ~Swift.Escapable) throws(SQL::SQL.Query.Decoding.Error) {
                    let id = try decoder.decode(Self.columns.id)
                    let title = try decoder.decode(Self.columns.title)
                    guard let id else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    guard let title else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    self.id = id
                    self.title = title
                  }
                }
                """#
            }
        }

        @Test func `a public draft with an internal property keeps the implicit initializer`() {
            assertTableMacro {
                """
                @Table
                public struct Reminder {
                  public let id: Int
                  var title = ""
                }
                """
            } expansion: {
                #"""
                public struct Reminder {
                  @SQL_Macros::ColumnCheck(Int.self)
                  public let id: Int
                  @SQL_Macros::ColumnCheck(Swift.String.self)
                  var title = ""

                  public nonisolated struct Definition: SQL::SQL.Definition, SQL::SQL.Keyed.Definition {
                    public typealias QueryValue = Reminder
                    public typealias PrimaryKey = Int
                    @SQL_Macros::_ColumnDefinition public var id = SQL::_TableColumn<QueryValue, Int>.for("id", keyPath: \QueryValue.id)
                    @SQL_Macros::_PrimaryKeyDefault public var primaryKey = SQL::_TableColumn<QueryValue, Int>.for("id", keyPath: \QueryValue.id)
                    @SQL_Macros::_ColumnDefinition public var title = SQL::_TableColumn<QueryValue, Swift.String>.for("title", keyPath: \QueryValue.title)
                    @_optimize(none)
                    public static var all: [SQL::SQL.Column<QueryValue>] {
                      var all: [SQL::SQL.Column<QueryValue>] = []
                      all.append(contentsOf: QueryValue.columns.id._columns)
                      all.append(contentsOf: QueryValue.columns.title._columns)
                      return all
                    }
                    @_optimize(none)
                    public static var writable: [SQL::SQL.Column<QueryValue>] {
                      var writable: [SQL::SQL.Column<QueryValue>] = []
                      writable.append(contentsOf: QueryValue.columns.id._writableColumns)
                      writable.append(contentsOf: QueryValue.columns.title._writableColumns)
                      return writable
                    }
                    public var fragment: ISO.`9075`.`2`.Fragment {
                      "\(self.id), \(self.title)"
                    }
                  }

                  public nonisolated struct Selection: SQL::SQL.Selection {
                    public typealias QueryValue = Reminder
                    public let all: [ISO.`9075`.`2`.Fragment]
                    public init(
                      id: some SQL::SQL.Query.Expression<Int>,
                      title: some SQL::SQL.Query.Expression<Swift.String> = Swift.String(output: "")
                    ) {
                      var all: [ISO.`9075`.`2`.Fragment] = []
                      all.append(contentsOf: id._allFragments)
                      all.append(contentsOf: title._allFragments)
                      self.all = all
                    }
                  }

                  @_Draft(Reminder.self)
                  public struct Draft: SQL::SQL.Draft, SQL::SQL.Query.Partial {
                    public typealias SourceTable = Reminder
                    public var id: Int?
                    var title = ""
                  }

                  public typealias QueryValue = Self

                  public typealias From = Swift.Never

                  public nonisolated static var columns: Self.Definition {
                    Self.Definition()
                  }

                  public nonisolated static var _columnWidth: Cardinal::Cardinal {
                    var columnWidth: Cardinal::Cardinal = 0
                    columnWidth = columnWidth.add.saturating(Int._columnWidth)
                    columnWidth = columnWidth.add.saturating(Swift.String._columnWidth)
                    return columnWidth
                  }

                  public nonisolated static var primary: SQL::SQL.Primary {
                    SQL::SQL.Primary(name: "reminder")
                  }
                }

                nonisolated extension Reminder: SQL::SQL.Table, SQL::SQL.Keyed.Table, SQL::SQL.Query.Partial, SQL::_SelectSource {
                  public nonisolated init(decoder: inout some SQL::SQL.Query.Decoder & ~Swift.Escapable) throws(SQL::SQL.Query.Decoding.Error) {
                    let id = try decoder.decode(Self.columns.id)
                    let title = try decoder.decode(Self.columns.title)
                    guard let id else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    guard let title else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    self.id = id
                    self.title = title
                  }
                }
                """#
            }
        }

        @Test func `a package table without a draft gives its members package access`() {
            assertTableMacro {
                """
                @Table
                package struct Tag {
                  package let title: String
                }
                """
            } expansion: {
                #"""
                package struct Tag {
                  @SQL_Macros::ColumnCheck(String.self)
                  package let title: String

                  package nonisolated struct Definition: SQL::SQL.Definition {
                    package typealias QueryValue = Tag
                    @SQL_Macros::_ColumnDefinition package var title = SQL::_TableColumn<QueryValue, String>.for("title", keyPath: \QueryValue.title)
                    @_optimize(none)
                    package static var all: [SQL::SQL.Column<QueryValue>] {
                      var all: [SQL::SQL.Column<QueryValue>] = []
                      all.append(contentsOf: QueryValue.columns.title._columns)
                      return all
                    }
                    @_optimize(none)
                    package static var writable: [SQL::SQL.Column<QueryValue>] {
                      var writable: [SQL::SQL.Column<QueryValue>] = []
                      writable.append(contentsOf: QueryValue.columns.title._writableColumns)
                      return writable
                    }
                    package var fragment: ISO.`9075`.`2`.Fragment {
                      "\(self.title)"
                    }
                  }

                  package nonisolated struct Selection: SQL::SQL.Selection {
                    package typealias QueryValue = Tag
                    package let all: [ISO.`9075`.`2`.Fragment]
                    package init(
                      title: some SQL::SQL.Query.Expression<String>
                    ) {
                      var all: [ISO.`9075`.`2`.Fragment] = []
                      all.append(contentsOf: title._allFragments)
                      self.all = all
                    }
                  }

                  package typealias QueryValue = Self

                  package typealias From = Swift.Never

                  package nonisolated static var columns: Self.Definition {
                    Self.Definition()
                  }

                  package nonisolated static var _columnWidth: Cardinal::Cardinal {
                    var columnWidth: Cardinal::Cardinal = 0
                    columnWidth = columnWidth.add.saturating(String._columnWidth)
                    return columnWidth
                  }

                  package nonisolated static var primary: SQL::SQL.Primary {
                    SQL::SQL.Primary(name: "tag")
                  }
                }

                nonisolated extension Tag: SQL::SQL.Table, SQL::SQL.Query.Partial, SQL::_SelectSource {
                  package nonisolated init(decoder: inout some SQL::SQL.Query.Decoder & ~Swift.Escapable) throws(SQL::SQL.Query.Decoding.Error) {
                    let title = try decoder.decode(Self.columns.title)
                    guard let title else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    self.title = title
                  }
                }
                """#
            }
        }

        @Test func `an internal table without a draft gives its members no access modifier`() {
            assertTableMacro {
                """
                @Table
                struct Label {
                  let title: String
                }
                """
            } expansion: {
                #"""
                struct Label {
                  @SQL_Macros::ColumnCheck(String.self)
                  let title: String

                  nonisolated struct Definition: SQL::SQL.Definition {
                    typealias QueryValue = Label
                    @SQL_Macros::_ColumnDefinition var title = SQL::_TableColumn<QueryValue, String>.for("title", keyPath: \QueryValue.title)
                    @_optimize(none)
                    static var all: [SQL::SQL.Column<QueryValue>] {
                      var all: [SQL::SQL.Column<QueryValue>] = []
                      all.append(contentsOf: QueryValue.columns.title._columns)
                      return all
                    }
                    @_optimize(none)
                    static var writable: [SQL::SQL.Column<QueryValue>] {
                      var writable: [SQL::SQL.Column<QueryValue>] = []
                      writable.append(contentsOf: QueryValue.columns.title._writableColumns)
                      return writable
                    }
                    var fragment: ISO.`9075`.`2`.Fragment {
                      "\(self.title)"
                    }
                  }

                  nonisolated struct Selection: SQL::SQL.Selection {
                    typealias QueryValue = Label
                    let all: [ISO.`9075`.`2`.Fragment]
                    init(
                      title: some SQL::SQL.Query.Expression<String>
                    ) {
                      var all: [ISO.`9075`.`2`.Fragment] = []
                      all.append(contentsOf: title._allFragments)
                      self.all = all
                    }
                  }

                  typealias QueryValue = Self

                  typealias From = Swift.Never

                  nonisolated static var columns: Self.Definition {
                    Self.Definition()
                  }

                  nonisolated static var _columnWidth: Cardinal::Cardinal {
                    var columnWidth: Cardinal::Cardinal = 0
                    columnWidth = columnWidth.add.saturating(String._columnWidth)
                    return columnWidth
                  }

                  nonisolated static var primary: SQL::SQL.Primary {
                    SQL::SQL.Primary(name: "label")
                  }
                }

                nonisolated extension Label: SQL::SQL.Table, SQL::SQL.Query.Partial, SQL::_SelectSource {
                  nonisolated init(decoder: inout some SQL::SQL.Query.Decoder & ~Swift.Escapable) throws(SQL::SQL.Query.Decoding.Error) {
                    let title = try decoder.decode(Self.columns.title)
                    guard let title else {
                      throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                    }
                    self.title = title
                  }
                }
                """#
            }
        }

        @Test func `a draft column typed by its initializer measures its width through Self`() {
            assertTableMacro(
                {
                    #"""
                    @_Draft(Record.self)
                    struct Draft {
                      var id: Int?
                      var date = Time.Instant(secondsSinceUnixEpoch: 42)
                    }
                    """#
                },
                macros: ["_Draft": MacroSpec(type: TableMacro.self)],
                expansion: {
                    #"""
                    struct Draft {
                      @SQL_Macros::ColumnCheck(Int?.self)
                      var id: Int?
                      @SQL_Macros::ColumnCheck(Time.Instant(secondsSinceUnixEpoch: 42))
                      var date = Time.Instant(secondsSinceUnixEpoch: 42)

                      protocol _$ColumnTypes {
                        associatedtype date
                        static var dateDefault: date {
                          get
                        }
                      }

                      nonisolated enum _$ColumnWitness: _$ColumnTypes {
                        @SQL_Macros::_ColumnDefault
                        static var dateDefault = Time.Instant(secondsSinceUnixEpoch: 42)
                      }

                      nonisolated struct Definition: SQL::SQL.Definition {
                        typealias QueryValue = Draft
                        @SQL_Macros::_ColumnDefinition var id = SQL::_TableColumn<QueryValue, Int?>.for("id", keyPath: \QueryValue.id)
                        @SQL_Macros::_ColumnDefinition var date = SQL::_TableColumn<QueryValue, _>.for("date", keyPath: \QueryValue.date)
                        @_optimize(none)
                        static var all: [SQL::SQL.Column<QueryValue>] {
                          var all: [SQL::SQL.Column<QueryValue>] = []
                          all.append(contentsOf: QueryValue.columns.id._columns)
                          all.append(contentsOf: QueryValue.columns.date._columns)
                          return all
                        }
                        @_optimize(none)
                        static var writable: [SQL::SQL.Column<QueryValue>] {
                          var writable: [SQL::SQL.Column<QueryValue>] = []
                          writable.append(contentsOf: QueryValue.columns.id._writableColumns)
                          writable.append(contentsOf: QueryValue.columns.date._writableColumns)
                          return writable
                        }
                        var fragment: ISO.`9075`.`2`.Fragment {
                          "\(self.id), \(self.date)"
                        }
                      }

                      nonisolated struct Selection: SQL::SQL.Selection {
                        typealias QueryValue = Draft
                        let all: [ISO.`9075`.`2`.Fragment]
                        init(
                          id: some SQL::SQL.Query.Expression<Int?> = Optional<Int>(output: nil),
                          date: some SQL::SQL.Query.Expression<_$ColumnWitness.date> = _$ColumnWitness.date(output: Time.Instant(secondsSinceUnixEpoch: 42))
                        ) {
                          var all: [ISO.`9075`.`2`.Fragment] = []
                          all.append(contentsOf: id._allFragments)
                          all.append(contentsOf: date._allFragments)
                          self.all = all
                        }
                      }

                      typealias QueryValue = Self

                      typealias From = Swift.Never

                      nonisolated static var columns: Self.Definition {
                        Self.Definition()
                      }

                      nonisolated static var _columnWidth: Cardinal::Cardinal {
                        var columnWidth: Cardinal::Cardinal = 0
                        columnWidth = columnWidth.add.saturating(Optional<Int>._columnWidth)
                        columnWidth = columnWidth.add.saturating(SQL::_columnWidth(\Self.date))
                        return columnWidth
                      }
                    }

                    nonisolated extension Draft {
                      nonisolated init(decoder: inout some SQL::SQL.Query.Decoder & ~Swift.Escapable) throws(SQL::SQL.Query.Decoding.Error) {
                        self.id = try decoder.decode(Self.columns.id)
                        let date = try decoder.decode(Self.columns.date)
                        guard let date else {
                          throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                        }
                        self.date = date
                      }
                      nonisolated init(_ other: SourceTable) {
                        self.id = other.id
                        self.date = other.date
                      }
                    }
                    """#
                }
            )
        }
    }
}

extension `SQL Macros Tests` {
    @Suite
    struct `Mapped macro` {
        static let macros = ["Mapped": MacroSpec(type: MappedMacro.self), "Convert": MacroSpec(type: ConvertMacro.self)]

        @Test func `the body names every stored property, with the conversion of the one that differs`() {
            assertTableMacro(
                {
                    """
                    @Mapped(Note.self)
                    struct Record {
                      @Convert(Name.lowercased) let name: String
                      let text: String
                      static let count = 1
                      var long: Bool { true }
                    }
                    """
                },
                macros: Self.macros,
                expansion: {
                    #"""
                    struct Record {
                      let name: String
                      let text: String
                      static let count = 1
                      var long: Bool { true }
                    }

                    extension Record {
                      struct Fields {
                        let name = Record.Field(\.name, \.name, Name.lowercased)
                        let text = Record.Field(\.text, \.text)
                      }
                      static var fields: Record.Fields {
                        Record.Fields()
                      }
                      static var body: SQL::SQL.Mapping<Self, Note> {
                        let fields = Self.fields
                        return SQL::SQL.Mapping(Self.init(name:text:), value: Note.init(name:text:)) {
                          fields.name
                          fields.text
                        }
                      }
                    }
                    """#
                }
            )
        }
    }
}

extension `SQL Macros Tests` {
    @Suite
    struct `Matching macro` {
        static let macros = ["matching": MacroSpec(type: MatchingMacro.self)]

        @Test func `every field is held to the column of its name, except those left out`() {
            assertTableMacro(
                { #"#matching(asked, Record.self, \.name, \.state, \.limit, except: \.limit)"# },
                macros: Self.macros,
                expansion: {
                    "SQL::SQL.Where<Record>(every: type(of: asked).init(name:state:limit:), of: asked, Record.fields.name.rows(holding: asked.name, in: Record.columns.name), Record.fields.state.rows(holding: asked.state, in: Record.columns.state))"
                }
            )
        }

        @Test func `every field is in exactly one of two parts`() {
            assertTableMacro(
                { #"#matching(asked, Record.self, \.name, \.state, then: \.state)"# },
                macros: Self.macros,
                expansion: {
                    "(first: SQL::SQL.Where<Record>(every: type(of: asked).init(name:state:), of: asked, Record.fields.name.rows(holding: asked.name, in: Record.columns.name)), then: SQL::SQL.Where<Record>(every: type(of: asked).init(name:state:), of: asked, Record.fields.state.rows(holding: asked.state, in: Record.columns.state)))"
                }
            )
        }
    }
}
