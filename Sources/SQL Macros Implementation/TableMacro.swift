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
            context.diagnose(
                Diagnostic(
                    node: node,
                    message: MacroExpansionWarningMessage(
                        """
                        '@Table' and '@Selection' should not be applied together

                        Apply '@Table' to types representing stored tables, virtual tables, and database views.

                        Apply '@Selection' to types representing multiple columns that can be selected from a \
                        table or query, and types that represent common table expressions.
                        """
                    ),
                    fixIts: [
                        .replace(
                            message: MacroExpansionFixItMessage("Remove '@Selection'"),
                            oldNode: node,
                            newNode: TokenSyntax("")
                        ),
                        .replace(
                            message: MacroExpansionFixItMessage("Remove '@Table'"),
                            oldNode: tableNode,
                            newNode: TokenSyntax("")
                        ),
                    ]
                )
            )
            return []
        }
        guard
            declaration.isTableMacroSupported,
            declaration.declarationName != nil
        else {
            context.diagnose(
                Diagnostic(
                    node: declaration.introducer,
                    message: MacroExpansionErrorMessage(
                        "'@\(attributeName)' can only be applied to struct and enum types"
                    )
                )
            )
            return []
        }

        var all: [TokenSyntax] = []
        var columnsProperties: [DeclSyntax] = []
        var diagnostics: [Diagnostic] = []

        var draftTableType: TypeSyntax?
        var primaryKey:
            (
                identifier: TokenSyntax,
                label: TokenSyntax?,
                queryOutputType: TypeSyntax?,
                queryValueType: TypeSyntax?
            )?
        let selfRewriter = SelfRewriter(
            selfEquivalent: type.as(IdentifierTypeSyntax.self)?.name ?? "QueryValue"
        )
        let hasExplicitPrimaryKey = declaration.hasExplicitPrimaryKey
        if case .argumentList(let arguments) = node.arguments {
            for argumentIndex in arguments.indices {
                let argument = arguments[argumentIndex]
                switch argument.label {
                case nil:
                    if node.attributeName.identifier == "_Draft" {
                        if let base = argument.expression.cast(MemberAccessExprSyntax.self).base {
                            draftTableType = TypeSyntax("\(base.trimmed)")
                        }
                    } else if !argument.expression.isNonEmptyStringLiteral {
                        diagnostics.append(
                            Diagnostic(
                                node: argument.expression,
                                message: MacroExpansionErrorMessage(
                                    "Argument must be a non-empty string literal"
                                )
                            )
                        )
                    }

                case .some(let label) where label.text == "schema":
                    if !argument.expression.isNonEmptyStringLiteral {
                        diagnostics.append(
                            Diagnostic(
                                node: argument.expression,
                                message: MacroExpansionErrorMessage(
                                    "Argument must be a non-empty string literal"
                                )
                            )
                        )
                    }

                case let argument?:
                    diagnostics.append(
                        Diagnostic(node: argument, message: MacroExpansionErrorMessage("Unexpected argument: \(argument)"))
                    )
                }
            }
        }

        let access = Self.access(of: declaration, in: context)

        var initDecoder: DeclSyntax?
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
                        Diagnostic(
                            node: property,
                            message: MacroExpansionErrorMessage(
                                """
                                Table property must contain a single value representing one or more columns
                                """
                            )
                        )
                    )
                    continue
                }
                if let reserved = reservedColumnDiagnostic(identifier, node: Syntax(property)) {
                    diagnostics.append(reserved)
                    continue
                }

                var columnName = ExprSyntax(
                    StringLiteralExprSyntax(content: identifier.text.trimmingBackticks())
                )
                var columnQueryValueType =
                    (binding.typeAnnotation?.type.trimmed
                    ?? binding.initializer?.value.literalType)
                    .map { $0.rewritten(selfRewriter) }
                var columnQueryOutputType = columnQueryValueType
                var isPrimaryKey =
                    !hasExplicitPrimaryKey && primaryKey == nil && identifier.text == "id"
                var isEphemeral = false
                var isExplicitColumn = false
                var isGenerated = false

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

                    for argumentIndex in arguments.indices {
                        let argument = arguments[argumentIndex]

                        switch argument.label {
                        case nil:
                            if !argument.expression.isNonEmptyStringLiteral {
                                diagnostics.append(
                                    Diagnostic(
                                        node: argument.expression,
                                        message: MacroExpansionErrorMessage(
                                            "Argument must be a non-empty string literal"
                                        )
                                    )
                                )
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
                                diagnostics.append(
                                    Diagnostic(
                                        node: argument.expression,
                                        message: MacroExpansionErrorMessage(
                                            "Argument 'as' must be a type literal"
                                        )
                                    )
                                )
                                continue
                            }

                            columnQueryValueType =
                                "\(raw: base.rewritten(selfRewriter).trimmedDescription)"
                            columnQueryOutputType = "\(columnQueryValueType).QueryOutput"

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
                                var newArguments = arguments
                                newArguments.remove(at: argumentIndex)
                                diagnostics.append(
                                    Diagnostic(
                                        node: label,
                                        message: MacroExpansionErrorMessage(
                                            """
                                            '@Table' only supports a single primary key field; use '@Selection' to \
                                            define a type representing a composite primary key
                                            """
                                        ),
                                        notes: [
                                            Note(
                                                node: Syntax(originalLabel),
                                                position: originalLabel.position,
                                                message: MacroExpansionNoteMessage(
                                                    "Primary key already applied to '\(primaryKey.identifier)'"
                                                )
                                            )
                                        ],
                                        fixIt: .replace(
                                            message: MacroExpansionFixItMessage(
                                                "Remove 'primaryKey: true'"
                                            ),
                                            oldNode: attribute,
                                            newNode: attribute.with(
                                                \.arguments,
                                                .argumentList(newArguments)
                                            )
                                        )
                                    )
                                )
                            }
                            isPrimaryKey = true
                            primaryKey = (
                                identifier: identifier,
                                label: label,
                                queryOutputType: columnQueryOutputType,
                                queryValueType: columnQueryValueType
                            )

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
                                    Diagnostic(
                                        node: property.bindingSpecifier,
                                        message: MacroExpansionErrorMessage(
                                            "Generated column property must be declared with a 'let'"
                                        ),
                                        fixIt: .replace(
                                            message: MacroExpansionFixItMessage(
                                                "Replace 'var' with 'let'"
                                            ),
                                            oldNode: Syntax(property.bindingSpecifier),
                                            newNode: Syntax(
                                                property.bindingSpecifier.with(
                                                    \.tokenKind,
                                                    .keyword(.let)
                                                )
                                            )
                                        )
                                    )
                                )
                                continue
                            }
                            isGenerated = true

                        case .some(let label) where label.text == "lazyInitializable":
                            guard
                                draftTableType == nil,
                                binding.typeAnnotation?.type.isOptionalType == true
                            else { break }
                            var newAttribute = attribute
                            var newArguments = arguments
                            newArguments.remove(at: argumentIndex)
                            if newArguments.isEmpty {
                                newAttribute.leftParen = nil
                                newAttribute.arguments = nil
                                newAttribute.rightParen = nil
                            } else {
                                newArguments[newArguments.index(before: newArguments.endIndex)]
                                    .trailingComma = nil
                                newAttribute.arguments = .argumentList(newArguments)
                            }
                            context.diagnose(
                                Diagnostic(
                                    node: argument,
                                    message: MacroExpansionWarningMessage(
                                        """
                                        Argument 'lazyInitializable' has no effect on optional column \
                                        '\(identifier.text)'
                                        """
                                    ),
                                    fixIt: .replace(
                                        message: MacroExpansionFixItMessage(
                                            "Remove 'lazyInitializable'"
                                        ),
                                        oldNode: Syntax(attribute),
                                        newNode: Syntax(newAttribute)
                                    )
                                )
                            )

                        case let argument?:
                            diagnostics.append(
                                Diagnostic(node: argument, message: MacroExpansionErrorMessage("Unexpected argument: \(argument)"))
                            )
                        }
                    }
                }
                guard !isEphemeral
                else { continue }

                if isPrimaryKey, primaryKey?.identifier.text != identifier.text {
                    primaryKey = (
                        identifier: identifier,
                        label: nil,
                        queryOutputType: columnQueryOutputType,
                        queryValueType: columnQueryValueType
                    )
                }

                let defaultValue =
                    binding.initializer?.value.rewritten(selfRewriter)
                    ?? (columnQueryValueType?.isOptionalType == true
                        ? ExprSyntax(NilLiteralExprSyntax()) : nil)
                let tableColumnType = isGenerated ? "SQL.Columns.Generated" : "_TableColumn"
                let tableColumnInitializer = isGenerated ? "" : ".for"
                let defaultParameter =
                    defaultValue.map { ", default: \($0.trimmedDescription)" } ?? ""
                func appendColumnProperty(primaryKey: Bool = false) {
                    columnsProperties.append(
                        """
                        @\(macrosModuleName)::\(raw: primaryKey ? "_PrimaryKeyDefault" : "_ColumnDefinition") \
                        \(raw: access)var \(primaryKey ? "primaryKey" : identifier) = \
                        \(moduleName)::\(raw: tableColumnType)<\
                        QueryValue, \
                        \(raw: columnQueryValueType?.trimmedDescription ?? "_")\
                        >\(raw: tableColumnInitializer)(\
                        \(columnName), \
                        keyPath: \\QueryValue.\(identifier)\
                        \(raw: defaultParameter)\
                        )
                        """
                    )
                }
                appendColumnProperty()
                if isPrimaryKey {
                    appendColumnProperty(primaryKey: true)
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
                    if binding.initializer != nil {
                        decodings.append(
                            """
                            let \(identifier) = try decoder.decode(\(decodeArgument))
                            """
                        )
                    } else {
                        decodings.append(
                            """
                            let \(identifier) = try decoder.decode(\(decodeArgument))
                            """
                        )
                    }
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

                \(raw: access)\(nonisolated)\
                init(decoder: inout some \(moduleName)::SQL.Query.Decoder & ~Swift.Escapable) throws(\(moduleName)::SQL.Query.Decoding.Error) {
                \(raw: (decodings + decodingUnwrappings + decodingAssignments).joined(separator: "\n"))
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
                        Diagnostic(
                            node: caseDecl,
                            message: MacroExpansionErrorMessage(
                                """
                                Table case must contain a single associated value representing one or more \
                                columns
                                """
                            )
                        )
                    )
                    continue
                }

                let identifier = caseElement.name
                if let reserved = reservedColumnDiagnostic(identifier, node: Syntax(caseElement)) {
                    diagnostics.append(reserved)
                    continue
                }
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
                    guard
                        attributeName != "Ephemeral"
                    else {
                        diagnostics.append(
                            Diagnostic(
                                node: attribute,
                                message: MacroExpansionErrorMessage(
                                    "Table case cannot be ephemeral"
                                ),
                                fixIt: .replace(
                                    message: MacroExpansionFixItMessage("Remove '@Ephemeral'"),
                                    oldNode: attribute,
                                    newNode: TokenSyntax("")
                                )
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

                    for argumentIndex in arguments.indices {
                        let argument = arguments[argumentIndex]

                        switch argument.label {
                        case nil:
                            if !argument.expression.isNonEmptyStringLiteral {
                                diagnostics.append(
                                    Diagnostic(
                                        node: argument.expression,
                                        message: MacroExpansionErrorMessage(
                                            "Argument must be a non-empty string literal"
                                        )
                                    )
                                )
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
                                diagnostics.append(
                                    Diagnostic(
                                        node: argument.expression,
                                        message: MacroExpansionErrorMessage(
                                            "Argument 'as' must be a type literal"
                                        )
                                    )
                                )
                                continue
                            }

                            columnQueryValueType =
                                "\(raw: base.rewritten(selfRewriter).trimmedDescription)"

                        case .some(let label) where label.text == "primaryKey":
                            diagnostics.append(
                                Diagnostic(
                                    node: argument.expression,
                                    message: MacroExpansionErrorMessage(
                                        "Argument 'primaryKey' is not supported on enum table columns"
                                    )
                                )
                            )
                            continue

                        case .some(let label) where label.text == "generated":
                            diagnostics.append(
                                Diagnostic(
                                    node: argument.expression,
                                    message: MacroExpansionErrorMessage(
                                        "Argument 'generated' is not supported on enum table columns"
                                    )
                                )
                            )
                            continue

                        case .some(let label) where label.text == "lazyInitializable":
                            diagnostics.append(
                                Diagnostic(
                                    node: argument.expression,
                                    message: MacroExpansionErrorMessage(
                                        "Argument 'lazyInitializable' is not supported on enum table columns"
                                    )
                                )
                            )
                            continue

                        case let argument?:
                            diagnostics.append(
                                Diagnostic(node: argument, message: MacroExpansionErrorMessage("Unexpected argument: \(argument)"))
                            )
                        }
                    }
                }

                let defaultValue = parameter.defaultValue?.value.rewritten(selfRewriter)
                let defaultParameter =
                    defaultValue.map { ", default: \($0.trimmedDescription)" } ?? ""
                func appendColumnProperty(primaryKey: Bool = false) {
                    columnsProperties.append(
                        """
                        @\(macrosModuleName)::_ColumnDefinition \
                        \(raw: access)var \(primaryKey ? "primaryKey" : identifier) = \
                        \(moduleName)::_CaseColumn<\
                        QueryValue, \
                        \(raw: columnQueryValueType.trimmedDescription)\
                        >.for(\
                        \(columnName), \
                        keyPath: \\QueryValue._$\(raw: identifier.text.trimmingBackticks())\
                        \(raw: defaultParameter)\
                        )
                        """
                    )
                }
                appendColumnProperty()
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

                \(raw: access)\(nonisolated)init(decoder: inout some \(moduleName)::SQL.Query.Decoder & ~Swift.Escapable) throws(\(moduleName)::SQL.Query.Decoding.Error) {
                \(raw: decodings.joined(separator: "\n"))
                \(raw: decodingAssignments.joined(separator: " else ")) else {
                throw \(moduleName)::SQL.Query.Decoding.Error.missingRequiredColumn
                }
                }
                """
        }

        var initFromOther: DeclSyntax?
        if draftTableType != nil {
            initFromOther = """

                \(raw: access)\(nonisolated)init(_ other: SourceTable) {
                \(all.map { "self.\($0) = other.\($0)" as ExprSyntax }, separator: "\n")
                }
                """
        }

        var conformances: [TypeSyntax] = []
        var protocolNames: [TokenSyntax] =
            draftTableType != nil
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
                if !(inherited.contains(type.text) || inherited.contains("\(moduleName)::\(type)")) {
                    conformances.append("\(moduleName)::\(type)")
                }
            }
        } else {
            conformances = protocolNames.map { "\(moduleName)::\($0)" }
        }

        if columnsProperties.isEmpty {
            diagnostics.append(
                Diagnostic(
                    node: node,
                    message: MacroExpansionErrorMessage(
                        declaration.is(EnumDeclSyntax.self)
                            ? """
                            '@\(attributeName)' requires at least one case to be defined on '\(type)'
                            """
                            : """
                            '@\(attributeName)' requires at least one stored column property to be defined \
                            on '\(type)'
                            """
                    )
                )
            )
        }

        guard diagnostics.isEmpty else {
            diagnostics.forEach(context.diagnose)
            return []
        }

        if draftTableType == nil {
            conformances.append("\(moduleName)::SQL.Query.Partial")
            conformances.append("\(moduleName)::_SelectSource")
        }

        var extensionMembers: [DeclSyntax] = []
        if let initDecoder {
            extensionMembers.append(initDecoder)
        }
        if let initFromOther {
            extensionMembers.append(initFromOther)
        }

        return [
            DeclSyntax(
                """
                \(declaration.attributes.availability)\(nonisolated)extension \(type)\
                \(conformances.isEmpty ? "" : ": \(conformances, separator: ", ")") {
                \(raw: extensionMembers.map(\.trimmedDescription).joined(separator: "\n"))
                }
                """
            )
            .cast(ExtensionDeclSyntax.self)
        ] as [ExtensionDeclSyntax]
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
        var codingKeys: [(identifier: TokenSyntax, rawValue: ExprSyntax?)] = []
        var codableEnumCases: [(identifier: TokenSyntax, label: TokenSyntax?, payloadType: TypeSyntax)] = []
        var enumColumnChecks: [DeclSyntax] = []
        var caseAccessors: [DeclSyntax] = []
        var writable: [TokenSyntax] = []
        var selectedColumns: [(name: TokenSyntax, type: TypeSyntax?)] = []
        var columnsProperties: [DeclSyntax] = []
        var columnWidths: [ExprSyntax] = []
        var expansionFailed = false

        var draftProperties: [DeclSyntax] = []
        var draftHasLazyColumn = false
        var primaryKey:
            (
                identifier: TokenSyntax,
                label: TokenSyntax?,
                queryOutputType: TypeSyntax?,
                queryValueType: TypeSyntax?
            )?
        let selfRewriter = SelfRewriter(selfEquivalent: type.name)
        var selectionInitializers: [DeclSyntax] = []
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
                var columnQueryOutputType = columnQueryValueType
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

                    for argumentIndex in arguments.indices {
                        let argument = arguments[argumentIndex]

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

                            columnQueryValueType =
                                "\(raw: base.rewritten(selfRewriter).trimmedDescription)"
                            columnQueryOutputType = "\(columnQueryValueType).QueryOutput"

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
                                var newArguments = arguments
                                newArguments.remove(at: argumentIndex)
                                expansionFailed = true
                            }
                            primaryKey = (
                                identifier: identifier,
                                label: label,
                                queryOutputType: columnQueryOutputType,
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

                        case let argument?:
                            context.diagnose(
                                Diagnostic(node: argument, message: MacroExpansionErrorMessage("Unexpected argument: \(argument)"))
                            )
                        }
                    }
                }
                let isRenamedColumn =
                    !isEphemeral
                    && columnName.as(StringLiteralExprSyntax.self)?.representedLiteralValue
                        != identifier.text.trimmingBackticks()
                codingKeys.append(
                    (identifier: identifier, rawValue: isRenamedColumn ? columnName : nil)
                )

                guard !isEphemeral
                else { continue }

                if isPrimaryKey {
                    primaryKey = (
                        identifier: identifier,
                        label: nil,
                        queryOutputType: columnQueryOutputType,
                        queryValueType: columnQueryValueType
                    )
                }

                selectedColumns.append((identifier, columnQueryValueType))
                columnWidths.append(
                    columnQueryValueType.map {
                        "\($0.asDesugaredOptionalType())._columnWidth" as ExprSyntax
                    }
                        ?? "\(moduleName)::_columnWidth(\\Self.\(identifier))"
                )

                let defaultValue =
                    binding.initializer?.value.rewritten(selfRewriter)
                    ?? (columnQueryValueType?.isOptionalType == true
                        ? ExprSyntax(NilLiteralExprSyntax()) : nil)
                let tableColumnType = isGenerated ? "SQL.Columns.Generated" : "_TableColumn"
                let tableColumnInitializer = isGenerated ? "" : ".for"
                let defaultParameter =
                    defaultValue.map { ", default: \($0.trimmedDescription)" } ?? ""
                func appendColumnProperty(primaryKey: Bool = false) {
                    columnsProperties.append(
                        """
                        @\(macrosModuleName)::\(raw: primaryKey ? "_PrimaryKeyDefault" : "_ColumnDefinition") \
                        \(raw: access)var \(primaryKey ? "primaryKey" : identifier) = \
                        \(moduleName)::\(raw: tableColumnType)<\
                        QueryValue, \
                        \(raw: columnQueryValueType?.trimmedDescription ?? "_")\
                        >\(raw: tableColumnInitializer)(\
                        \(columnName), \
                        keyPath: \\QueryValue.\(identifier)\
                        \(raw: defaultParameter)\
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
                        var property = property
                        for attributeIndex in property.attributes.indices {
                            guard
                                var attribute = property.attributes[attributeIndex].as(
                                    AttributeSyntax.self
                                )?
                                .trimmed,
                                let attributeName = attribute.attributeName.as(
                                    IdentifierTypeSyntax.self
                                )?.name
                                    .text,
                                attributeName == "Column"
                            else { continue }
                            var hasPrimaryKeyArgument = false
                            var arguments: LabeledExprListSyntax = []
                            if case .argumentList(let list) = attribute.arguments {
                                arguments = list
                            }
                            for argumentIndex in arguments.indices {
                                var argument = arguments[argumentIndex]
                                defer { arguments[argumentIndex] = argument }
                                switch argument.label?.text {
                                case "as":
                                    if var expression = argument.expression.as(
                                        MemberAccessExprSyntax.self
                                    ) {
                                        expression.base = "Optional<\(expression.base)>"
                                        argument.expression = ExprSyntax(expression)
                                    }

                                case "primaryKey":
                                    hasPrimaryKeyArgument = true
                                    argument.expression = ExprSyntax(
                                        BooleanLiteralExprSyntax(false)
                                    )

                                default:
                                    break
                                }
                            }
                            if !hasPrimaryKeyArgument {
                                if !arguments.isEmpty {
                                    arguments[arguments.index(before: arguments.endIndex)]
                                        .trailingComma =
                                        .commaToken(
                                            trailingTrivia: .space
                                        )
                                }
                                arguments.append(
                                    LabeledExprSyntax(
                                        label: "primaryKey",
                                        expression: BooleanLiteralExprSyntax(false)
                                    )
                                )
                            }
                            if !arguments.isEmpty {
                                attribute.leftParen = TokenSyntax.leftParenToken()
                                attribute.arguments = .argumentList(arguments)
                                attribute.rightParen = TokenSyntax.rightParenToken()
                                property.attributes[attributeIndex] = .attribute(attribute)
                            }
                        }
                        property = property.trimmed
                        var binding = binding
                        if let type = binding.typeAnnotation?.type.asOptionalType() {
                            binding.typeAnnotation?.type = type
                        } else if let value = binding.initializer?.value {
                            binding.initializer?.value = "Optional(\(value.trimmed))"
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
                        var property = property
                        for attributeIndex in property.attributes.indices {
                            guard
                                var attribute = property.attributes[attributeIndex].as(
                                    AttributeSyntax.self
                                )?
                                .trimmed,
                                let attributeName = attribute.attributeName.as(
                                    IdentifierTypeSyntax.self
                                )?.name
                                    .text,
                                attributeName == "Column"
                            else { continue }
                            if case .argumentList(var arguments) = attribute.arguments {
                                for argumentIndex in arguments.indices {
                                    var argument = arguments[argumentIndex]
                                    defer { arguments[argumentIndex] = argument }
                                    if argument.label?.text == "as",
                                        var expression = argument.expression.as(
                                            MemberAccessExprSyntax.self
                                        )
                                    {
                                        expression.base = "Optional<\(expression.base)>"
                                        argument.expression = ExprSyntax(expression)
                                    }
                                }
                                attribute.arguments = .argumentList(arguments)
                            }
                            property.attributes[attributeIndex] = .attribute(
                                attribute.with(\.trailingTrivia, .space)
                            )
                        }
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
                columnTypesDecl = """
                    \(raw: access)protocol _$ColumnTypes {
                    \(raw: requirements.joined(separator: "\n"))
                    }
                    """
                columnWitnessDecl = """
                    \(raw: access)\(nonisolated)enum _$ColumnWitness: _$ColumnTypes {
                    \(raw: witnesses.joined(separator: "\n"))
                    }
                    """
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
                \(raw: access)init(
                \(raw: selectionInitArguments)
                ) {
                var all: [ISO.`9075`.Fragment] = []
                \(raw: selectionAssignment)self.all = all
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

                    for argumentIndex in arguments.indices {
                        let argument = arguments[argumentIndex]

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

                            columnQueryValueType =
                                "\(raw: base.rewritten(selfRewriter).trimmedDescription)"

                        case .some(let label) where label.text == "primaryKey":
                            expansionFailed = true

                        case .some(let label) where label.text == "generated":
                            expansionFailed = true

                        case .some(let label) where label.text == "lazyInitializable":
                            expansionFailed = true

                        case let argument?:
                            context.diagnose(
                                Diagnostic(node: argument, message: MacroExpansionErrorMessage("Unexpected argument: \(argument)"))
                            )
                        }
                    }
                }

                caseAccessors.append(
                    """
                    \(raw: access)\(nonisolated)var _$\(raw: identifier.text.trimmingBackticks()): \(parameter.type.trimmed)? {
                    guard case .\(identifier)(let value) = self else { return nil }
                    return value
                    }
                    """
                )
                let checkIndex = enumColumnChecks.count / 2
                enumColumnChecks.append(
                    """
                    @\(macrosModuleName)::CaseCheck(\(parameter.type.trimmed).self)
                    static func _caseCheck\(raw: checkIndex)() {}
                    """
                )
                enumColumnChecks.append(
                    """
                    @\(macrosModuleName)::ColumnCheck(\(columnQueryValueType.trimmed).self)
                    static func _columnCheck\(raw: checkIndex)() {}
                    """
                )

                let isRenamedColumn =
                    columnName.as(StringLiteralExprSyntax.self)?.representedLiteralValue
                    != identifier.text.trimmingBackticks()
                codingKeys.append(
                    (identifier: identifier, rawValue: isRenamedColumn ? columnName : nil)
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
                let defaultParameter =
                    defaultValue.map { ", default: \($0.trimmedDescription)" } ?? ""
                func appendColumnProperty(primaryKey: Bool = false) {
                    columnsProperties.append(
                        """
                        @\(macrosModuleName)::_ColumnDefinition \
                        \(raw: access)var \(primaryKey ? "primaryKey" : identifier) = \
                        \(moduleName)::_CaseColumn<\
                        QueryValue, \
                        \(raw: columnQueryValueType.trimmedDescription)\
                        >.for(\
                        \(columnName), \
                        keyPath: \\QueryValue._$\(raw: identifier.text.trimmingBackticks())\
                        \(raw: defaultParameter)\
                        )
                        """
                    )
                }
                appendColumnProperty()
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
                    $0 == identifier ? "\($0)" : "\($1)?(output: nil)" as ExprSyntax
                }
                let staticInitialization =
                    staticColumns
                    .map { "all.append(contentsOf: \($0)._allFragments)\n" }
                    .joined()

                selectionInitializers.append(
                    """
                    \(raw: access)static func \(identifier)(
                    \(firstName) \(identifier): some \(moduleName)::SQL.Query.Expression<\(valueType)>
                    ) -> Self {
                    var all: [ISO.`9075`.Fragment] = []
                    \(raw: staticInitialization)return Self(all: all)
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
            draft = """

                @_Draft(\(type).self)
                \(raw: access)struct Draft: \
                \(moduleName)::SQL.Draft, \(moduleName)::SQL.Query.Partial {
                \(raw: access)typealias SourceTable = \(type)
                \(draftMembers, separator: "\n")
                }
                """
        }

        var conformances: [TypeSyntax] = []
        let protocolNames: [TokenSyntax] =
            primaryKey != nil
            ? ["SQL.Table", "SQL.Keyed.Table"]
            : ["SQL.Table"]
        let schemaConformances: [ExprSyntax] =
            primaryKey != nil
            ? ["\(moduleName)::SQL.Definition", "\(moduleName)::SQL.Keyed.Definition"]
            : ["\(moduleName)::SQL.Definition"]
        if let inheritanceClause = declaration.inheritanceClause {
            let inherited = Set(inheritanceClause.inheritedTypes.map(\.type.trimmedDescription))
            for type in protocolNames {
                if !(inherited.contains(type.text) || inherited.contains("\(moduleName)::\(type)")) {
                    conformances.append("\(moduleName)::\(type)")
                }
            }
        } else {
            conformances = protocolNames.map { "\(moduleName)::\($0)" }
        }

        if columnsProperties.isEmpty {
            expansionFailed = true
        }

        guard !expansionFailed else {
            return []
        }

        var typeAliases: [DeclSyntax] = []
        conformances.append("\(moduleName)::SQL.Query.Partial")
        typeAliases.append(contentsOf: [
            """

            \(raw: access)typealias QueryValue = Self
            """,
            """
            \(raw: access)typealias From = Swift.Never
            """,
        ])

        let primaryKeyTypealias: DeclSyntax? = primaryKey.map {
            """

            \(raw: access)typealias PrimaryKey = \($0.queryValueType)
            """
        }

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
            columnWidth += \(columnWidths.map(\.description).joined(separator: "\ncolumnWidth += "))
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
            let schemaArgument: ExprSyntax = schemaName.map { ", schema: \($0)" } ?? ""
            tableMembers.append(
                """
                \(raw: access)\(nonisolated)static var primary: \(moduleName)::SQL.Primary {
                \(moduleName)::SQL.Primary(name: \(tableName)\(schemaArgument))
                }
                """
            )
        }

        var members =
            [
                columnTypesDecl,
                columnWitnessDecl,
                """
                \(raw: access)\(nonisolated)struct Definition: \(schemaConformances, separator: ", ") {
                \(raw: access)typealias QueryValue = \(type.trimmed)\(primaryKeyTypealias)
                \(columnsProperties, separator: "\n")
                \(raw: optimizeNoneWorkaround)\(raw: access)static var all: [\(moduleName)::SQL.Column<QueryValue>] {
                var all: [\(moduleName)::SQL.Column<QueryValue>] = []
                \(raw: allColumnsAssignment)return all
                }
                \(raw: optimizeNoneWorkaround)\(raw: access)static var writable: [\(moduleName)::SQL.Column<QueryValue>] {
                var writable: [\(moduleName)::SQL.Column<QueryValue>] = []
                \(raw: writableColumnsAssignment)return writable
                }
                \(raw: access)var fragment: ISO.`9075`.Fragment {
                "\(raw: selectedColumns.map { c, _ in #"\(self.\#(c))"# }.joined(separator: ", "))"
                }
                }
                """,
                """
                \(raw: access)\(nonisolated)struct Selection: \(moduleName)::SQL.Selection {
                \(raw: access)typealias QueryValue = \(type.trimmed)
                \(raw: access)let all: [ISO.`9075`.Fragment]
                \(selectionInitializers, separator: "\n")
                }
                """,
                draft,
            ]
            .compactMap { $0 }
            + typeAliases
            + [
                "\(raw: access)\(nonisolated)static var columns: Self.Definition { Self.Definition() }",
                "\(raw: access)\(nonisolated)static var _columnWidth: Cardinal::Cardinal { \(raw: columnWidth) }",
            ]
            + tableMembers
        members += caseAccessors
        if !enumColumnChecks.isEmpty {
            members.append(
                """
                private enum _$ColumnChecks {
                \(enumColumnChecks, separator: "\n")
                }
                """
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
                columnType = "\(raw: base.trimmedDescription)"
            }
        }

        return if let columnType {
            ["@\(macrosModuleName)::ColumnCheck(\(columnType.trimmed).self)"]
        } else if let initializer = binding.initializer {
            ["@\(macrosModuleName)::ColumnCheck(\(initializer.value.trimmed))"]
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
    return Diagnostic(
        node: node,
        message: MacroExpansionErrorMessage(
            """
            '\(name)' is a member of every table and column; give the column another Swift name \
            and keep its SQL name with @Column("\(name)")
            """
        )
    )
}
