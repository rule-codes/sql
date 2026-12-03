public import ISO_9075_Foundation

extension SQL {
    public struct Seed {
        let table: ObjectIdentifier
        let row: [ISO.`9075`.Fragment]
        let insert: ([[ISO.`9075`.Fragment]]) -> SQL.SQLQueryExpression<Void>

        init<T: SQL.Table>(_ row: T) {
            self.table = ObjectIdentifier(T.self)
            self.row = T.TableColumns.writableColumns.map { $0.render(row) }
            self.insert = { rows in
                SQL.SQLQueryExpression(T._insert(columnNames: T.TableColumns.writableColumns.map(\.name), rows: rows))
            }
        }

        init<T: SQL.TableDraft>(draft row: T, primaryKeys: Set<String> = []) {
            self.table = ObjectIdentifier(T.self)
            self.row = T.TableColumns.writableColumns.map { $0.rendering(row, primaryKeys: primaryKeys) }
            self.insert = { rows in
                SQL.SQLQueryExpression(
                    T.SourceTable._insert(columnNames: T.TableColumns.writableColumns.map(\.name), rows: rows)
                )
            }
        }
    }
}
