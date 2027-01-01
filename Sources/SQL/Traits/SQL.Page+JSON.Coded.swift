#if JSON
    public import JSON

    extension SQL.Page where Row: JSON.Coded {
        public struct Coder: JSON.Coding {
            let object = JSON.Object(
                JSON.Member("rows", JSON.Array(Row.coder)),
                JSON.Member("more", JSON.Bool())
            )

            public init() {}
        }
    }

    extension SQL.Page.Coder where Row: JSON.Coded {
        public typealias Input = JSON.Span.Stream
        public typealias Output = SQL.Page<Row>
        public typealias Failure = JSON.Error

        public var shape: JSON.Shape {
            object.shape
        }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> SQL.Page<Row> {
            let output = try object.parse(&input)
            return SQL.Page(rows: output.0, more: output.1)
        }

        public func serialize(_ output: borrowing SQL.Page<Row>, into buffer: inout Buffer) throws(JSON.Error) {
            try object.serialize((output.rows, output.more), into: &buffer)
        }
    }

    extension SQL.Page: JSON.Coded where Row: JSON.Coded {
        public static var coder: Coder { Coder() }
    }
#endif
