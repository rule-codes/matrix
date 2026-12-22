extension Matrix where Scalar: FloatingPoint {

    @inlinable
    public func interpolated(to other: Self, at share: Scalar) -> Self {
        Self(
            rows: InlineArray { row in
                InlineArray { column in rows[row][column] + share * (other.rows[row][column] - rows[row][column]) }
            }
        )
    }

    @inlinable
    static func isRounding(_ value: Scalar, of size: Scalar) -> Bool {
        !(value.magnitude > size * 16 * .ulpOfOne)
    }

    @inlinable
    var isFinite: Bool {
        (0..<Rows).allSatisfy { row in (0..<Columns).allSatisfy { column in rows[row][column].isFinite } }
    }
}

extension Matrix where Rows == Columns, Scalar: FloatingPoint {

    @inlinable
    func inverted(
        by divided: (_ balanced: Self) -> (adjugate: Self, determinant: Scalar, size: Scalar)
    ) throws(Error) -> Self {
        guard isFinite else { throw .singular }
        var heights = InlineArray<Rows, Scalar.Exponent>(repeating: 0)
        var widths = InlineArray<Rows, Scalar.Exponent>(repeating: 0)
        for row in (0..<Rows) {
            var largest: Scalar = .zero
            for column in (0..<Rows) { largest = Swift.max(largest, rows[row][column].magnitude) }
            guard largest > .zero else { throw .singular }
            heights[row] = largest.exponent
        }
        for column in (0..<Rows) {
            var width: Scalar.Exponent?
            for row in (0..<Rows) where rows[row][column] != .zero {
                let exponent = rows[row][column].exponent - heights[row]
                width = Swift.max(width ?? exponent, exponent)
            }
            guard let width else { throw .singular }
            widths[column] = width
        }
        var balanced = self
        for row in (0..<Rows) {
            for column in (0..<Rows) {
                balanced.rows[row][column] = Scalar(sign: .plus, exponent: -heights[row] - widths[column], significand: rows[row][column])
            }
        }
        let (adjugate, determinant, size) = divided(balanced)
        guard !Self.isRounding(determinant, of: size) else { throw .singular }
        var result = adjugate
        for row in (0..<Rows) {
            for column in (0..<Rows) {
                result.rows[row][column] = Scalar(
                    sign: .plus,
                    exponent: -widths[row] - heights[column],
                    significand: adjugate.rows[row][column] / determinant
                )
            }
        }
        guard result.isFinite else { throw .singular }
        return result
    }
}
