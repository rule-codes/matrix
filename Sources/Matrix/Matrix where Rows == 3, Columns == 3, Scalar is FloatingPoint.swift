extension Matrix where Rows == 3, Columns == 3, Scalar: FloatingPoint {

    @inlinable
    public var determinant: Scalar {
        self[0, 0] * (self[1, 1] * self[2, 2] - self[1, 2] * self[2, 1])
            - self[0, 1] * (self[1, 0] * self[2, 2] - self[1, 2] * self[2, 0])
            + self[0, 2] * (self[1, 0] * self[2, 1] - self[1, 1] * self[2, 0])
    }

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
    public func inverted() throws(Error) -> Self {
        try inverted { matrix in
            var adjugate = Self(repeating: .zero)
            var size: Scalar = .zero
            for row in (0..<3) {
                let below = (row + 1) % 3
                let last = (row + 2) % 3
                for column in (0..<3) {
                    let right = (column + 1) % 3
                    let other = (column + 2) % 3
                    let falling = matrix.rows[below][right] * matrix.rows[last][other]
                    let rising = matrix.rows[below][other] * matrix.rows[last][right]
                    adjugate.rows[column][row] = falling - rising
                    if row == 0 { size += matrix.rows[0][column].magnitude * (falling.magnitude + rising.magnitude) }
                }
            }
            return (adjugate: adjugate, determinant: matrix.determinant, size: size)
        }
    }

    @inlinable
    public func isRotation(within tolerance: Scalar) -> Bool {
        let product = multiplied(by: transposed)
        for row in (0..<3) {
            for column in (0..<3) {
                let miss = product.rows[row][column] - (row == column ? 1 : 0)
                guard miss.magnitude <= tolerance else { return false }
            }
        }
        return determinant > 0
    }

    @inlinable
    public func projected(_ point: Vector<2, Scalar>) -> Vector<2, Scalar>? {
        let moved = applied(to: Vector<3, Scalar>([point[0], point[1], 1]))
        let size = (self[2, 0] * point[0]).magnitude + (self[2, 1] * point[1]).magnitude + self[2, 2].magnitude
        guard !Self.isRounding(moved[2], of: size) else { return nil }
        let place = Vector([moved[0] / moved[2], moved[1] / moved[2]])
        guard place[0].isFinite, place[1].isFinite else { return nil }
        return place
    }
}

extension Matrix where Rows == 3, Columns == 3, Scalar: FloatingPoint {

    @inlinable
    public init(fitting sources: InlineArray<4, Vector<2, Scalar>>, onto targets: InlineArray<4, Vector<2, Scalar>>) throws(Error) {
        let from = try Self.square(onto: sources)
        let to = try Self.square(onto: targets)
        self = to.multiplied(by: try from.inverted())
        guard isFinite else { throw .singular }
    }

    @inlinable
    static func areOnOneLine(_ a: Vector<2, Scalar>, _ b: Vector<2, Scalar>, _ c: Vector<2, Scalar>) -> Bool {
        let (toB, toC) = (b - a, c - a)
        func size(_ index: Finite.Ordinal<2>, to other: Vector<2, Scalar>) -> Scalar { a[index].magnitude + other[index].magnitude }
        let falling = size(0, to: b) * toC[1].magnitude + toB[0].magnitude * size(1, to: c)
        let rising = size(0, to: c) * toB[1].magnitude + toC[0].magnitude * size(1, to: b)
        return isRounding(toB[0] * toC[1] - toC[0] * toB[1], of: falling + rising)
    }

    @inlinable
    static func square(onto corners: InlineArray<4, Vector<2, Scalar>>) throws(Error) -> Self {
        for index in (0..<4) {
            guard !areOnOneLine(corners[index], corners[(index + 1) % 4], corners[(index + 2) % 4]) else { throw .singular }
        }
        let (x0, y0) = (corners[0][0], corners[0][1])
        let (x1, y1) = (corners[1][0], corners[1][1])
        let (x2, y2) = (corners[2][0], corners[2][1])
        let (x3, y3) = (corners[3][0], corners[3][1])
        let (dx1, dy1) = (x1 - x2, y1 - y2)
        let (dx2, dy2) = (x3 - x2, y3 - y2)
        let (dx3, dy3) = (x0 - x1 + x2 - x3, y0 - y1 + y2 - y3)
        let determinant = dx1 * dy2 - dx2 * dy1
        let g = (dx3 * dy2 - dx2 * dy3) / determinant
        let h = (dx1 * dy3 - dx3 * dy1) / determinant
        return Self(
            rows: [
                [x1 - x0 + g * x1, x3 - x0 + h * x3, x0],
                [y1 - y0 + g * y1, y3 - y0 + h * y3, y0],
                [g, h, 1],
            ]
        )
    }
}
