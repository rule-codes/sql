public import Cardinal

extension SQL {
    public enum Batch {}
}

extension SQL.Batch {
    public static let maximum: Cardinal = 500
}
