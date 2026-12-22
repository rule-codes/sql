public import Coder
import Optic
public import SQL

extension SQL.Mapping: Coding {
    public func parse(_ input: inout Record) throws(SQL.Unreadable) -> Value { try partial.forward(input) }

    public func serialize(_ output: borrowing Value, into buffer: inout Record?) throws(SQL.Unreadable) {
        buffer = partial.backward(copy output)
    }
}
