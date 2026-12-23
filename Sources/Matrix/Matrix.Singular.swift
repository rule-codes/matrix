public import Vector

extension Matrix where Scalar: FloatingPoint {

    public struct Singular {
        public let values: Vector<Columns, Scalar>

        public let directions: Matrix<Columns, Columns, Scalar>

        @usableFromInline
        init(values: Vector<Columns, Scalar>, directions: Matrix<Columns, Columns, Scalar>) {
            self.values = values
            self.directions = directions
        }
    }
}

extension Matrix.Singular: Swift::Equatable {}
extension Matrix.Singular: Swift::Hashable {}
extension Matrix.Singular: Swift::Sendable where Scalar: Swift::Sendable {}

extension Matrix where Scalar: FloatingPoint {

    @inlinable
    public var singular: Singular {
        var largest: Scalar = .zero
        for row in (0..<Rows) {
            for column in (0..<Columns) { largest = Swift.max(largest, rows[row][column].magnitude) }
        }
        guard largest > .zero, isFinite else {
            return Singular(values: Vector(repeating: largest), directions: .identity)
        }
        let exponent = largest.exponent
        var images = transposed.map { Scalar(sign: .plus, exponent: -exponent, significand: $0) }
        var directions = Matrix<Columns, Columns, Scalar>.identity
        var isSettled = false
        var sweeps = 0
        while !isSettled, sweeps < 64 {
            isSettled = true
            sweeps += 1
            for first in (0..<Columns) {
                for second in (0..<Columns) where second > first {
                    guard let tangent = images.tangent(first, second) else { continue }
                    isSettled = false
                    images.turn(first, second, by: tangent)
                    directions.turn(first, second, by: tangent)
                }
            }
        }
        var lengths = InlineArray<Columns, Scalar> { Vector(images.rows[$0]).length }
        for place in (0..<Columns) {
            var longest = place
            for other in (0..<Columns) where other > place && lengths[other] > lengths[longest] { longest = other }
            lengths.swapAt(place, longest)
            directions.rows.swapAt(place, longest)
        }
        return Singular(
            values: Vector(lengths).map { Scalar(sign: .plus, exponent: exponent, significand: $0) },
            directions: directions
        )
    }

    @inlinable
    func tangent(_ first: Int, _ second: Int) -> Scalar? {
        let (left, right) = (Vector(rows[first]), Vector(rows[second]))
        let shared = left.dot(right)
        let (leading, trailing) = (left.dot(left), right.dot(right))
        guard shared.magnitude > Scalar(Columns) * .ulpOfOne * leading.squareRoot() * trailing.squareRoot() else { return nil }
        let slope = (trailing - leading) / (2 * shared)
        let size = 1 / (slope.magnitude + (1 + slope * slope).squareRoot())
        return slope < .zero ? -size : size
    }

    @inlinable
    mutating func turn(_ first: Int, _ second: Int, by tangent: Scalar) {
        let cosine = 1 / (1 + tangent * tangent).squareRoot()
        let sine = cosine * tangent
        for column in (0..<Columns) {
            let (left, right) = (rows[first][column], rows[second][column])
            rows[first][column] = cosine * left - sine * right
            rows[second][column] = sine * left + cosine * right
        }
    }
}
