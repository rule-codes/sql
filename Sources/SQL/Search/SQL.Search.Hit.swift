extension SQL.Search {
    public struct Hit: Sendable, Hashable {
        public let key: Int

        public let title: String

        public init(key: Int, title: String) {
            self.key = key
            self.title = title
        }
    }
}
