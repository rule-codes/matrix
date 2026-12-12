extension Matrix where Rows == 3, Columns == 3, Scalar: FloatingPoint {

    @inlinable
    public init(_ affine: Matrix<2, 3, Scalar>) {
        self.init(
            rows: [
                [affine[0, 0], affine[0, 1], affine[0, 2]],
                [affine[1, 0], affine[1, 1], affine[1, 2]],
                [.zero, .zero, 1],
            ]
        )
    }

    @inlinable
    public var determinant: Scalar {
        self[0, 0] * (self[1, 1] * self[2, 2] - self[1, 2] * self[2, 1])
            - self[0, 1] * (self[1, 0] * self[2, 2] - self[1, 2] * self[2, 0])
            + self[0, 2] * (self[1, 0] * self[2, 1] - self[1, 1] * self[2, 0])
    }

    @inlinable
    public func inverted() throws(Error) -> Self {
        let determinant = self.determinant
        guard determinant != 0 else { throw .singular }
        func minor(_ row: Int, _ column: Int) -> Scalar {
            let (top, bottom) = (row == 0 ? 1 : 0, row == 2 ? 1 : 2)
            let (left, right) = (column == 0 ? 1 : 0, column == 2 ? 1 : 2)
            return self.rows[top][left] * self.rows[bottom][right] - self.rows[top][right] * self.rows[bottom][left]
        }
        var result = Self(repeating: .zero)
        for row in (0..<3) {
            for column in (0..<3) {
                let cofactor = minor(column, row)
                result.rows[row][column] = ((row + column) % 2 == 0 ? cofactor : -cofactor) / determinant
            }
        }
        return result
    }

    @inlinable
    public func isRotation(within tolerance: Scalar) -> Bool {
        let product = multiplied(by: transposed)
        let orthonormal = (0..<9).allSatisfy { index in
            let (row, column) = (index / 3, index % 3)
            return abs(product.rows[row][column] - (row == column ? 1 : 0)) <= tolerance
        }
        return orthonormal && determinant > 0
    }

    @inlinable
    public func projected(_ point: Vector<2, Scalar>) -> Vector<2, Scalar> {
        let moved = applied(to: Vector<3, Scalar>([point[0], point[1], 1]))
        return Vector([moved[0] / moved[2], moved[1] / moved[2]])
    }
}

extension Matrix where Rows == 3, Columns == 3, Scalar: FloatingPoint {

    @inlinable
    public init(fitting sources: InlineArray<4, Vector<2, Scalar>>, onto targets: InlineArray<4, Vector<2, Scalar>>) throws(Error) {
        let from = try Self.square(onto: sources)
        let to = try Self.square(onto: targets)
        self = to.multiplied(by: try from.inverted())
    }

    @usableFromInline
    static func square(onto corners: InlineArray<4, Vector<2, Scalar>>) throws(Error) -> Self {
        let (x0, y0) = (corners[0][0], corners[0][1])
        let (x1, y1) = (corners[1][0], corners[1][1])
        let (x2, y2) = (corners[2][0], corners[2][1])
        let (x3, y3) = (corners[3][0], corners[3][1])
        let (dx1, dy1) = (x1 - x2, y1 - y2)
        let (dx2, dy2) = (x3 - x2, y3 - y2)
        let (dx3, dy3) = (x0 - x1 + x2 - x3, y0 - y1 + y2 - y3)
        let determinant = dx1 * dy2 - dx2 * dy1
        guard determinant != 0 else { throw .singular }
        let g = (dx3 * dy2 - dx2 * dy3) / determinant
        let h = (dx1 * dy3 - dx3 * dy1) / determinant
        let map = Self(
            rows: [
                [x1 - x0 + g * x1, x3 - x0 + h * x3, x0],
                [y1 - y0 + g * y1, y3 - y0 + h * y3, y0],
                [g, h, 1],
            ]
        )
        let check = map.determinant
        guard check != 0, check.isFinite else { throw .singular }
        return map
    }
}
