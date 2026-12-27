import ISO_9075_2
import SQL
import SQL_Macros
import Testing

@Selection
struct Lens: Equatable {
    var maker: String
    var focal: Int
}

@Table
enum Finish: Equatable {
    case note(String)
    case lens(Lens)
}

@Selection
struct Body: Equatable {
    var lens: Lens
    var spare: Lens?
    var finish: Finish
    var weight: Int
    @Column(generated: .stored) let code: String
}

@Table
struct Camera: Equatable {
    let id: Int
    var body: Body
    var backup: Body?
    var finish: Finish?
    @Column(generated: .stored) let label: String
}

@Table
enum Rig: Equatable {
    case bare(String)
    case mounted(Frameset)
}

extension Camera.Definition {
    fileprivate var heavy: some SQL.Query.Expression<Bool> { body.weight > 5 }
    fileprivate var spareFocal: some SQL.Query.Expression<Int?> { SQL.Expression("\(body.spare.focal)", as: Int?.self) }
}

private enum Second: SQL.Alias {}

private let noted = Body(lens: Lens(maker: "a", focal: 35), spare: Lens(maker: "b", focal: 50), finish: .note("worn"), weight: 7, code: "x")
private let lensed = Body(lens: Lens(maker: "c", focal: 85), spare: nil, finish: .lens(Lens(maker: "d", focal: 28)), weight: 9, code: "y")
private let camera = Camera(id: 1, body: noted, backup: lensed, finish: .lens(Lens(maker: "e", focal: 24)), label: "first")
private let bare = Camera(id: 2, body: lensed, backup: nil, finish: nil, label: "second")

private func sql(_ expression: some SQL.Query.Expression) throws -> String {
    try Numbered().render(expression.fragment).sql
}

@Suite struct `Column Paths Tests` {
    let columns = Camera.columns

    @Test func `a column of a group reads its value through the group`() {
        #expect(camera[keyPath: columns.id.keyPath] == 1)
        #expect(camera[keyPath: columns.label.keyPath] == "first")
        #expect(camera[keyPath: columns.body.keyPath] == noted)
        #expect(camera[keyPath: columns.body.weight.keyPath] == 7)
        #expect(camera[keyPath: columns.body.code.keyPath] == "x")
        #expect(camera[keyPath: columns.body.lens.focal.keyPath] == 35)
        #expect(camera[keyPath: columns.body.spare.keyPath] == Lens(maker: "b", focal: 50))
        #expect(camera[keyPath: columns.body.spare.focal.keyPath] == 50)
        #expect(bare[keyPath: columns.body.spare.focal.keyPath] == nil)
    }

    @Test func `a case of a group reads its payload, or nothing when another case is set`() {
        #expect(camera[keyPath: columns.body.finish.note.keyPath] == "worn")
        #expect(camera[keyPath: columns.body.finish.lens.keyPath] == nil)
        #expect(bare[keyPath: columns.body.finish.note.keyPath] == nil)
        #expect(bare[keyPath: columns.body.finish.lens.keyPath] == Lens(maker: "d", focal: 28))
        #expect(bare[keyPath: columns.body.finish.lens.focal.keyPath] == 28)
    }

    @Test func `a column of an optional group reads nothing when the group is absent`() {
        #expect(camera[keyPath: columns.backup.keyPath] == lensed)
        #expect(camera[keyPath: columns.backup.weight.keyPath] == 9)
        #expect(camera[keyPath: columns.backup.lens.focal.keyPath] == 85)
        #expect(camera[keyPath: columns.backup.spare.keyPath] == nil)
        #expect(camera[keyPath: columns.finish.note.keyPath] == nil)
        #expect(camera[keyPath: columns.finish.lens.keyPath] == Lens(maker: "e", focal: 24))
        #expect(bare[keyPath: columns.backup.weight.keyPath] == nil)
        #expect(bare[keyPath: columns.backup.lens.focal.keyPath] == nil)
        #expect(bare[keyPath: columns.finish.lens.keyPath] == nil)
    }

    @Test func `a column of an optional table reads nothing when the row is absent`() {
        let optional = Camera?.columns
        let present: Camera? = camera
        let absent: Camera? = nil
        #expect(present[keyPath: optional.id.keyPath] == 1)
        #expect(present[keyPath: optional.label.keyPath] == "first")
        #expect(present[keyPath: optional.body.keyPath] == noted)
        #expect(present[keyPath: optional.backup.keyPath] == lensed)
        #expect(present[keyPath: optional.primaryKey.keyPath] == 1)
        #expect(absent[keyPath: optional.id.keyPath] == nil)
        #expect(absent[keyPath: optional.body.keyPath] == nil)
        #expect(absent[keyPath: optional.backup.keyPath] == nil)
        #expect(absent[keyPath: optional.primaryKey.keyPath] == nil)
        let note: Finish? = .note("n")
        #expect(note[keyPath: Finish?.columns.note.keyPath] == .some("n"))
        #expect(note[keyPath: Finish?.columns.lens.keyPath] == .some(nil))
        #expect(Finish?.none[keyPath: Finish?.columns.note.keyPath] == nil)
    }

    @Test func `a column of an aliased table reads its row`() {
        let alias = SQL.Aliased<Camera, Second>.columns
        let row = SQL.Aliased<Camera, Second>(output: camera)
        #expect(row.output == camera)
        #expect(row[keyPath: alias.id.keyPath] == 1)
        #expect(row[keyPath: alias.label.keyPath] == "first")
        #expect(row[keyPath: alias.body.keyPath] == noted)
        #expect(row[keyPath: alias.backup.keyPath] == lensed)
        #expect(row[keyPath: alias.primaryKey.keyPath] == 1)
        let note = SQL.Aliased<Finish, Second>(output: .note("n"))
        #expect(note[keyPath: SQL.Aliased<Finish, Second>.columns.note.keyPath] == "n")
        #expect(note[keyPath: SQL.Aliased<Finish, Second>.columns.lens.keyPath] == nil)
    }

    @Test func `a group names its columns, in the order of its fields`() {
        let body = ["maker", "focal", "maker", "focal", "note", "maker", "focal", "weight", "code"]
        #expect(columns.body._names == body)
        #expect(columns.backup.field == "backup")
        #expect(columns.backup._names == body)
        #expect(columns.backup._columns.map(\.name) == body)
        #expect(columns.backup._writableColumns.map(\.name) == body.dropLast())
        #expect(columns.finish._names == ["note", "maker", "focal"])
        #expect(columns.body.finish.lens.field == "lens")
        #expect(columns.body.finish.note._names == ["note"])
        #expect(columns.label._columns.map(\.isWritable) == [false])
        #expect(Camera?.columns.primaryKey._names == ["id"])
        #expect(Camera?.columns.primaryKey.name == "id")
        #expect(SQL.Aliased<Camera, Second>.columns.primaryKey.name == "id")
    }

    @Test func `a group says which case is set`() throws {
        #expect(try sql(columns.body.finish.is(\.note)) == #"("camera"."note") IS DISTINCT FROM (NULL)"#)
        #expect(try sql(columns.body.finish.is(\.lens)).contains(#""camera"."focal""#))
    }

    @Test func `an optional table and an alias render the primary key of the table`() throws {
        #expect(try sql(Camera?.columns.primaryKey) == #""camera"."id""#)
        #expect(try sql(SQL.Aliased<Camera, Second>.columns.primaryKey) == #""second"."id""#)
    }

    @Test func `an optional group in a case is read through the case`() {
        let mounted = Rig.mounted(Frameset(lens: Lens(maker: "a", focal: 35), extra: Lens(maker: "b", focal: 50), count: 1))
        #expect(mounted[keyPath: Rig.columns.mounted.extra.keyPath] == Lens(maker: "b", focal: 50))
        #expect(mounted[keyPath: Rig.columns.mounted.count.keyPath] == 1)
        #expect(Rig.bare("x")[keyPath: Rig.columns.mounted.extra.keyPath] == nil)
    }

    @Test func `a group read through a representation keeps the path of the value`() {
        let column = _TableColumn<Camera, SQL.Aliased<Body, Second>>.for("body", keyPath: \Camera.body)
        #expect(camera[keyPath: column.keyPath] == noted)
        #expect(column.field == "body")
    }

    @Test func `a column is found by its own path in the columns`() {
        #expect(Camera.columns[dynamicMember: \Camera.Definition.id].name == "id")
    }

    @Test func `an expression over the columns is read through an optional table`() throws {
        #expect(try sql(Camera?.columns.heavy) == sql(Camera.columns.heavy))
        #expect(try sql(Camera?.columns.spareFocal) == sql(Camera.columns.spareFocal))
        func absent(_ expression: some SQL.Query.Expression<Int?>) throws -> String { try sql(expression) }
        #expect(try absent(Camera?.columns.spareFocal) == #""camera"."focal""#)
        #expect(try sql(Camera.columns.label) == #""camera"."label""#)
    }
}

private struct Nothing: SQL.Query.Expression {
    typealias QueryValue = Int
    var fragment: ISO.`9075`.`2`.Fragment { "nothing" }
    var _allFragments: [ISO.`9075`.`2`.Fragment] { [] }
}

extension `Column Paths Tests` {
    @Test func `a generated column is selected by its name`() throws {
        #expect(try Numbered().render(Camera.select { $0.label }.query).sql == "SELECT \"camera\".\"label\"\nFROM \"camera\"")
    }

    @Test func `an optional of an expression without columns writes nothing`() throws {
        #expect(try sql(Optional(Nothing())).isEmpty)
    }
}
