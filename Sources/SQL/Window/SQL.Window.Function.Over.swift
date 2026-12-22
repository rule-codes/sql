internal import ISO_9075

extension SQL.Window.Function {
    enum Over {
        case specification(ISO.`9075`.Fragment)
        case name(String)
    }
}

extension SQL.Window.Function.Over: Sendable {}
