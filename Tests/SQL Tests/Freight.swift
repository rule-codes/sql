import ISO_9075_2
import SQL

struct Freight: SQL.Keyed.Table, Equatable {
    var id: Int
    var name: String
}

extension Freight {
    typealias QueryValue = Self
    typealias From = Never
    typealias PrimaryKey = Int

    static var columns: Definition { Definition() }

    static var primary: SQL.Primary { SQL.Primary(name: "freights") }

    init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        name = try String(decoder: &decoder)
        id = name.utf8.count
    }
}

extension Freight {
    struct Definition: SQL.Keyed.Definition {
        typealias QueryValue = Freight
        typealias PrimaryKey = Int

        var primaryKey: SQL.Columns.Stored<Freight, Int> { SQL.Columns.Stored("number", keyPath: \Freight.id) }

        static var all: [SQL.Column<Freight>] {
            SQL.Columns.Stored<Freight, String>("name", keyPath: \Freight.name)._columns + SQL.Columns.Stored<Freight, String>("name", keyPath: \Freight.name)._columns
        }

        static var writable: [SQL.Column<Freight>] { [] }
    }

    struct Selection: SQL.Selection {
        typealias QueryValue = Freight

        var all: [ISO.`9075`.`2`.Fragment] { ["1"] }
    }

    struct Draft: SQL.Draft, Equatable {
        var name: String
    }
}

extension Freight.Draft {
    typealias QueryValue = Self
    typealias From = Never
    typealias SourceTable = Freight

    static var columns: Definition { Definition() }

    init(_: Freight) { name = "" }

    init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) { name = try String(decoder: &decoder) }

    struct Definition: SQL.Definition {
        typealias QueryValue = Freight.Draft

        static var all: [SQL.Column<Freight.Draft>] {
            SQL.Columns.Stored<Freight.Draft, String>("name", keyPath: \Freight.Draft.name)._columns
                + SQL.Columns.Stored<Freight.Draft, String>("label", keyPath: \Freight.Draft.name)._columns
        }

        static var writable: [SQL.Column<Freight.Draft>] { all }
    }

    struct Selection: SQL.Selection {
        typealias QueryValue = Freight.Draft

        var all: [ISO.`9075`.`2`.Fragment] { ["1", "2"] }
    }
}
