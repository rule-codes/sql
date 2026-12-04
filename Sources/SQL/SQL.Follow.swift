/// Reads that follow a database: they run again after each write and yield what changed.
extension SQL {
    public enum Follow {}
}
