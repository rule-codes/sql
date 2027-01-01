public import ISO_9075_3
import Optic

extension Array where Element: SQL.Mapped {
    public init(_ values: [Element.Value]) {
        self = []
        reserveCapacity(values.count)
        let write = Element.body.partial.backward
        for value in values { append(write(value)) }
    }

    public func values() throws(ISO.`9075`.`3`.Error) -> [Element.Value] {
        var values: [Element.Value] = []
        values.reserveCapacity(count)
        let read = Element.body.partial.forward
        for row in self {
            do throws(SQL.Unreadable) {
                values.append(try read(row))
            } catch {
                throw .decoding("\(error.table).\(error.column) cannot be read: \(error.stored)")
            }
        }
        return values
    }

    public func values<Failure: SQL.Failure>(as _: Failure.Type) throws(Failure) -> [Element.Value] {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in try values() }
    }
}
