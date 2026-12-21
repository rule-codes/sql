internal import Cardinal
internal import ISO_9075

extension SQL {
    protocol Bounded {
        func limited(to bound: Cardinal) -> ISO.`9075`.Fragment
    }
}
