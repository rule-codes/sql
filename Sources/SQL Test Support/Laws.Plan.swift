public import ISO_9075_2
import ISO_9075_3
import SQL

extension Laws {
    public struct Plan: Sendable {
        let preparing: [ISO.`9075`.`2`.Fragment]
        let explaining: ISO.`9075`.`2`.Fragment
        let column: Int
        let scanning: @Sendable ([String], SQL.Search.Index) -> [String]
    }
}

extension Laws.Plan {
    public static var sqlite: Self {
        Self(preparing: [], explaining: "EXPLAIN QUERY PLAN ", column: 3) { lines, index in
            let grown = [index.name, index.words, index.grams, "d", "w"]
            return lines.filter { line in
                let words = line.split(separator: " ").map(String.init)
                guard words.count > 1 else { return false }
                if words[0] == "SCAN" { return grown.contains(words[1]) || words[1] == index.stems && !line.contains(":M") }
                return words[0] == "SEARCH" && grown.contains(words[1]) && words.contains("AUTOMATIC")
            }
        }
    }

    public static var postgresql: Self {
        let preparing: [ISO.`9075`.`2`.Fragment] = [
            "SET LOCAL enable_seqscan = off", "SET LOCAL enable_hashjoin = off", "SET LOCAL enable_mergejoin = off",
        ]
        return Self(preparing: preparing, explaining: "EXPLAIN ", column: 0) { lines, index in
            var nodes: [[String]] = []
            for line in lines {
                if nodes.isEmpty || line.contains("->") {
                    nodes.append([line])
                } else {
                    nodes[nodes.index(before: nodes.endIndex)].append(line)
                }
            }
            return nodes.compactMap { node in
                guard let head = node.first, head.contains("Seq Scan on ") || head.contains("Index Scan ") || head.contains("Index Only Scan "),
                    head.contains(" on \(index.name)"),
                    node.contains(where: { $0.contains("Filter:") }),
                    !node.contains(where: { $0.contains("Index Cond:") })
                else { return nil }
                return node.joined(separator: "\n")
            }
        }
    }
}

extension Laws.Plan {
    func scans(
        of statement: ISO.`9075`.`2`.Fragment,
        in index: SQL.Search.Index,
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) -> [String] {
        let lines = try connection.fetchAll("\(explaining)\(statement)") { row throws(ISO.`9075`.`3`.Error) in
            var decoder = SQL.Query.Decoding.Row(row: row)
            do throws(SQL.Query.Decoding.Error) {
                for _ in 0..<column { _ = try Int(decoder: &decoder) }
                return try String(decoder: &decoder)
            } catch {
                throw .decoding("\(error)")
            }
        }
        return scanning(lines, index)
    }
}
