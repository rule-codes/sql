import Byte
import ISO_9075_2

extension Optional.Definition where Wrapped.Definition: SQL.Keyed.Definition {
    public struct Primary: _TableColumnExpression {
    }
}
