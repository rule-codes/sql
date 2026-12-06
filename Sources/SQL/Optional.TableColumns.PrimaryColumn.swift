import Byte
import ISO_9075

extension Optional.TableColumns where Wrapped.TableColumns: SQL.Keyed.Definition {
    public struct PrimaryColumn: _TableColumnExpression {
    }
}
