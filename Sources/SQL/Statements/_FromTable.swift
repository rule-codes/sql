public import ISO_9075_2

public struct _FromTable: Sendable {
    let columns: @Sendable () -> ISO.`9075`.`2`.Fragment
    let reference: ISO.`9075`.`2`.Fragment
    let alias: String?
}
