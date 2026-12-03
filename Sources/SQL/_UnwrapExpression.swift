public import Byte
public import ISO_9075_Foundation

public struct _UnwrapExpression<Base: SQL.QueryExpression>: SQL.QueryExpression
where Base.QueryValue: _OptionalProtocol {
    let base: Base
}
