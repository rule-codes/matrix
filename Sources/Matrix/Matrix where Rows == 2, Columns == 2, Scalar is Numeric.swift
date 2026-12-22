extension Matrix where Rows == 2, Columns == 2, Scalar: Numeric {

    @inlinable
    public var determinant: Scalar {
        self[0, 0] * self[1, 1] - self[0, 1] * self[1, 0]
    }
}
