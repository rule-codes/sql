import SQL_Macros_Implementation
import SwiftSyntaxMacros
import Testing

extension `SQL Macros Tests` {
    @Suite
    struct `Table macro forms` {
        let macros: [String: any Macro.Type] = ["Table": TableMacro.self, "Selection": TableMacro.self]

        @Test func `each argument of a column has its place in the columns and in the draft`() {
            expectExpansion(
                of: """
                    @Table("stock", schema: "shop")
                    public struct Item: SQL.Table {
                      @Column("item_id", as: Key.self) public let id: Int
                      @Column("made", as: Moment.self, lazyInitializable: true) @Kit.Tracked @Tracked public var date: Date
                      @Column(lazyInitializable: true) public var note: String
                      @Column(lazyInitializable: false) public var size: Self.Size
                      @Column(generated: .stored) public let label: String
                      @Column(generated: .other) public var rank: Int = 1
                      @Ephemeral public var cached = 0
                    }
                    """,
                to: #"""
                    public struct Item: SQL.Table {
                      @Column("item_id", as: Key.self)
                      @SQL_Macros::ColumnCheck(Key.self) public let id: Int
                      @Column("made", as: Moment.self, lazyInitializable: true) @Kit.Tracked @Tracked
                      @SQL_Macros::ColumnCheck(Moment.self) public var date: Date
                      @Column(lazyInitializable: true)
                      @SQL_Macros::ColumnCheck(String.self) public var note: String
                      @Column(lazyInitializable: false)
                      @SQL_Macros::ColumnCheck(Self.Size.self) public var size: Self.Size
                      @Column(generated: .stored)
                      @SQL_Macros::ColumnCheck(String.self) public let label: String
                      @Column(generated: .other)
                      @SQL_Macros::ColumnCheck(Int.self) public var rank: Int = 1
                      @Ephemeral public var cached = 0

                      public nonisolated struct Definition: SQL::SQL.Definition, SQL::SQL.Keyed.Definition {
                        public typealias QueryValue = Item
                        public typealias PrimaryKey = Key
                        @SQL_Macros::_ColumnDefinition public var id = SQL::_TableColumn<QueryValue, Key>.for("item_id", keyPath: \QueryValue.id)
                        @SQL_Macros::_PrimaryKeyDefault public var primaryKey = SQL::_TableColumn<QueryValue, Key>.for("item_id", keyPath: \QueryValue.id)
                        @SQL_Macros::_ColumnDefinition public var date = SQL::_TableColumn<QueryValue, Moment>.for("made", keyPath: \QueryValue.date)
                        @SQL_Macros::_ColumnDefinition public var note = SQL::_TableColumn<QueryValue, String>.for("note", keyPath: \QueryValue.note)
                        @SQL_Macros::_ColumnDefinition public var size = SQL::_TableColumn<QueryValue, Item.Size>.for("size", keyPath: \QueryValue.size)
                        @SQL_Macros::_ColumnDefinition public var label = SQL::SQL.Columns.Generated<QueryValue, String>("label", keyPath: \QueryValue.label)
                        @SQL_Macros::_ColumnDefinition public var rank = SQL::_TableColumn<QueryValue, Int>.for("rank", keyPath: \QueryValue.rank)
                        @_optimize(none)
                        public static var all: [SQL::SQL.Column<QueryValue>] {
                          var all: [SQL::SQL.Column<QueryValue>] = []
                          all.append(contentsOf: QueryValue.columns.id._columns)
                          all.append(contentsOf: QueryValue.columns.date._columns)
                          all.append(contentsOf: QueryValue.columns.note._columns)
                          all.append(contentsOf: QueryValue.columns.size._columns)
                          all.append(contentsOf: QueryValue.columns.label._columns)
                          all.append(contentsOf: QueryValue.columns.rank._columns)
                          return all
                        }
                        @_optimize(none)
                        public static var writable: [SQL::SQL.Column<QueryValue>] {
                          var writable: [SQL::SQL.Column<QueryValue>] = []
                          writable.append(contentsOf: QueryValue.columns.id._writableColumns)
                          writable.append(contentsOf: QueryValue.columns.date._writableColumns)
                          writable.append(contentsOf: QueryValue.columns.note._writableColumns)
                          writable.append(contentsOf: QueryValue.columns.size._writableColumns)
                          writable.append(contentsOf: QueryValue.columns.rank._writableColumns)
                          return writable
                        }
                        public var fragment: ISO.`9075`.`2`.Fragment {
                          "\(self.id), \(self.date), \(self.note), \(self.size), \(self.label), \(self.rank)"
                        }
                      }

                      public nonisolated struct Selection: SQL::SQL.Selection {
                        public typealias QueryValue = Item
                        public let all: [ISO.`9075`.`2`.Fragment]
                        public init(
                          id: some SQL::SQL.Query.Expression<Key>,
                          date: some SQL::SQL.Query.Expression<Moment>,
                          note: some SQL::SQL.Query.Expression<String>,
                          size: some SQL::SQL.Query.Expression<Item.Size>,
                          label: some SQL::SQL.Query.Expression<String>,
                          rank: some SQL::SQL.Query.Expression<Int> = Int(output: 1)
                        ) {
                          var all: [ISO.`9075`.`2`.Fragment] = []
                          all.append(contentsOf: id._allFragments)
                          all.append(contentsOf: date._allFragments)
                          all.append(contentsOf: note._allFragments)
                          all.append(contentsOf: size._allFragments)
                          all.append(contentsOf: label._allFragments)
                          all.append(contentsOf: rank._allFragments)
                          self.all = all
                        }
                      }

                      @_Draft(Item.self)
                      public struct Draft: SQL::SQL.Draft, SQL::SQL.Query.Partial {
                        public typealias SourceTable = Item
                        @Column("item_id", as: Optional<Key>.self, primaryKey: false) public var id: Int?
                        @Column("made", as: Optional<Moment>.self, lazyInitializable: true) @Kit.Tracked @Tracked public var date: Date?
                        @Column(lazyInitializable: true) public var note: String?
                        @Column(lazyInitializable: false) public var size: Item.Size
                        @Column(generated: .other) public var rank: Int = 1
                      }

                      public typealias QueryValue = Self

                      public typealias From = Swift.Never

                      public nonisolated static var columns: Self.Definition {
                        Self.Definition()
                      }

                      public nonisolated static var _columnWidth: Cardinal::Cardinal {
                        var columnWidth: Cardinal::Cardinal = 0
                        columnWidth = columnWidth.add.saturating(Key._columnWidth)
                        columnWidth = columnWidth.add.saturating(Moment._columnWidth)
                        columnWidth = columnWidth.add.saturating(String._columnWidth)
                        columnWidth = columnWidth.add.saturating(Item.Size._columnWidth)
                        columnWidth = columnWidth.add.saturating(String._columnWidth)
                        columnWidth = columnWidth.add.saturating(Int._columnWidth)
                        return columnWidth
                      }

                      public nonisolated static var primary: SQL::SQL.Primary {
                        SQL::SQL.Primary(name: "stock", schema: "shop")
                      }

                      nonisolated private enum CodingKeys: Swift.String, Swift.CodingKey {
                        case id = "item_id"
                        case date = "made"
                        case note
                        case size
                        case label
                        case rank
                        case cached
                      }
                    }

                    nonisolated extension Item: SQL::SQL.Keyed.Table, SQL::SQL.Query.Partial, SQL::_SelectSource {
                      public nonisolated init(decoder: inout some SQL::SQL.Query.Decoder & ~Swift.Escapable) throws(SQL::SQL.Query.Decoding.Error) {
                        let id = try decoder.decode(Self.columns.id)
                        let date = try decoder.decode(Self.columns.date)
                        let note = try decoder.decode(Self.columns.note)
                        let size = try decoder.decode(Self.columns.size)
                        let label = try decoder.decode(Self.columns.label)
                        let rank = try decoder.decode(Self.columns.rank)
                        guard let id else {
                          throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                        }
                        guard let date else {
                          throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                        }
                        guard let note else {
                          throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                        }
                        guard let size else {
                          throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                        }
                        guard let label else {
                          throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                        }
                        guard let rank else {
                          throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                        }
                        self.id = id
                        self.date = date
                        self.note = note
                        self.size = size
                        self.label = label
                        self.rank = rank
                      }
                    }
                    """#,
                macros: macros
            )
        }

        @Test func `a primary key that is marked keeps its other arguments in the draft`() {
            expectExpansion(
                of: """
                    @Table
                    struct Item {
                      let id: Int
                      @Tracked @Column(as: Key.self, primaryKey: true) let code: Int
                    }
                    """,
                to: #"""
                    struct Item {
                      @SQL_Macros::ColumnCheck(Int.self)
                      let id: Int
                      @Tracked @Column(as: Key.self, primaryKey: true)
                      @SQL_Macros::ColumnCheck(Key.self) let code: Int

                      nonisolated struct Definition: SQL::SQL.Definition, SQL::SQL.Keyed.Definition {
                        typealias QueryValue = Item
                        typealias PrimaryKey = Key
                        @SQL_Macros::_ColumnDefinition var id = SQL::_TableColumn<QueryValue, Int>.for("id", keyPath: \QueryValue.id)
                        @SQL_Macros::_ColumnDefinition var code = SQL::_TableColumn<QueryValue, Key>.for("code", keyPath: \QueryValue.code)
                        @SQL_Macros::_PrimaryKeyDefault var primaryKey = SQL::_TableColumn<QueryValue, Key>.for("code", keyPath: \QueryValue.code)
                        @_optimize(none)
                        static var all: [SQL::SQL.Column<QueryValue>] {
                          var all: [SQL::SQL.Column<QueryValue>] = []
                          all.append(contentsOf: QueryValue.columns.id._columns)
                          all.append(contentsOf: QueryValue.columns.code._columns)
                          return all
                        }
                        @_optimize(none)
                        static var writable: [SQL::SQL.Column<QueryValue>] {
                          var writable: [SQL::SQL.Column<QueryValue>] = []
                          writable.append(contentsOf: QueryValue.columns.id._writableColumns)
                          writable.append(contentsOf: QueryValue.columns.code._writableColumns)
                          return writable
                        }
                        var fragment: ISO.`9075`.`2`.Fragment {
                          "\(self.id), \(self.code)"
                        }
                      }

                      nonisolated struct Selection: SQL::SQL.Selection {
                        typealias QueryValue = Item
                        let all: [ISO.`9075`.`2`.Fragment]
                        init(
                          id: some SQL::SQL.Query.Expression<Int>,
                          code: some SQL::SQL.Query.Expression<Key>
                        ) {
                          var all: [ISO.`9075`.`2`.Fragment] = []
                          all.append(contentsOf: id._allFragments)
                          all.append(contentsOf: code._allFragments)
                          self.all = all
                        }
                      }

                      @_Draft(Item.self)
                      struct Draft: SQL::SQL.Draft, SQL::SQL.Query.Partial {
                        typealias SourceTable = Item
                        let id: Int
                        @Tracked @Column(as: Optional<Key>.self, primaryKey: false) var code: Int?
                      }

                      typealias QueryValue = Self

                      typealias From = Swift.Never

                      nonisolated static var columns: Self.Definition {
                        Self.Definition()
                      }

                      nonisolated static var _columnWidth: Cardinal::Cardinal {
                        var columnWidth: Cardinal::Cardinal = 0
                        columnWidth = columnWidth.add.saturating(Int._columnWidth)
                        columnWidth = columnWidth.add.saturating(Key._columnWidth)
                        return columnWidth
                      }

                      nonisolated static var primary: SQL::SQL.Primary {
                        SQL::SQL.Primary(name: "item")
                      }
                    }

                    nonisolated extension Item: SQL::SQL.Table, SQL::SQL.Keyed.Table, SQL::SQL.Query.Partial, SQL::_SelectSource {
                      nonisolated init(decoder: inout some SQL::SQL.Query.Decoder & ~Swift.Escapable) throws(SQL::SQL.Query.Decoding.Error) {
                        let id = try decoder.decode(Self.columns.id)
                        let code = try decoder.decode(Self.columns.code)
                        guard let id else {
                          throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                        }
                        guard let code else {
                          throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                        }
                        self.id = id
                        self.code = code
                      }
                    }
                    """#,
                macros: macros
            )
        }

        @Test func `a primary key without a type states no alias for it`() {
            expectExpansion(
                of: """
                    @Table
                    struct Item {
                      @Column let id = UUID()
                    }
                    """,
                to: #"""
                    struct Item {
                      @Column
                      @SQL_Macros::ColumnCheck(UUID()) let id = UUID()

                      protocol _$ColumnTypes {
                        associatedtype id
                        static var idDefault: id {
                          get
                        }
                      }

                      nonisolated enum _$ColumnWitness: _$ColumnTypes {
                        @SQL_Macros::_ColumnDefault
                        static var idDefault = UUID()
                      }

                      nonisolated struct Definition: SQL::SQL.Definition, SQL::SQL.Keyed.Definition {
                        typealias QueryValue = Item
                        @SQL_Macros::_ColumnDefinition var id = SQL::_TableColumn<QueryValue, _>.for("id", keyPath: \QueryValue.id)
                        @SQL_Macros::_PrimaryKeyDefault var primaryKey = SQL::_TableColumn<QueryValue, _>.for("id", keyPath: \QueryValue.id)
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
                        typealias QueryValue = Item
                        let all: [ISO.`9075`.`2`.Fragment]
                        init(
                          id: some SQL::SQL.Query.Expression<_$ColumnWitness.id> = _$ColumnWitness.id(output: UUID())
                        ) {
                          var all: [ISO.`9075`.`2`.Fragment] = []
                          all.append(contentsOf: id._allFragments)
                          self.all = all
                        }
                      }

                      @_Draft(Item.self)
                      struct Draft: SQL::SQL.Draft, SQL::SQL.Query.Partial {
                        typealias SourceTable = Item
                        @Column(primaryKey: false) var id = Optional(UUID())
                      }

                      typealias QueryValue = Self

                      typealias From = Swift.Never

                      nonisolated static var columns: Self.Definition {
                        Self.Definition()
                      }

                      nonisolated static var _columnWidth: Cardinal::Cardinal {
                        var columnWidth: Cardinal::Cardinal = 0
                        columnWidth = columnWidth.add.saturating(SQL::_columnWidth(\Self.id))
                        return columnWidth
                      }

                      nonisolated static var primary: SQL::SQL.Primary {
                        SQL::SQL.Primary(name: "item")
                      }
                    }

                    nonisolated extension Item: SQL::SQL.Table, SQL::SQL.Keyed.Table, SQL::SQL.Query.Partial, SQL::_SelectSource {
                      nonisolated init(decoder: inout some SQL::SQL.Query.Decoder & ~Swift.Escapable) throws(SQL::SQL.Query.Decoding.Error) {
                        let id = try decoder.decode(Self.columns.id)
                        guard let id else {
                          throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                        }
                        self.id = id
                      }
                    }
                    """#,
                macros: macros
            )
        }

        @Test func `an enum has a column, a checked payload and a selection for each case`() {
            expectExpansion(
                of: """
                    @Table
                    enum Shape: SQL::SQL.Table {
                      case circle(Double)
                      static func make() {}
                      @Kit.Tracked @Tracked @Column("sq", as: Side.self) case square(side: Int = 1)
                      case `default`(_ name: Self.Name)
                    }
                    """,
                to: #"""
                    enum Shape: SQL::SQL.Table {
                      case circle(Double)
                      static func make() {}
                      @Kit.Tracked @Tracked @Column("sq", as: Side.self) case square(side: Int = 1)
                      case `default`(_ name: Self.Name)

                      nonisolated struct Definition: SQL::SQL.Definition {
                        typealias QueryValue = Shape
                        @SQL_Macros::_ColumnDefinition var circle = SQL::_CaseColumn<QueryValue, Double>.for("circle", keyPath: \QueryValue._$circle)
                        @SQL_Macros::_ColumnDefinition var square = SQL::_CaseColumn<QueryValue, Side>.for("sq", keyPath: \QueryValue._$square)
                        @SQL_Macros::_ColumnDefinition var `default` = SQL::_CaseColumn<QueryValue, Shape.Name>.for("default", keyPath: \QueryValue._$default)
                        @_optimize(none)
                        static var all: [SQL::SQL.Column<QueryValue>] {
                          var all: [SQL::SQL.Column<QueryValue>] = []
                          all.append(contentsOf: QueryValue.columns.circle._columns)
                          all.append(contentsOf: QueryValue.columns.square._columns)
                          all.append(contentsOf: QueryValue.columns.`default`._columns)
                          return all
                        }
                        @_optimize(none)
                        static var writable: [SQL::SQL.Column<QueryValue>] {
                          var writable: [SQL::SQL.Column<QueryValue>] = []
                          writable.append(contentsOf: QueryValue.columns.circle._writableColumns)
                          writable.append(contentsOf: QueryValue.columns.square._writableColumns)
                          writable.append(contentsOf: QueryValue.columns.`default`._writableColumns)
                          return writable
                        }
                        var fragment: ISO.`9075`.`2`.Fragment {
                          "\(self.circle), \(self.square), \(self.`default`)"
                        }
                      }

                      nonisolated struct Selection: SQL::SQL.Selection {
                        typealias QueryValue = Shape
                        let all: [ISO.`9075`.`2`.Fragment]
                        static func circle(
                          _ circle: some SQL::SQL.Query.Expression<Double>
                        ) -> Self {
                          var all: [ISO.`9075`.`2`.Fragment] = []
                          all.append(contentsOf: circle._allFragments)
                          all.append(contentsOf: Side?(output: nil)._allFragments)
                          all.append(contentsOf: Shape.Name?(output: nil)._allFragments)
                          return Self(all: all)
                        }
                        static func square(
                          side square: some SQL::SQL.Query.Expression<Side>
                        ) -> Self {
                          var all: [ISO.`9075`.`2`.Fragment] = []
                          all.append(contentsOf: Double?(output: nil)._allFragments)
                          all.append(contentsOf: square._allFragments)
                          all.append(contentsOf: Shape.Name?(output: nil)._allFragments)
                          return Self(all: all)
                        }
                        static func `default`(
                          _ `default`: some SQL::SQL.Query.Expression<Shape.Name>
                        ) -> Self {
                          var all: [ISO.`9075`.`2`.Fragment] = []
                          all.append(contentsOf: Double?(output: nil)._allFragments)
                          all.append(contentsOf: Side?(output: nil)._allFragments)
                          all.append(contentsOf: `default`._allFragments)
                          return Self(all: all)
                        }
                      }

                      typealias QueryValue = Self

                      typealias From = Swift.Never

                      nonisolated static var columns: Self.Definition {
                        Self.Definition()
                      }

                      nonisolated static var _columnWidth: Cardinal::Cardinal {
                        var columnWidth: Cardinal::Cardinal = 0
                        columnWidth = columnWidth.add.saturating(Double._columnWidth)
                        columnWidth = columnWidth.add.saturating(Side._columnWidth)
                        columnWidth = columnWidth.add.saturating(Shape.Name._columnWidth)
                        return columnWidth
                      }

                      nonisolated static var primary: SQL::SQL.Primary {
                        SQL::SQL.Primary(name: "shape")
                      }

                      nonisolated var _$circle: Double? {
                        guard case .circle(let value) = self else {
                          return nil
                        }
                        return value
                      }

                      nonisolated var _$square: Int? {
                        guard case .square(let value) = self else {
                          return nil
                        }
                        return value
                      }

                      nonisolated var _$default: Self.Name? {
                        guard case .`default`(let value) = self else {
                          return nil
                        }
                        return value
                      }

                      nonisolated private enum CodingKeys: Swift.String, Swift.CodingKey {
                        case circle
                        case square = "sq"
                        case `default`
                      }

                      nonisolated init(from decoder: any Swift.Decoder) throws {
                        let container = try decoder.container(keyedBy: CodingKeys.self)
                        if let value = try container.decodeIfPresent(Double.self, forKey: .circle) {
                          self = .circle(value)
                        } else if let value = try container.decodeIfPresent(Int.self, forKey: .square) {
                          self = .square(side: value)
                        } else if let value = try container.decodeIfPresent(Shape.Name.self, forKey: .`default`) {
                          self = .`default`(value)
                        } else {
                          throw Swift.DecodingError.dataCorrupted(
                            Swift.DecodingError.Context(codingPath: container.codingPath, debugDescription: "No case has a value")
                          )
                        }
                      }

                      nonisolated func encode(to encoder: any Swift.Encoder) throws {
                        var container = encoder.container(keyedBy: CodingKeys.self)
                        switch self {
                        case .circle(let value):
                          try container.encode(value, forKey: .circle)
                        case .square(let value):
                          try container.encode(value, forKey: .square)
                        case .`default`(let value):
                          try container.encode(value, forKey: .`default`)
                        }
                      }

                      private enum _$ColumnChecks {
                        @SQL_Macros::CaseCheck(Double.self)
                        static func _caseCheck0() {
                        }
                        @SQL_Macros::ColumnCheck(Double.self)
                        static func _columnCheck0() {
                        }
                        @SQL_Macros::CaseCheck(Int.self)
                        static func _caseCheck1() {
                        }
                        @SQL_Macros::ColumnCheck(Side.self)
                        static func _columnCheck1() {
                        }
                        @SQL_Macros::CaseCheck(Self.Name.self)
                        static func _caseCheck2() {
                        }
                        @SQL_Macros::ColumnCheck(Shape.Name.self)
                        static func _columnCheck2() {
                        }
                      }
                    }

                    nonisolated extension Shape: SQL::SQL.Query.Partial, SQL::_SelectSource {
                      nonisolated init(decoder: inout some SQL::SQL.Query.Decoder & ~Swift.Escapable) throws(SQL::SQL.Query.Decoding.Error) {
                        let circle = try decoder.decode(Self.columns.circle) ?? nil
                        let square = try decoder.decode(Self.columns.square) ?? nil
                        let `default` = try decoder.decode(Self.columns.`default`) ?? nil
                        if let circle {
                          self = .circle(circle)
                        } else if let square {
                          self = .square(side: square)
                        } else if let `default` {
                          self = .`default`(`default`)
                        } else {
                          throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                        }
                      }
                    }
                    """#,
                macros: macros
            )
        }

        @Test func `a selection says that it is one`() {
            expectExpansion(
                of: """
                    @Selection
                    struct Count {
                      let total: Int
                    }
                    """,
                to: #"""
                    struct Count {
                      @SQL_Macros::ColumnCheck(Int.self)
                      let total: Int

                      nonisolated struct Definition: SQL::SQL.Definition {
                        typealias QueryValue = Count
                        @SQL_Macros::_ColumnDefinition var total = SQL::_TableColumn<QueryValue, Int>.for("total", keyPath: \QueryValue.total)
                        @_optimize(none)
                        static var all: [SQL::SQL.Column<QueryValue>] {
                          var all: [SQL::SQL.Column<QueryValue>] = []
                          all.append(contentsOf: QueryValue.columns.total._columns)
                          return all
                        }
                        @_optimize(none)
                        static var writable: [SQL::SQL.Column<QueryValue>] {
                          var writable: [SQL::SQL.Column<QueryValue>] = []
                          writable.append(contentsOf: QueryValue.columns.total._writableColumns)
                          return writable
                        }
                        var fragment: ISO.`9075`.`2`.Fragment {
                          "\(self.total)"
                        }
                      }

                      nonisolated struct Selection: SQL::SQL.Selection {
                        typealias QueryValue = Count
                        let all: [ISO.`9075`.`2`.Fragment]
                        init(
                          total: some SQL::SQL.Query.Expression<Int>
                        ) {
                          var all: [ISO.`9075`.`2`.Fragment] = []
                          all.append(contentsOf: total._allFragments)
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
                        columnWidth = columnWidth.add.saturating(Int._columnWidth)
                        return columnWidth
                      }

                      nonisolated static var primary: SQL::SQL.Primary {
                        SQL::SQL.Primary(name: "count")
                      }
                    }

                    nonisolated extension Count: SQL::SQL.Table, SQL::_Selection, SQL::SQL.Query.Partial, SQL::_SelectSource {
                      nonisolated init(decoder: inout some SQL::SQL.Query.Decoder & ~Swift.Escapable) throws(SQL::SQL.Query.Decoding.Error) {
                        let total = try decoder.decode(Self.columns.total)
                        guard let total else {
                          throw SQL::SQL.Query.Decoding.Error.missingRequiredColumn
                        }
                        self.total = total
                      }
                    }
                    """#,
                macros: macros
            )
        }
    }
}
