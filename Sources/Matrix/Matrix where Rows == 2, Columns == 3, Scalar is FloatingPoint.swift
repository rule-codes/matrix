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
