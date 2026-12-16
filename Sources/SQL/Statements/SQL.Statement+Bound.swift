public import Cardinal
public import ISO_9075

extension SQL.Statement {
    @usableFromInline
    func query(maximum bound: Cardinal) -> ISO.`9075`.Fragment {
        guard let select = self as? any SQL.Query.Select else { return query }
        return select.limited(to: bound)
    }
}
