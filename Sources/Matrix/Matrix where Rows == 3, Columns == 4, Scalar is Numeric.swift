extension Matrix where Rows == 3, Columns == 4, Scalar: Numeric {

    @inlinable
    public init?(_ matrix: Matrix<4, 4, Scalar>) {
        guard matrix[3, 0] == .zero, matrix[3, 1] == .zero, matrix[3, 2] == .zero, matrix[3, 3] == 1 else { return nil }
        self.init(rows: [matrix.rows[0], matrix.rows[1], matrix.rows[2]])
    }

    @inlinable
    public var linear: Matrix<3, 3, Scalar> {
        Matrix<3, 3, Scalar>(rows: InlineArray { row in InlineArray { column in entry(row, column) } })
    }

    @inlinable
    public var translation: Vector<3, Scalar> {
        Vector([self[0, 3], self[1, 3], self[2, 3]])
    }
}
