import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
public import SwiftSyntaxMacros

package enum SQLMacro: ExpressionMacro {}

extension SQLMacro {
    public static func expansion<N: FreestandingMacroExpansionSyntax, C: MacroExpansionContext>(
        of node: N,
        in context: C
    ) throws(MacroExpansionErrorMessage) -> ExprSyntax {
        guard let argument = node.arguments.first?.expression else {
            throw MacroExpansionErrorMessage("#sql requires at least one argument")
        }
        if let string = argument.as(StringLiteralExprSyntax.self) {
            diagnose(string, of: node, in: context)
        }
        return "\(moduleName)::SQL.Expression(\(argument))"
    }
}

extension SQLMacro {
    private typealias Mark = (delimiter: UInt8, segment: StringSegmentSyntax, offset: Int)

    private static func diagnose(
        _ string: StringLiteralExprSyntax,
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) {
        var parentheses: [Mark] = []
        var quote: Mark?
        var unexpectedClose: Mark?
        var isInComment = false
        var preceding: StringSegmentSyntax?
        for segment in string.segments {
            switch segment {
            case .expressionSegment(let bind):
                if let quote, quote.segment == preceding, let expression = bind.expressions.first, expression.label?.text != "raw" {
                    context.diagnose(quoted(bind, expression, after: quote, in: string))
                }

            case .stringSegment(let segment):
                preceding = segment
                let bytes = segment.content.syntaxTextBytes
                let following = bytes.dropFirst().map(Optional.some) + [nil]
                var isPaired = false
                for ((offset, byte), next) in zip(bytes.enumerated(), following) {
                    if isPaired {
                        isPaired = false
                        continue
                    }
                    if isInComment {
                        isInComment = byte != UInt8(ascii: "\n")
                        continue
                    }
                    if let opening = quote {
                        guard byte == opening.delimiter else { continue }
                        if next == byte, opening.segment == segment {
                            isPaired = true
                        } else {
                            quote = nil
                        }
                        continue
                    }
                    switch byte {
                    case UInt8(ascii: "("):
                        parentheses.append((byte, segment, offset))

                    case UInt8(ascii: ")"):
                        if parentheses.popLast() == nil {
                            unexpectedClose = (byte, segment, offset)
                        }

                    case UInt8(ascii: "'"), UInt8(ascii: #"""#):
                        quote = (byte, segment, offset)

                    case UInt8(ascii: "-") where next == byte:
                        isPaired = true
                        isInComment = true

                    default:
                        break
                    }
                }
            }
        }
        if let mark = quote ?? parentheses.last {
            let closing = mark.delimiter == UInt8(ascii: "(") ? UInt8(ascii: ")") : mark.delimiter
            context.diagnose(
                unmatched(mark, "Cannot find \(name(closing)) to match opening \(name(mark.delimiter))", in: string, of: node)
            )
        }
        if let mark = unexpectedClose {
            context.diagnose(unmatched(mark, "Cannot find '(' to match closing ')'", in: string, of: node))
        }
    }

    private static func quoted(
        _ bind: ExpressionSegmentSyntax,
        _ expression: LabeledExprSyntax,
        after quote: Mark,
        in string: StringLiteralExprSyntax
    ) -> Diagnostic {
        .error(
            """
            Bind after opening \(name(quote.delimiter)) in SQL string, producing invalid fragment; did you mean to \
            make this explicit? To interpolate raw SQL, use '\\(raw:)'.
            """,
            at: Syntax(bind),
            notes: [.note("Opening \(name(quote.delimiter))", at: Syntax(string), position: position(quote))],
            fixIts: [
                .replacing(
                    Syntax(expression),
                    with: Syntax(
                        expression
                            .with(\.label, .identifier("raw"))
                            .with(\.colon, .colonToken(trailingTrivia: " "))
                    ),
                    "Insert 'raw: '"
                )
            ]
        )
    }

    private static func unmatched(
        _ mark: Mark,
        _ finding: String,
        in string: StringLiteralExprSyntax,
        of node: some FreestandingMacroExpansionSyntax
    ) -> Diagnostic {
        let explicit: ExprSyntax = "\(moduleName).Expression(\(node.arguments))"
        return .warning(
            "\(finding) in SQL string, producing incomplete fragment; did you mean to make this explicit?",
            at: Syntax(string),
            position: position(mark),
            fixIts: [
                .replacing(Syntax(node), with: Syntax(explicit), "Use 'SQL.Expression.init(_:)' to silence this warning")
            ]
        )
    }

    private static func name(_ delimiter: UInt8) -> String {
        delimiter == UInt8(ascii: "'") ? #""'""# : "'\(UnicodeScalar(delimiter))'"
    }

    private static func position(_ mark: Mark) -> AbsolutePosition {
        mark.segment.position.advanced(by: mark.offset)
    }
}
