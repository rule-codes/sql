import ISO_9075_3
import _Concurrency

extension SQL.Follow.Read {
    final class Source {
        let next: Next

        init(next: @escaping Next) {
            self.next = next
        }
    }
}
