public import Cardinal

extension SQL.Search {
    public struct Document: Sendable, Hashable {
        public let key: SQL.Search.Key

        public let title: String

        public let secondary: String

        public let text: String

        public let priority: Cardinal

        public init(key: SQL.Search.Key, title: String, secondary: String = "", text: String = "", priority: Cardinal = 0) {
            self.key = key
            self.title = title
            self.secondary = secondary
            self.text = text
            self.priority = priority
        }
    }
}
