import SwiftSyntax

extension VariableDeclSyntax {
    func hasMacroApplication(_ name: String) -> Bool {
        attributes.contains { $0.as(AttributeSyntax.self)?.isApplication(of: name) == true }
    }

    var isComputed: Bool {
        for binding in bindings {
            switch binding.accessorBlock?.accessors {
            case .getter:
                return true

            case .accessors(let accessors):
                for accessor in accessors {
                    if accessor.accessorSpecifier.tokenKind == .keyword(.get) {
                        return true
                    }
                }

            default:
                continue
            }
        }
        return false
    }

    var isStatic: Bool {
        modifiers.contains { modifier in
            modifier.name.tokenKind == .keyword(.static)
        }
    }

    func removingAccessors() -> Self {
        var variable = self
        variable.bindings = PatternBindingListSyntax(
            variable.bindings.map {
                var binding = $0
                binding.accessorBlock = nil
                return binding
            }
        )
        return variable
    }
}
