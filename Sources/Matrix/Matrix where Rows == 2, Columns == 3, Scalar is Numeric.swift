extension Matrix where Rows == 2, Columns == 3, Scalar: Numeric {

    @inlinable
    public init(linear: Matrix<2, 2, Scalar>, translation: Vector<2, Scalar> = .zero) {
        self.init(
            rows: [
                [linear[0, 0], linear[0, 1], translation[0]],
                [linear[1, 0], linear[1, 1], translation[1]],
            ]
        )
    }

    @inlinable
    public init?(_ matrix: Matrix<3, 3, Scalar>) {
        guard matrix[2, 0] == .zero, matrix[2, 1] == .zero, matrix[2, 2] == 1 else { return nil }
        self.init(rows: [matrix.rows[0], matrix.rows[1]])
    }

    @inlinable
    public var linear: Matrix<2, 2, Scalar> {
        Matrix<2, 2, Scalar>(rows: [[self[0, 0], self[0, 1]], [self[1, 0], self[1, 1]]])
    }

    @inlinable
    public var translation: Vector<2, Scalar> {
        Vector([self[0, 2], self[1, 2]])
    }

    @inlinable
    public static var identity: Self {
        Self(linear: .identity)
    }

    @inlinable
    public static func translation(_ offset: Vector<2, Scalar>) -> Self {
        Self(linear: .identity, translation: offset)
    }
}
