import Byte
import ISO_9075

extension Optional.Definition where Wrapped.Definition: SQL.Keyed.Definition {
    public struct Primary: _TableColumnExpression {
    }
}
