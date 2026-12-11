import ISO_9075_Call_Level_Interface

extension SQL.Follow.Read {
    final class Source {
        let next: Next

        init(next: @escaping Next) {
            self.next = next
        }
    }
}
