public import Cardinal
import Product_Macro

extension SQL.Search {
    @Memberwise
    public struct Document: Sendable, Hashable {
        public let key: SQL.Search.Key

        public let title: String

        @Default("")
        public let secondary: String

        @Default("")
        public let text: String

        @Default(0)
        public let priority: Cardinal
    }
}
