import Algebra_Shape_Syntax
import SwiftBasicFormat
import SwiftDiagnostics
import SwiftParser
import SwiftSyntax
import SwiftSyntaxBuilder
public import SwiftSyntaxMacros

package enum TableMacro {}

extension TableMacro: ExtensionMacro {
    public static func expansion<
        D: DeclGroupSyntax,
        T: TypeSyntaxProtocol,
        C: MacroExpansionContext
    >(
        of node: AttributeSyntax,
        attachedTo declaration: D,
        providingExtensionsOf type: T,
        conformingTo protocols: [TypeSyntax],
        in context: C
    ) throws -> [ExtensionDeclSyntax] {
        let attributeName = node.attributeName.identifier ?? "Table"
        if node.attributeName.identifier == "Selection",
            let tableNode = declaration.macroApplication(for: "Table")
        {
            context.report(
                .warning(
                    """
                    '@Table' and '@Selection' should not be applied together

                    Apply '@Table' to types representing stored tables, virtual tables, and database views.

                    Apply '@Selection' to types representing multiple columns that can be selected from a \
                    table or query, and types that represent common table expressions.
                    """,
                    at: Syntax(node),
                    fixIts: [
                        .replacing(Syntax(node), with: Syntax(TokenSyntax("")), "Remove '@Selection'"),
                        .replacing(Syntax(tableNode), with: Syntax(TokenSyntax("")), "Remove '@Table'"),
                    ]
                )
            )
            return []
        }
        guard
            declaration.isTableMacroSupported,
            declaration.declarationName != nil
        else {
            context.report(
                .error("'@\(attributeName)' can only be applied to struct and enum types", at: Syntax(declaration.introducer))
            )
            return []
        }

        var all: [TokenSyntax] = []
        var diagnostics: [Diagnostic] = []

        let isDraft = node.attributeName.identifier == "_Draft"
        var primaryKey: (identifier: TokenSyntax, label: TokenSyntax?)?
        let selfRewriter = SelfRewriter(
            selfEquivalent: type.as(IdentifierTypeSyntax.self)?.name ?? "QueryValue"
        )
        let hasExplicitPrimaryKey = declaration.hasExplicitPrimaryKey
        if case .argumentList(let arguments) = node.arguments {
            for argument in arguments {
                switch argument.label {
                case nil:
                    if isDraft {
                        if argument.expression.as(MemberAccessExprSyntax.self)?.base == nil {
                            diagnostics.append(.error("Argument must be a type literal", at: Syntax(argument.expression)))
                        }
                    } else if !argument.expression.isNonEmptyStringLiteral {
                        diagnostics.append(.unnamed(argument.expression))
                    }

                case .some(let label) where label.text == "schema":
                    if !argument.expression.isNonEmptyStringLiteral {
                        diagnostics.append(.unnamed(argument.expression))
                    }

                case let label?:
                    diagnostics.append(.unexpected(label))
                }
            }
        }

        let access = Self.access(of: declaration, in: context)

        var initDecoder: String?
        if declaration.is(StructDeclSyntax.self) {
            var decodings: [String] = []
            var decodingUnwrappings: [String] = []
            var decodingAssignments: [String] = []
            for member in declaration.memberBlock.members {
                guard
                    let property = member.decl.as(VariableDeclSyntax.self),
                    !property.isStatic,
                    !property.isComputed
                else { continue }
                guard
                    property.bindings.count == 1,
                    let binding = property.bindings.first,
                    let identifier = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier
                        .trimmed
                else {
                    diagnostics.append(
                        .error("Table property must contain a single value representing one or more columns", at: Syntax(property))
                    )
                    continue
                }
                if let reserved = reservedColumnDiagnostic(identifier, node: Syntax(property)) {
                    diagnostics.append(reserved)
                    continue
                }

                var columnQueryValueType =
                    (binding.typeAnnotation?.type.trimmed
                    ?? binding.initializer?.value.literalType)
                    .map { $0.rewritten(selfRewriter) }
                var isPrimaryKey =
                    !hasExplicitPrimaryKey && primaryKey == nil && identifier.text == "id"
                var isEphemeral = false
                var isExplicitColumn = false

                for attribute in property.attributes {
                    guard
                        let attribute = attribute.as(AttributeSyntax.self),
                        let attributeName = attribute.attributeName.as(IdentifierTypeSyntax.self)?
                            .name.text
                    else { continue }
                    isEphemeral = isEphemeral || attributeName == "Ephemeral"
                    isExplicitColumn =
                        isExplicitColumn || attributeName == "Column"
                    guard
                        isExplicitColumn || isEphemeral,
                        case .argumentList(let arguments) = attribute.arguments
                    else { continue }

                    for argument in arguments {
                        switch argument.label {
                        case nil:
                            if !argument.expression.isNonEmptyStringLiteral {
                                diagnostics.append(.unnamed(argument.expression))
                            }

                        case .some(let label) where label.text == "as":
                            guard
                                let memberAccess = argument.expression.as(
                                    MemberAccessExprSyntax.self
                                ),
                                memberAccess.declName.baseName.tokenKind == .keyword(.self),
                                let base = memberAccess.base
                            else {
                                diagnostics.append(.error("Argument 'as' must be a type literal", at: Syntax(argument.expression)))
                                continue
                            }

                            columnQueryValueType = TypeSyntax.parsed(base.rewritten(selfRewriter).trimmedDescription)

                        case .some(let label) where label.text == "primaryKey":
                            guard
                                argument.expression.as(BooleanLiteralExprSyntax.self)?.literal
                                    .tokenKind
                                    == .keyword(.true)
                            else {
                                isPrimaryKey = false
                                break
                            }
                            if let primaryKey, let originalLabel = primaryKey.label {
                                diagnostics.append(
                                    .error(
                                        """
                                        '@Table' only supports a single primary key field; use '@Selection' to \
                                        define a type representing a composite primary key
                                        """,
                                        at: Syntax(label),
                                        notes: [.note("Primary key already applied to '\(primaryKey.identifier)'", at: Syntax(originalLabel), position: originalLabel.position)],
                                        fixIts: [.replacing(Syntax(attribute), with: Syntax(attribute.removing(argument, from: arguments)), "Remove 'primaryKey: true'")]
                                    )
                                )
                            }
                            isPrimaryKey = true
                            primaryKey = (identifier: identifier, label: label)

                        case .some(let label) where label.text == "generated":
                            guard
                                let memberName = argument.expression.as(
                                    MemberAccessExprSyntax.self
                                )?.declName
                                    .baseName.text,
                                ["stored", "virtual"].contains(memberName)
                            else {
                                continue
                            }
                            guard property.bindingSpecifier.tokenKind == .keyword(.let)
                            else {
                                diagnostics.append(
                                    .error(
                                        "Generated column property must be declared with a 'let'",
                                        at: Syntax(property.bindingSpecifier),
                                        fixIts: [
                                            .replacing(
                                                Syntax(property.bindingSpecifier),
                                                with: Syntax(property.bindingSpecifier.with(\.tokenKind, .keyword(.let))),
                                                "Replace 'var' with 'let'"
                                            )
                                        ]
                                    )
                                )
                                continue
                            }

                        case .some(let label) where label.text == "lazyInitializable":
                            guard !isDraft, binding.typeAnnotation?.type.isOptionalType == true
                            else { break }
                            context.report(
                                .warning(
                                    "Argument 'lazyInitializable' has no effect on optional column '\(identifier.text)'",
                                    at: Syntax(argument),
                                    fixIts: [.replacing(Syntax(attribute), with: Syntax(attribute.removing(argument, from: arguments)), "Remove 'lazyInitializable'")]
                                )
                            )

                        case let label?:
                            diagnostics.append(.unexpected(label))
                        }
                    }
                }
                guard !isEphemeral
                else { continue }

                if isPrimaryKey, primaryKey?.identifier.text != identifier.text {
                    primaryKey = (identifier: identifier, label: nil)
                }

                all.append(identifier)
                let decodeArgument = "Self.columns.\(identifier)"
                if columnQueryValueType.map(\.isOptionalType) ?? false {
                    decodings.append(
                        """
                        self.\(identifier) = try decoder.decode(\(decodeArgument))
                        """
                    )
                } else {
                    decodings.append(
                        """
                        let \(identifier) = try decoder.decode(\(decodeArgument))
                        """
                    )
                    decodingUnwrappings.append(
                        """
                        guard let \(identifier) else {
                        throw \(moduleName)::SQL.Query.Decoding.Error.missingRequiredColumn
                        }
                        """
                    )
                    decodingAssignments.append(
                        """
                        self.\(identifier) = \(identifier)
                        """
                    )
                }
            }
            initDecoder = """
                \(access)\(nonisolated)\
                init(decoder: inout some \(moduleName)::SQL.Query.Decoder & ~Swift.Escapable) throws(\(moduleName)::SQL.Query.Decoding.Error) {
                \((decodings + decodingUnwrappings + decodingAssignments).joined(separator: "\n"))
                }
                """
        } else if declaration.is(EnumDeclSyntax.self) {
            var decodings: [String] = []
            var decodingAssignments: [String] = []
            for member in declaration.memberBlock.members {
                guard let caseDecl = member.decl.as(EnumCaseDeclSyntax.self) else { continue }
                guard
                    caseDecl.elements.count == 1,
                    let caseElement = caseDecl.elements.first,
                    let parameters = caseElement.parameterClause?.parameters,
                    parameters.count == 1,
                    let parameter = parameters.first
                else {
                    diagnostics.append(
                        .error("Table case must contain a single associated value representing one or more columns", at: Syntax(caseDecl))
                    )
                    continue
                }

                let identifier = caseElement.name
                if let reserved = reservedColumnDiagnostic(identifier, node: Syntax(caseElement)) {
                    diagnostics.append(reserved)
                    continue
                }
                var isExplicitColumn = false

                for attribute in caseDecl.attributes {
                    guard
                        let attribute = attribute.as(AttributeSyntax.self),
                        let attributeName = attribute.attributeName.as(IdentifierTypeSyntax.self)?
                            .name.text
                    else { continue }
                    guard
                        attributeName != "Ephemeral"
                    else {
                        diagnostics.append(
                            .error(
                                "Table case cannot be ephemeral",
                                at: Syntax(attribute),
                                fixIts: [.replacing(Syntax(attribute), with: Syntax(TokenSyntax("")), "Remove '@Ephemeral'")]
                            )
                        )
                        continue
                    }
                    isExplicitColumn =
                        isExplicitColumn || attributeName == "Column"
                    guard
                        isExplicitColumn,
                        case .argumentList(let arguments) = attribute.arguments
                    else { continue }

                    for argument in arguments {
                        switch argument.label {
                        case nil:
                            if !argument.expression.isNonEmptyStringLiteral {
                                diagnostics.append(.unnamed(argument.expression))
                            }

                        case .some(let label) where label.text == "as":
                            guard
                                let memberAccess = argument.expression.as(
                                    MemberAccessExprSyntax.self
                                ),
                                memberAccess.declName.baseName.tokenKind == .keyword(.self),
                                memberAccess.base != nil
                            else {
                                diagnostics.append(.error("Argument 'as' must be a type literal", at: Syntax(argument.expression)))
                                continue
                            }

                        case .some(let label) where label.text == "primaryKey":
                            diagnostics.append(.unsupported("primaryKey", argument.expression))

                        case .some(let label) where label.text == "generated":
                            diagnostics.append(.unsupported("generated", argument.expression))

                        case .some(let label) where label.text == "lazyInitializable":
                            diagnostics.append(.unsupported("lazyInitializable", argument.expression))

                        case let label?:
                            diagnostics.append(.unexpected(label))
                        }
                    }
                }

                all.append(identifier)
                decodings.append(
                    """
                    let \(identifier) = try decoder.decode(Self.columns.\(identifier)) ?? nil
                    """
                )
                let caseArgumentLabel: String =
                    if let firstName = parameter.firstName, firstName.tokenKind != .wildcard {
                        "\(firstName.text.trimmingBackticks()): "
                    } else {
                        ""
                    }
                decodingAssignments.append(
                    """
                    if let \(identifier) {
                    self = .\(identifier)(\(caseArgumentLabel)\(identifier))
                    }
                    """
                )
            }
            initDecoder = """
                \(access)\(nonisolated)init(decoder: inout some \(moduleName)::SQL.Query.Decoder & ~Swift.Escapable) throws(\(moduleName)::SQL.Query.Decoding.Error) {
                \(decodings.joined(separator: "\n"))
                \(decodingAssignments.joined(separator: " else ")) else {
                throw \(moduleName)::SQL.Query.Decoding.Error.missingRequiredColumn
                }
                }
                """
        }

        let initFromOther = """
            \(access)\(nonisolated)init(_ other: SourceTable) {
            \(all.map { "self.\($0) = other.\($0)" }.joined(separator: "\n"))
            }
            """

        var conformances: [String] = []
        var protocolNames: [String] =
            isDraft
            ? []
            : primaryKey != nil
                ? ["SQL.Table", "SQL.Keyed.Table"]
                : ["SQL.Table"]
        if node.attributeName.identifier == "Selection" {
            protocolNames.append("_Selection")
        }
        if let inheritanceClause = declaration.inheritanceClause {
            let inherited = Set(inheritanceClause.inheritedTypes.map(\.type.trimmedDescription))
            for type in protocolNames {
                if !(inherited.contains(type) || inherited.contains("\(moduleName)::\(type)")) {
                    conformances.append("\(moduleName)::\(type)")
                }
            }
        } else {
            conformances = protocolNames.map { "\(moduleName)::\($0)" }
        }

        if all.isEmpty {
            let missing = declaration.is(EnumDeclSyntax.self) ? "case" : "stored column property"
            diagnostics.append(.error("'@\(attributeName)' requires at least one \(missing) to be defined on '\(type)'", at: Syntax(node)))
        }

        guard diagnostics.isEmpty else {
            for diagnostic in diagnostics { context.report(diagnostic) }
            return []
        }

        if !isDraft {
            conformances.append("\(moduleName)::SQL.Query.Partial")
            conformances.append("\(moduleName)::_SelectSource")
        }

        let extensionMembers = [initDecoder, isDraft ? initFromOther : nil].compactMap { $0 }

        return [
            DeclSyntax.parsed(
                """
                \(Algebra.Shape.Syntax.Availability.attributes(of: declaration.attributes)?.description ?? "")\(nonisolated)extension \(type)\
                \(conformances.isEmpty ? "" : ": \(conformances.joined(separator: ", "))") {
                \(extensionMembers.joined(separator: "\n"))
                }
                """
            )
        ]
        .compactMap { $0.as(ExtensionDeclSyntax.self) }
    }
}

extension TableMacro: MemberMacro {
    public static func expansion<D: DeclGroupSyntax, C: MacroExpansionContext>(
        of node: AttributeSyntax,
        providingMembersOf declaration: D,
        conformingTo protocols: [TypeSyntax],
        in context: C
    ) throws -> [DeclSyntax] {
        if node.attributeName.identifier == "Selection", declaration.hasMacroApplication("Table") {
            return []
        }
        guard
            declaration.isTableMacroSupported,
            let declarationName = declaration.declarationName
        else {
            return []
        }
        let type = IdentifierTypeSyntax(name: declarationName.trimmed)
        let access = Self.access(of: declaration, in: context)
        var all: [(name: TokenSyntax, firstName: TokenSyntax, type: TypeSyntax?, default: ExprSyntax?)] =
            []
        var allColumnNames: [TokenSyntax] = []
        var codingKeys: [(identifier: TokenSyntax, column: ExprSyntax?)] = []
        var codableEnumCases: [(identifier: TokenSyntax, label: TokenSyntax?, payloadType: TypeSyntax)] = []
        var enumColumnChecks: [String] = []
        var caseAccessors: [DeclSyntax] = []
        var writable: [TokenSyntax] = []
        var selectedColumns: [(name: TokenSyntax, type: TypeSyntax?)] = []
        var columnsProperties: [String] = []
        var columnWidths: [String] = []
        var expansionFailed = false

        var draftProperties: [DeclSyntax] = []
        var draftHasLazyColumn = false
        var primaryKey:
            (
                identifier: TokenSyntax,
                queryValueType: TypeSyntax?
            )?
        let selfRewriter = SelfRewriter(selfEquivalent: type.name)
        var selectionInitializers: [String] = []
        var columnTypesDecl: DeclSyntax?
        var columnWitnessDecl: DeclSyntax?
        var schemaName: ExprSyntax?
        var tableName = ExprSyntax(
            StringLiteralExprSyntax(
                content: declarationName.trimmed.text.lowercasingLeadingUppercase
            )
        )
        let hasExplicitPrimaryKey = declaration.hasExplicitPrimaryKey
        if node.attributeName.identifier != "_Draft",
            case .argumentList(let arguments) = node.arguments
        {
            for argument in arguments {
                switch argument.label {
                case nil:
                    tableName = argument.expression.trimmed

                case .some(let label) where label.text == "schema":
                    schemaName = argument.expression.trimmed

                default:
                    break
                }
            }
        }
        if declaration.is(StructDeclSyntax.self) {
            for member in declaration.memberBlock.members {
                guard
                    let property = member.decl.as(VariableDeclSyntax.self),
                    !property.isStatic,
                    !property.isComputed,
                    property.bindings.count == 1,
                    let binding = property.bindings.first,
                    let identifier = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier
                        .trimmed
                else { continue }

                var columnName = ExprSyntax(
                    StringLiteralExprSyntax(content: identifier.text.trimmingBackticks())
                )
                var columnQueryValueType =
                    (binding.typeAnnotation?.type.trimmed
                    ?? binding.initializer?.value.literalType)
                    .map { $0.rewritten(selfRewriter) }
                var isPrimaryKey =
                    !hasExplicitPrimaryKey
                    && primaryKey == nil
                    && identifier.text == "id"
                    && node.attributeName.identifier != "_Draft"
                var isEphemeral = false
                var isExplicitColumn = false
                var isGenerated = false
                var isLazyInitializable: Bool?

                for attribute in property.attributes {
                    guard
                        let attribute = attribute.as(AttributeSyntax.self),
                        let attributeName = attribute.attributeName.as(IdentifierTypeSyntax.self)?
                            .name.text
                    else { continue }
                    isEphemeral = isEphemeral || attributeName == "Ephemeral"
                    isExplicitColumn =
                        isExplicitColumn || attributeName == "Column"
                    guard
                        isExplicitColumn || isEphemeral,
                        case .argumentList(let arguments) = attribute.arguments
                    else { continue }

                    for argument in arguments {
                        switch argument.label {
                        case nil:
                            if !argument.expression.isNonEmptyStringLiteral {
                                expansionFailed = true
                            }
                            columnName = argument.expression

                        case .some(let label) where label.text == "as":
                            guard
                                let memberAccess = argument.expression.as(
                                    MemberAccessExprSyntax.self
                                ),
                                memberAccess.declName.baseName.tokenKind == .keyword(.self),
                                let base = memberAccess.base
                            else {
                                expansionFailed = true
                                continue
                            }

                            columnQueryValueType = TypeSyntax.parsed(base.rewritten(selfRewriter).trimmedDescription)

                        case .some(let label) where label.text == "primaryKey":
                            guard
                                argument.expression.as(BooleanLiteralExprSyntax.self)?.literal
                                    .tokenKind
                                    == .keyword(.true)
                            else {
                                isPrimaryKey = false
                                break
                            }
                            isPrimaryKey = true
                            if primaryKey != nil {
                                expansionFailed = true
                            }
                            primaryKey = (
                                identifier: identifier,
                                queryValueType: columnQueryValueType
                            )

                        case .some(let label) where label.text == "generated":
                            guard
                                let memberName = argument.expression.as(
                                    MemberAccessExprSyntax.self
                                )?.declName
                                    .baseName.text,
                                ["stored", "virtual"].contains(memberName)
                            else { continue }
                            isGenerated = true

                        case .some(let label) where label.text == "lazyInitializable":
                            isLazyInitializable =
                                argument.expression.as(BooleanLiteralExprSyntax.self)?.literal
                                .tokenKind
                                == .keyword(.true)

                        case let label?:
                            context.report(
                                .unexpected(label)
                            )
                        }
                    }
                }
                let isRenamedColumn =
                    !isEphemeral
                    && columnName.as(StringLiteralExprSyntax.self)?.representedLiteralValue
                        != identifier.text.trimmingBackticks()
                codingKeys.append(
                    (identifier: identifier, column: isRenamedColumn ? columnName : nil)
                )

                guard !isEphemeral
                else { continue }

                if isPrimaryKey {
                    primaryKey = (
                        identifier: identifier,
                        queryValueType: columnQueryValueType
                    )
                }

                selectedColumns.append((identifier, columnQueryValueType))
                columnWidths.append(
                    columnQueryValueType.map { "\($0.asDesugaredOptionalType())._columnWidth" }
                        ?? "\(moduleName)::_columnWidth(\\Self.\(identifier))"
                )

                let defaultValue =
                    binding.initializer?.value.rewritten(selfRewriter)
                    ?? (columnQueryValueType?.isOptionalType == true
                        ? ExprSyntax(NilLiteralExprSyntax()) : nil)
                let tableColumnType = isGenerated ? "SQL.Columns.Generated" : "_TableColumn"
                let tableColumnInitializer = isGenerated ? "" : ".for"
                func appendColumnProperty(primaryKey: Bool = false) {
                    columnsProperties.append(
                        """
                        @\(macrosModuleName)::\(primaryKey ? "_PrimaryKeyDefault" : "_ColumnDefinition") \
                        \(access)var \(primaryKey ? "primaryKey" : identifier) = \
                        \(moduleName)::\(tableColumnType)<\
                        QueryValue, \
                        \(columnQueryValueType?.trimmedDescription ?? "_")\
                        >\(tableColumnInitializer)(\
                        \(columnName), \
                        keyPath: \\QueryValue.\(identifier)\
                        )
                        """
                    )
                }
                appendColumnProperty()
                if isPrimaryKey {
                    appendColumnProperty(primaryKey: true)
                }
                all.append((identifier, "_", columnQueryValueType, defaultValue?.trimmed))
                allColumnNames.append(identifier)
                if !isGenerated {
                    writable.append(identifier)
                    let isLazyInitializableColumn = isLazyInitializable ?? false
                    if let primaryKey, primaryKey.identifier == identifier {
                        var property = property.unkeyed()
                        property = property.trimmed
                        var binding = binding
                        if let type = binding.typeAnnotation?.type.asOptionalType() {
                            binding.typeAnnotation?.type = type
                        } else if let value = binding.initializer?.value {
                            binding.initializer?.value = ExprSyntax.parsed("Optional(\(value.trimmed))")
                        }
                        property.bindings = [binding]
                        draftProperties.append(
                            DeclSyntax(
                                property
                                    .with(
                                        \.bindingSpecifier,
                                        .keyword(.var, trailingTrivia: .space)
                                    )
                                    .removingAccessors()
                                    .rewritten(selfRewriter)
                            )
                        )
                    } else if isLazyInitializableColumn,
                        let type = binding.typeAnnotation?.type,
                        !type.isOptionalType
                    {
                        draftHasLazyColumn = true
                        var property = property.lazy()
                        property = property.trimmed
                        var binding = binding
                        binding.typeAnnotation?.type = type.asOptionalType()
                        property.bindings = [binding]
                        draftProperties.append(
                            DeclSyntax(
                                property
                                    .with(
                                        \.bindingSpecifier,
                                        .keyword(.var, trailingTrivia: .space)
                                    )
                                    .removingAccessors()
                                    .rewritten(selfRewriter)
                            )
                        )
                    } else {
                        draftProperties.append(
                            DeclSyntax(
                                property.trimmed
                                    .with(\.attributes.trailingTrivia, .space)
                                    .with(\.bindingSpecifier.leadingTrivia, "")
                                    .removingAccessors()
                                    .rewritten(selfRewriter)
                            )
                        )
                    }
                }
            }
            let witnessColumns = all.filter { $0.type == nil && $0.default != nil }
            if !witnessColumns.isEmpty {
                let requirements = witnessColumns.map {
                    "associatedtype \($0.name)\nstatic var \($0.name.text.trimmingBackticks())Default: \($0.name) { get }"
                }
                let witnesses = witnessColumns.compactMap { column in
                    column.default.map {
                        "@\(macrosModuleName)::_ColumnDefault\n\(access)static var \(column.name.text.trimmingBackticks())Default = \($0)"
                    }
                }
                columnTypesDecl = DeclSyntax.parsed(
                    """
                    \(access)protocol _$ColumnTypes {
                    \(requirements.joined(separator: "\n"))
                    }
                    """
                )
                columnWitnessDecl = DeclSyntax.parsed(
                    """
                    \(access)\(nonisolated)enum _$ColumnWitness: _$ColumnTypes {
                    \(witnesses.joined(separator: "\n"))
                    }
                    """
                )
            }
            let selectionInitArguments =
                all
                .map { name, _, type, `default` in
                    var query = "\(name): some \(moduleName)::SQL.Query.Expression"
                    if let type {
                        query.append("<\(type)>")
                        if let `default` {
                            query.append(
                                " = \(type.asDesugaredOptionalType())(output: \(`default`))"
                            )
                        }
                    } else if let `default` {
                        query.append("<_$ColumnWitness.\(name)>")
                        query.append(" = _$ColumnWitness.\(name)(output: \(`default`))")
                    }
                    return query
                }
                .joined(separator: ",\n")

            let selectionAssignment =
                selectedColumns
                .map { c, _ in "all.append(contentsOf: \(c)._allFragments)\n" }
                .joined()

            selectionInitializers.append(
                """
                \(access)init(
                \(selectionInitArguments)
                ) {
                var all: [ISO.`9075`.`2`.Fragment] = []
                \(selectionAssignment)self.all = all
                }
                """
            )
        } else if declaration.is(EnumDeclSyntax.self) {
            for member in declaration.memberBlock.members {
                guard
                    let caseDecl = member.decl.as(EnumCaseDeclSyntax.self),
                    caseDecl.elements.count == 1,
                    let caseElement = caseDecl.elements.first,
                    let parameters = caseElement.parameterClause?.parameters,
                    parameters.count == 1,
                    let parameter = parameters.first
                else { continue }

                let identifier = caseElement.name
                var columnName = ExprSyntax(
                    StringLiteralExprSyntax(content: identifier.text.trimmingBackticks())
                )
                var columnQueryValueType = parameter.type.trimmed.rewritten(selfRewriter)
                var isExplicitColumn = false

                for attribute in caseDecl.attributes {
                    guard
                        let attribute = attribute.as(AttributeSyntax.self),
                        let attributeName = attribute.attributeName.as(IdentifierTypeSyntax.self)?
                            .name.text
                    else { continue }
                    isExplicitColumn =
                        isExplicitColumn || attributeName == "Column"
                    guard
                        isExplicitColumn,
                        case .argumentList(let arguments) = attribute.arguments
                    else { continue }

                    for argument in arguments {
                        switch argument.label {
                        case nil:
                            if !argument.expression.isNonEmptyStringLiteral {
                                expansionFailed = true
                            }
                            columnName = argument.expression

                        case .some(let label) where label.text == "as":
                            guard
                                let memberAccess = argument.expression.as(
                                    MemberAccessExprSyntax.self
                                ),
                                memberAccess.declName.baseName.tokenKind == .keyword(.self),
                                let base = memberAccess.base
                            else {
                                expansionFailed = true
                                continue
                            }

                            columnQueryValueType = TypeSyntax.parsed(base.rewritten(selfRewriter).trimmedDescription)

                        case .some(let label) where label.text == "primaryKey":
                            expansionFailed = true

                        case .some(let label) where label.text == "generated":
                            expansionFailed = true

                        case .some(let label) where label.text == "lazyInitializable":
                            expansionFailed = true

                        case let label?:
                            context.report(
                                .unexpected(label)
                            )
                        }
                    }
                }

                caseAccessors.append(
                    DeclSyntax.parsed(
                        """
                        \(access)\(nonisolated)var _$\(identifier.text.trimmingBackticks()): \(parameter.type.trimmed)? {
                        guard case .\(identifier)(let value) = self else { return nil }
                        return value
                        }
                        """
                    )
                )
                let checkIndex = enumColumnChecks.count / 2
                enumColumnChecks.append(
                    """
                    @\(macrosModuleName)::CaseCheck(\(parameter.type.trimmed).self)
                    static func _caseCheck\(checkIndex)() {}
                    """
                )
                enumColumnChecks.append(
                    """
                    @\(macrosModuleName)::ColumnCheck(\(columnQueryValueType.trimmed).self)
                    static func _columnCheck\(checkIndex)() {}
                    """
                )

                let isRenamedColumn =
                    columnName.as(StringLiteralExprSyntax.self)?.representedLiteralValue
                    != identifier.text.trimmingBackticks()
                codingKeys.append(
                    (identifier: identifier, column: isRenamedColumn ? columnName : nil)
                )
                codableEnumCases.append(
                    (
                        identifier: identifier,
                        label: parameter.firstName?.tokenKind == .wildcard
                            ? nil : parameter.firstName,
                        payloadType: parameter.type.trimmed.rewritten(selfRewriter)
                    )
                )

                selectedColumns.append((identifier, columnQueryValueType))

                let defaultValue = parameter.defaultValue?.value.rewritten(selfRewriter)
                columnsProperties.append(
                    """
                    @\(macrosModuleName)::_ColumnDefinition \
                    \(access)var \(identifier) = \
                    \(moduleName)::_CaseColumn<\
                    QueryValue, \
                    \(columnQueryValueType.trimmedDescription)\
                    >.for(\
                    \(columnName), \
                    keyPath: \\QueryValue._$\(identifier.text.trimmingBackticks())\
                    )
                    """
                )
                columnWidths.append("\(columnQueryValueType)._columnWidth")
                all.append(
                    (
                        identifier, parameter.firstName ?? "_", columnQueryValueType,
                        defaultValue?.trimmed
                    )
                )
                allColumnNames.append(identifier)
                writable.append(identifier)
            }
            for (identifier, firstName, valueType, defaultValue) in all {
                var argument = """
                    \(firstName) \(identifier): some \(moduleName)::SQL.Query.Expression<\(type)>
                    """
                if let defaultValue {
                    argument.append(" = \(type)(output: \(defaultValue))")
                }
                let staticColumns = selectedColumns.map {
                    $0 == identifier ? "\($0)" : "\($1.map(\.description) ?? "")?(output: nil)"
                }
                let staticInitialization =
                    staticColumns
                    .map { "all.append(contentsOf: \($0)._allFragments)\n" }
                    .joined()

                selectionInitializers.append(
                    """
                    \(access)static func \(identifier)(
                    \(firstName) \(identifier): some \(moduleName)::SQL.Query.Expression<\(valueType.map(\.description) ?? "")>
                    ) -> Self {
                    var all: [ISO.`9075`.`2`.Fragment] = []
                    \(staticInitialization)return Self(all: all)
                    }
                    """
                )
            }
        }

        var draft: DeclSyntax?
        if node.attributeName.identifier != "_Draft", primaryKey != nil || draftHasLazyColumn {
            var draftMembers = draftProperties
            if case .keyword(let keyword) = declaration.accessLevelModifier?.name.tokenKind,
                [.public, .package].contains(keyword),
                access != "fileprivate ",
                let initializer = MemberwiseInitializer(access: keyword, properties: draftProperties)
            {
                draftMembers.append(initializer.declaration)
            }
            draft = DeclSyntax.parsed(
                """

                @_Draft(\(type).self)
                \(access)struct Draft: \
                \(moduleName)::SQL.Draft, \(moduleName)::SQL.Query.Partial {
                \(access)typealias SourceTable = \(type)
                \(draftMembers.map(\.description).joined(separator: "\n"))
                }
                """
            )
        }

        let schemaConformances =
            primaryKey != nil
            ? "\(moduleName)::SQL.Definition, \(moduleName)::SQL.Keyed.Definition"
            : "\(moduleName)::SQL.Definition"
        if columnsProperties.isEmpty {
            expansionFailed = true
        }

        guard !expansionFailed else {
            return []
        }

        let typeAliases = [
            DeclSyntax.parsed("\n\(access)typealias QueryValue = Self"),
            DeclSyntax.parsed("\(access)typealias From = Swift.Never"),
        ]

        let primaryKeyTypealias =
            primaryKey.map { "\n\(access)typealias PrimaryKey = \($0.queryValueType.map(\.description) ?? "")" } ?? ""

        let allColumnsAssignment =
            allColumnNames
            .map { "all.append(contentsOf: QueryValue.columns.\($0)._columns)\n" }
            .joined()
        let writableColumnsAssignment =
            writable
            .map {
                "writable.append(contentsOf: QueryValue.columns.\($0)._writableColumns)\n"
            }
            .joined()
        let columnWidth = """
            var columnWidth: Cardinal::Cardinal = 0
            \(columnWidths.map { "columnWidth = columnWidth.add.saturating(\($0))" }.joined(separator: "\n"))
            return columnWidth
            """

        let optimizeNoneWorkaround = """
            @_optimize(none)

            """

        var tableMembers: [DeclSyntax] = []
        let declaresPrimary = declaration.memberBlock.members.contains { member in
            guard let property = member.decl.as(VariableDeclSyntax.self), property.isStatic else { return false }
            return property.bindings.contains {
                $0.pattern.as(IdentifierPatternSyntax.self)?.identifier.text == "primary"
            }
        }
        if node.attributeName.identifier != "_Draft", !declaresPrimary {
            let schemaArgument = schemaName.map { ", schema: \($0)" } ?? ""
            tableMembers.append(
                DeclSyntax.parsed(
                    """
                    \(access)\(nonisolated)static var primary: \(moduleName)::SQL.Primary {
                    \(moduleName)::SQL.Primary(name: \(tableName)\(schemaArgument))
                    }
                    """
                )
            )
        }

        var members =
            [
                columnTypesDecl,
                columnWitnessDecl,
                DeclSyntax.parsed(
                    """
                    \(access)\(nonisolated)struct Definition: \(schemaConformances) {
                    \(access)typealias QueryValue = \(type.trimmed)\(primaryKeyTypealias)
                    \(columnsProperties.joined(separator: "\n"))
                    \(optimizeNoneWorkaround)\(access)static var all: [\(moduleName)::SQL.Column<QueryValue>] {
                    var all: [\(moduleName)::SQL.Column<QueryValue>] = []
                    \(allColumnsAssignment)return all
                    }
                    \(optimizeNoneWorkaround)\(access)static var writable: [\(moduleName)::SQL.Column<QueryValue>] {
                    var writable: [\(moduleName)::SQL.Column<QueryValue>] = []
                    \(writableColumnsAssignment)return writable
                    }
                    \(access)var fragment: ISO.`9075`.`2`.Fragment {
                    "\(selectedColumns.map { c, _ in #"\(self.\#(c))"# }.joined(separator: ", "))"
                    }
                    }
                    """
                ),
                DeclSyntax.parsed(
                    """
                    \(access)\(nonisolated)struct Selection: \(moduleName)::SQL.Selection {
                    \(access)typealias QueryValue = \(type.trimmed)
                    \(access)let all: [ISO.`9075`.`2`.Fragment]
                    \(selectionInitializers.joined(separator: "\n"))
                    }
                    """
                ),
                draft,
            ]
            .compactMap { $0 }
            + typeAliases
            + [
                DeclSyntax.parsed("\(access)\(nonisolated)static var columns: Self.Definition { Self.Definition() }"),
                DeclSyntax.parsed("\(access)\(nonisolated)static var _columnWidth: Cardinal::Cardinal { \(columnWidth) }"),
            ]
            + tableMembers
        members += caseAccessors
        members += Self.codingMembers(
            of: declaration,
            keys: codingKeys,
            cases: codableEnumCases,
            lacking: protocols,
            access: access
        )
        if !enumColumnChecks.isEmpty {
            members.append(
                DeclSyntax.parsed(
                    """
                    private enum _$ColumnChecks {
                    \(enumColumnChecks.joined(separator: "\n"))
                    }
                    """
                )
            )
        }
        return members
    }
}

extension TableMacro: MemberAttributeMacro {
    public static func expansion<
        D: DeclGroupSyntax,
        T: DeclSyntaxProtocol,
        C: MacroExpansionContext
    >(
        of node: AttributeSyntax,
        attachedTo declaration: D,
        providingAttributesFor member: T,
        in context: C
    ) throws -> [AttributeSyntax] {
        if node.attributeName.identifier == "Selection", declaration.hasMacroApplication("Table") {
            return []
        }
        if declaration.is(EnumDeclSyntax.self) {
            return []
        }
        guard
            declaration.is(StructDeclSyntax.self),
            let property = member.as(VariableDeclSyntax.self),
            !property.isStatic,
            !property.isComputed,
            !property.hasMacroApplication("Ephemeral"),
            property.bindings.count == 1,
            let binding = property.bindings.first,
            binding.pattern.is(IdentifierPatternSyntax.self)
        else { return [] }

        var columnAttribute: AttributeSyntax?
        for attribute in property.attributes {
            guard
                let attribute = attribute.as(AttributeSyntax.self),
                let attributeName = attribute.attributeName.as(IdentifierTypeSyntax.self)?.name
                    .text,
                attributeName == "Column"
            else { continue }
            columnAttribute = attribute
            break
        }

        var columnType =
            binding.typeAnnotation?.type.trimmed ?? binding.initializer?.value.literalType
        if let columnAttribute, case .argumentList(let arguments) = columnAttribute.arguments {
            for argument in arguments {
                guard
                    argument.label?.text == "as",
                    let memberAccess = argument.expression.as(MemberAccessExprSyntax.self),
                    memberAccess.declName.baseName.tokenKind == .keyword(.self),
                    let base = memberAccess.base
                else { continue }
                columnType = TypeSyntax.parsed(base.trimmedDescription)
            }
        }

        return if let columnType {
            [AttributeSyntax.parsed("@\(macrosModuleName)::ColumnCheck(\(columnType.trimmed).self)")]
        } else if let initializer = binding.initializer {
            [AttributeSyntax.parsed("@\(macrosModuleName)::ColumnCheck(\(initializer.value.trimmed))")]
        } else {
            []
        }
    }
}

extension TableMacro {
    static func access(
        of declaration: some DeclGroupSyntax,
        in context: some MacroExpansionContext
    ) -> String {
        func isReduced(_ tokenKind: TokenKind?) -> Bool {
            tokenKind == .keyword(.private) || tokenKind == .keyword(.fileprivate)
        }
        let modifier = declaration.accessLevelModifier
        if isReduced(modifier?.name.tokenKind)
            || context.lexicalContext.contains(where: {
                isReduced($0.declGroupAccessLevelModifier?.name.tokenKind)
            })
        {
            return "fileprivate "
        }
        switch modifier?.name.tokenKind {
        case nil, .keyword(.internal):
            return ""

        default:
            return "\(modifier?.name.text ?? "") "
        }
    }
}

private let reservedColumnNames: Set<String> = ["primary", "field", "fragment", "output"]

private func reservedColumnDiagnostic(_ identifier: TokenSyntax, node: Syntax) -> Diagnostic? {
    let name = identifier.text.trimmingBackticks()
    guard reservedColumnNames.contains(name) else { return nil }
    return .error(
        """
        '\(name)' is a member of every table and column; give the column another Swift name \
        and keep its SQL name with @Column("\(name)")
        """,
        at: Syntax(node)
    )
}
