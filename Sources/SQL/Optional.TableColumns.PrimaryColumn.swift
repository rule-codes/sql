public import Byte
public import ISO_9075_Foundation

extension Optional.TableColumns where Wrapped.TableColumns: SQL.PrimaryKeyedTableDefinition {
    public struct PrimaryColumn: _TableColumnExpression {
    }
}
