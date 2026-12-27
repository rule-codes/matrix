extension Matrix where Scalar: FloatingPoint {

    @inlinable
    public func applied(to vector: Vector<Columns, Scalar>) -> Vector<Rows, Scalar> {
        Vector<Rows, Scalar>(
            InlineArray { row in
                var result: Scalar = .zero
                for column in vector.components.indices { result += entry(row, column) * vector.components[column] }
                return result
            }
        )
    }

    @inlinable
    public func multiplied<let OtherColumns: Int>(
        by other: Matrix<Columns, OtherColumns, Scalar>
    ) -> Matrix<Rows, OtherColumns, Scalar> {
        Matrix<Rows, OtherColumns, Scalar>(
            rows: InlineArray { row in
                InlineArray { column in
                    var result: Scalar = .zero
                    for inner in other.rows.indices { result += entry(row, inner) * other.entry(inner, column) }
                    return result
                }
            }
        )
    }

    @inlinable
    public func interpolated(to other: Self, at share: Scalar) -> Self {
        var result = self
        for row in result.rows.indices {
            for column in result.line(row).indices {
                result.put(entry(row, column) + share * (other.entry(row, column) - entry(row, column)), row, column)
            }
        }
        return result
    }

    @inlinable
    static func isRounding(_ value: Scalar, of size: Scalar) -> Bool {
        !(value.magnitude > size * Scalar(16) * .ulpOfOne)
    }

    @inlinable
    var isFinite: Bool {
        rows.indices.allSatisfy { row in
            line(row).indices.allSatisfy { column in entry(row, column).isFinite }
        }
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
        for row in heights.indices {
            var largest: Scalar = .zero
            for column in widths.indices { largest = Swift.max(largest, entry(row, column).magnitude) }
            guard largest > .zero else { throw .singular }
            heights[row] = largest.exponent
        }
        for column in widths.indices {
            var width: Scalar.Exponent?
            for row in heights.indices where entry(row, column) != .zero {
                let exponent = entry(row, column).exponent - heights[row]
                width = Swift.max(width ?? exponent, exponent)
            }
            guard let width else { throw .singular }
            widths[column] = width
        }
        var balanced = self
        for row in heights.indices {
            for column in widths.indices {
                let value = Scalar(
                    sign: .plus,
                    exponent: -heights[row] - widths[column],
                    significand: entry(row, column)
                )
                balanced.put(value, row, column)
            }
        }
        let (adjugate, determinant, size) = divided(balanced)
        guard !Self.isRounding(determinant, of: size) else { throw .singular }
        var result = adjugate
        for row in widths.indices {
            for column in heights.indices {
                let value = Scalar(
                    sign: .plus,
                    exponent: -widths[row] - heights[column],
                    significand: adjugate.entry(row, column) / determinant
                )
                result.put(value, row, column)
            }
        }
        guard result.isFinite else { throw .singular }
        return result
    }
}
