public import Vector

extension Matrix where Rows == Columns, Scalar: FloatingPoint {

    @inlinable
    public func triangular(adding row: Vector<Columns, Scalar>) -> Self {
        var result = self
        var rest = row
        for pivot in (0..<Columns) where rest.components[pivot] != .zero {
            let (kept, added) = (result.rows[pivot][pivot], rest.components[pivot])
            let length = Vector([kept, added]).length
            let (cosine, sine) = (kept / length, added / length)
            for column in (0..<Columns) where column >= pivot {
                let (above, below) = (result.rows[pivot][column], rest.components[column])
                result.rows[pivot][column] = cosine * above + sine * below
                rest.components[column] = cosine * below - sine * above
            }
        }
        return result
    }
}
