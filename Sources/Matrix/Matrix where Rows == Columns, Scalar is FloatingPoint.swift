public import Vector

extension Matrix where Rows == Columns, Scalar: FloatingPoint {

    @inlinable
    public func triangular(adding row: Vector<Columns, Scalar>) -> Self {
        var result = self
        var rest = row
        for pivot in rest.components.indices where rest.components[pivot] != .zero {
            let (kept, added) = (result.entry(pivot, pivot), rest.components[pivot])
            let length = Vector([kept, added]).length
            let (cosine, sine) = (kept / length, added / length)
            for column in rest.components.indices where column >= pivot {
                let (above, below) = (result.entry(pivot, column), rest.components[column])
                result.put(cosine * above + sine * below, pivot, column)
                rest.components[column] = cosine * below - sine * above
            }
        }
        return result
    }
}
