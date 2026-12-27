extension SQL.Search {
    public struct Hit: Sendable, Hashable {
        public let key: SQL.Search.Key

        public let title: String

        public init(key: SQL.Search.Key, title: String) {
            self.key = key
            self.title = title
        }
    }
}
