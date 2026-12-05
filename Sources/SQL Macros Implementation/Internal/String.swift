import SwiftSyntax
import SwiftSyntaxBuilder

extension String {
    var lowercasingLeadingUppercase: String {
        let leading = prefix(while: \.isUppercase).count
        let count = leading > 1 && leading < self.count ? leading - 1 : leading
        return prefix(count).lowercased() + dropFirst(count)
    }
}

extension String {
    func trimmingBackticks() -> String {
        var result = self[...]
        if result.first == "`" && result.dropFirst().last == "`" {
            result = result.dropFirst().dropLast()
        }
        return String(result)
    }

    func qualified() -> String {
        "\(moduleName)::\(self)"
    }
}
