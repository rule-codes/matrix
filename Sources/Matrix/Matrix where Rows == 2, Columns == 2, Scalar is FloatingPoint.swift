extension Matrix where Rows == 2, Columns == 2, Scalar: FloatingPoint {

    @inlinable
    public var determinant: Scalar {
        self[0, 0] * self[1, 1] - self[0, 1] * self[1, 0]
    }

    @inlinable
    public func inverted() throws(Error) -> Self {
        try inverted { matrix in
            (
                adjugate: Self(rows: [[matrix[1, 1], -matrix[0, 1]], [-matrix[1, 0], matrix[0, 0]]]),
                determinant: matrix.determinant,
                size: (matrix[0, 0] * matrix[1, 1]).magnitude + (matrix[0, 1] * matrix[1, 0]).magnitude
            )
        }
    }
}
