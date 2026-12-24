#if Tagged
    public import Tagged
    public import ISO_9075_2

    extension Tagged: _OptionalPromotable
    where Tag: ~Copyable & ~Escapable, Underlying: _OptionalPromotable {}

    extension Tagged: SQL.Query.Bindable where Tag: ~Copyable & ~Escapable, Underlying: SQL.Query.Bindable {
        public var parameter: ISO.`9075`.`2`.Value {
            underlying.parameter
        }
    }

    extension Tagged: SQL.Query.Decodable where Tag: ~Copyable & ~Escapable, Underlying: SQL.Query.Decodable {
        public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
            self.init(_unchecked: try Underlying(decoder: &decoder))
        }
    }

    extension Tagged: SQL.Query.Expression where Tag: ~Copyable & ~Escapable, Underlying: SQL.Query.Expression {
        public var fragment: ISO.`9075`.`2`.Fragment {
            underlying.fragment
        }
    }

    extension Tagged: SQL.Query.Representable
    where Tag: ~Copyable & ~Escapable, Underlying: SQL.Query.Representable {
        public typealias QueryOutput = Tagged<Tag, Underlying.QueryOutput>

        public var output: QueryOutput {
            QueryOutput(_unchecked: underlying.output)
        }

        public init(output: QueryOutput) {
            self.init(_unchecked: Underlying(output: output.underlying))
        }

        public static func fragment(decoding fragment: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment {
            Underlying.fragment(decoding: fragment)
        }

        public static func _queryFragment(jsonEncoding fragment: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment {
            Underlying._queryFragment(jsonEncoding: fragment)
        }

        public static func _queryFragment(jsonDecoding fragment: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment {
            Underlying._queryFragment(jsonDecoding: fragment)
        }

    }
#endif
