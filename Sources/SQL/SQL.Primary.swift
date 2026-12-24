public import ISO_9075_2

extension SQL {
    public struct Primary: Hashable, Sendable {
        public var name: String

        public var schema: String?

        public var correlation: String?

        public var fragment: ISO.`9075`.`2`.Fragment

        public init(
            name: String,
            schema: String? = nil,
            correlation: String? = nil,
            fragment: ISO.`9075`.`2`.Fragment? = nil
        ) {
            self.name = name
            self.schema = schema
            self.correlation = correlation
            self.fragment = fragment ?? ISO.`9075`.`2`.Fragment(quote: name)
        }
    }
}
