extension Duration {
    func saturating(adding other: Duration) -> Duration {
        let sum = attoseconds.addingReportingOverflow(other.attoseconds)
        guard sum.overflow else { return Duration(attoseconds: sum.partialValue) }
        return Duration(attoseconds: other < .zero ? .min : .max)
    }
}
