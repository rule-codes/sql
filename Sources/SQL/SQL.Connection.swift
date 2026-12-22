public import ISO_9075_Call_Level_Interface

extension SQL {
    public typealias Connection = ISO.`9075`.Connection & ~Copyable & ~Escapable
}
