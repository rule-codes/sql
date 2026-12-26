extension SQL.Search {
    public struct Document: Sendable, Hashable {
        public let key: Int

        public let title: String

        public let secondary: String

        public let text: String

        public let priority: Int

        public init(key: Int, title: String, secondary: String = "", text: String = "", priority: Int = 0) {
            self.key = key
            self.title = title
            self.secondary = secondary
            self.text = text
            self.priority = priority
        }
    }
}
