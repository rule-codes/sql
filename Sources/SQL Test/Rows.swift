public import SQL
public import Snapshot

extension Snapshot.Strategy where Input: SQL::SQL.Statement & _Capturable, Output == Swift.String {
    public static var sql: Self {
        Snapshot.Strategy<Swift.String, Swift.String>.lines.pullback { $0.query.debugDescription }
    }
}

extension Snapshot.Strategy where Input: SQL.Query.Expression & _Capturable, Output == Swift.String {
    public static var sql: Self {
        Snapshot.Strategy<Swift.String, Swift.String>.lines.pullback { $0.fragment.debugDescription }
    }
}

#if !hasFeature(Embedded)
    extension Snapshot.Strategy where Output == Swift.String {
        public static func rows<Row, Failure: Swift.Error>(
            _ execute: @escaping @Sendable (Input) throws(Failure) -> [Row],
            drawing: @escaping @Sendable (Any) -> Swift.String? = { _ in nil }
        ) -> Self {
            Snapshot.Strategy<Swift.String, Swift.String>.lines.pullback { (value: Input) in
                do throws(Failure) {
                    return Rows(drawing: drawing).table(try execute(value))
                } catch {
                    return Swift.String(describing: error)
                }
            }
        }
    }

    private struct Rows {
        let drawing: @Sendable (Any) -> Swift.String?
    }

    extension Rows {
        func table<Row>(_ rows: [Row]) -> Swift.String {
            guard !rows.isEmpty else { return "(No results)" }
            let cellRows: [[[Swift.String]]] = rows.map { row in
                let mirror = Mirror(reflecting: row)
                let values = mirror.displayStyle == .tuple ? mirror.children.map(\.value) : [row]
                return values.map { cell($0).split(separator: "\n", omittingEmptySubsequences: false).map(Swift.String.init) }
            }
            let widest = cellRows.reduce(into: [Swift.String]()) { widest, row in
                let longest = row.map { lines in lines.reduce("") { $0.count < $1.count ? $1 : $0 } }
                let shared = zip(widest, longest).map { $0.count < $1.count ? $1 : $0 }
                widest = shared + widest.dropFirst(shared.count) + longest.dropFirst(shared.count)
            }
            let isMultiline = cellRows.contains { row in row.contains { $0.count > 1 } }
            func border(_ left: Swift.String, _ middle: Swift.String, _ right: Swift.String) -> Swift.String {
                left + widest.map { Swift.String($0.map { _ in "─" }) }.joined(separator: middle) + right
            }
            let rendered = cellRows.map { row in
                var left = row.map { $0[...] }
                var drawn: [Swift.String] = []
                while left.contains(where: { !$0.isEmpty }) {
                    let cells = zip(left, widest).map { lines, widest in
                        let text = lines.first ?? ""
                        return text + widest.dropFirst(text.count).map { _ in " " }
                    }
                    drawn.append("│ " + cells.joined(separator: " │ ") + " │")
                    left = left.map { $0.dropFirst() }
                }
                return drawn.joined(separator: "\n")
            }
            let separator = isMultiline ? "\n" + border("├─", "─┼─", "─┤") + "\n" : "\n"
            return [border("┌─", "─┬─", "─┐"), rendered.joined(separator: separator), border("└─", "─┴─", "─┘")]
                .joined(separator: "\n")
        }

        func cell(_ value: Any) -> Swift.String {
            if let drawn = drawing(value) { return drawn }
            let mirror = Mirror(reflecting: value)
            switch mirror.displayStyle {
            case .optional:
                return mirror.children.first.map { cell($0.value) } ?? "nil"

            case .struct, .class:
                guard !(value is any CustomStringConvertible), !(value is any CustomDebugStringConvertible),
                    !(value is any SQL.Query.Bindable), !mirror.children.isEmpty
                else { return inline(value) }
                let fields = zip(mirror.children.lazy.compactMap(\.label), mirror.children.lazy.map(\.value)).map { label, value in
                    "  \(label): "
                        + inline(value).split(separator: "\n", omittingEmptySubsequences: false)
                        .joined(separator: "\n  ")
                }
                return "\(type(of: value))(\n" + fields.joined(separator: ",\n") + "\n)"

            default:
                return inline(value)
            }
        }

        func inline(_ value: Any) -> Swift.String {
            if let drawn = drawing(value) { return drawn }
            let mirror = Mirror(reflecting: value)
            if mirror.displayStyle == .optional {
                return mirror.children.first.map { inline($0.value) } ?? "nil"
            }
            if let string = value as? Swift.String {
                return Swift.String(reflecting: string)
            }
            if !(value is any CustomStringConvertible), let value = value as? any SQL.Query.Bindable {
                return value.fragment.debugDescription
            }
            return Swift.String(describing: value)
        }
    }
#endif
