extension Matrix where Rows == 2, Columns == 3, Scalar: FloatingPoint {

    @inlinable
    public init(linear: Matrix<2, 2, Scalar>, about center: Vector<2, Scalar>) {
        let moved = linear.applied(to: center)
        self.init(linear: linear, translation: Vector([center[0] - moved[0], center[1] - moved[1]]))
    }

    @inlinable
    public static func scale(_ factors: Vector<2, Scalar>, about center: Vector<2, Scalar> = .zero) -> Self {
        Self(linear: Matrix<2, 2, Scalar>(rows: [[factors[0], .zero], [.zero, factors[1]]]), about: center)
    }

    @inlinable
    public static func scale(_ factor: Scalar, about center: Vector<2, Scalar> = .zero) -> Self {
        scale(Vector([factor, factor]), about: center)
    }

    @inlinable
    public func applied(to point: Vector<2, Scalar>) -> Vector<2, Scalar> {
        Vector(
            InlineArray { row in
                var result: Scalar = .zero
                result += entry(row, 0) * point[0]
                result += entry(row, 1) * point[1]
                result += entry(row, 2)
                return result
            }
        )
    }

    @inlinable
    public func multiplied(by other: Self) -> Self {
        Self(linear: linear.multiplied(by: other.linear), translation: applied(to: other.translation))
    }
}

extension Matrix where Rows == 2, Columns == 3, Scalar: FloatingPoint {

    @inlinable
    public func inverted() throws(Error) -> Self {
        let inverse: Matrix<2, 2, Scalar>
        do throws(Matrix<2, 2, Scalar>.Error) {
            inverse = try linear.inverted()
        } catch {
            throw .singular
        }
        let moved = inverse.applied(to: translation)
        let result = Self(linear: inverse, translation: Vector([-moved[0], -moved[1]]))
        guard result.isFinite else { throw .singular }
        return result
    }
}

extension Matrix where Rows == 2, Columns == 3, Scalar: FloatingPoint {

    @inlinable
    public init<let Count: Int>(
        fitting sources: InlineArray<Count, Vector<2, Scalar>>,
        onto targets: InlineArray<Count, Vector<2, Scalar>>
    ) throws(Error) {
        var origin: Vector<2, Scalar> = .zero
        var image: Vector<2, Scalar> = .zero
        var size: Scalar = .zero
        for index in sources.indices {
            size = Swift.max(size, sources[index][0].magnitude, sources[index][1].magnitude)
            origin += sources[index]
            image += targets[index]
        }
        let count = Scalar(Count)
        origin = Vector([origin[0] / count, origin[1] / count])
        image = Vector([image[0] / count, image[1] / count])
        var scatter: Matrix<2, 2, Scalar> = .zero
        var covariance: Matrix<2, 2, Scalar> = .zero
        for index in sources.indices {
            let source = sources[index] - origin
            let target = targets[index] - image
            for row in (0..<2) {
                for column in (0..<2) {
                    scatter.rows[row][column] += source.components[row] * source.components[column]
                    covariance.rows[row][column] += target.components[row] * source.components[column]
                }
            }
        }
        let thickness = (scatter.determinant / (scatter[0, 0] + scatter[1, 1]) / count).squareRoot()
        guard !Self.isRounding(thickness, of: size) else { throw .singular }
        let inverse: Matrix<2, 2, Scalar>
        do throws(Matrix<2, 2, Scalar>.Error) {
            inverse = try scatter.inverted()
        } catch {
            throw .singular
        }
        let linear = covariance.multiplied(by: inverse)
        let moved = linear.applied(to: origin)
        self.init(linear: linear, translation: image - moved)
        guard isFinite else { throw .singular }
    }
}
