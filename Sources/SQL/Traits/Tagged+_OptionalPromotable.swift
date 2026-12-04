#if Tagged
    public import Tagged
    public import ISO_9075_Foundation

    extension Tagged: _OptionalPromotable
    where Tag: ~Copyable & ~Escapable, Underlying: _OptionalPromotable {}

    extension Tagged: SQL.Query.Bindable where Tag: ~Copyable & ~Escapable, Underlying: SQL.Query.Bindable {
        public var queryBinding: ISO.`9075`.Value {
            underlying.queryBinding
        }
    }

    extension Tagged: SQL.Query.Decodable where Tag: ~Copyable & ~Escapable, Underlying: SQL.Query.Decodable {
        public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
            self.init(_unchecked: try Underlying(decoder: &decoder))
        }
    }

    extension Tagged: SQL.Query.Expression where Tag: ~Copyable & ~Escapable, Underlying: SQL.Query.Expression {
        public var queryFragment: ISO.`9075`.Fragment {
            underlying.queryFragment
        }
    }

    extension Tagged: SQL.Query.Representable
    where Tag: ~Copyable & ~Escapable, Underlying: SQL.Query.Representable {
        public typealias QueryOutput = Tagged<Tag, Underlying.QueryOutput>

        public var queryOutput: QueryOutput {
            QueryOutput(_unchecked: underlying.queryOutput)
        }

        public init(queryOutput: QueryOutput) {
            self.init(_unchecked: Underlying(queryOutput: queryOutput.underlying))
        }

        public static func queryFragment(decoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment {
            Underlying.queryFragment(decoding: queryFragment)
        }

        public static func _queryFragment(jsonEncoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment {
            Underlying._queryFragment(jsonEncoding: queryFragment)
        }

        public static func _queryFragment(jsonDecoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment {
            Underlying._queryFragment(jsonDecoding: queryFragment)
        }

    }
#endif
