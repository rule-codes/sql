import Byte
import ISO_9075_Foundation

public struct _UnwrapExpression<Base: SQL.Query.Expression>: SQL.Query.Expression
where Base.QueryValue: _OptionalProtocol {
    let base: Base
}
