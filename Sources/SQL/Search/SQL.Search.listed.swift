internal import ISO_9075_2

extension SQL.Search {
    static func listed(_ fragments: [ISO.`9075`.`2`.Fragment], by separator: ISO.`9075`.`2`.Fragment = ", ") -> ISO.`9075`.`2`.Fragment {
        var joined: ISO.`9075`.`2`.Fragment = ""
        for (offset, fragment) in fragments.enumerated() {
            joined = offset == 0 ? fragment : "\(joined)\(separator)\(fragment)"
        }
        return joined
    }
}
