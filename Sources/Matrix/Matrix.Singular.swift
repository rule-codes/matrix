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
        for row in rows.indices {
            let line = rows[row]
            for column in line.indices { largest = Swift.max(largest, line[column].magnitude) }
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
            for first in directions.rows.indices {
                for second in directions.rows.indices where second > first {
                    guard let tangent = images.tangent(first, second) else { continue }
                    isSettled = false
                    let cosine = 1 / (Scalar(1) + tangent * tangent).squareRoot()
                    images.turn(first, second, cosine: cosine, sine: cosine * tangent)
                    directions.turn(first, second, cosine: cosine, sine: cosine * tangent)
                }
            }
        }
        var lengths = InlineArray<Columns, Scalar>(repeating: .zero)
        for place in Finite.Ordinal<Columns>.allCases { lengths[place] = Vector(images.rows[place]).length }
        for place in Finite.Ordinal<Columns>.allCases {
            var longest = place
            for other in Finite.Ordinal<Columns>.allCases where other > place && lengths[other] > lengths[longest] { longest = other }
            (lengths[place], lengths[longest]) = (lengths[longest], lengths[place])
            (directions.rows[place], directions.rows[longest]) = (directions.rows[longest], directions.rows[place])
        }
        return Singular(
            values: Vector(lengths).map { Scalar(sign: .plus, exponent: exponent, significand: $0) },
            directions: directions
        )
    }

    @inlinable
    func tangent(_ first: Int, _ second: Int) -> Scalar? {
        let (left, right) = (Vector(line(first)), Vector(line(second)))
        let shared = left.dot(right)
        let (leading, trailing) = (left.dot(left), right.dot(right))
        guard shared.magnitude > Scalar(Columns) * .ulpOfOne * leading.squareRoot() * trailing.squareRoot() else { return nil }
        let slope = (trailing - leading) / (Scalar(2) * shared)
        let size = 1 / (slope.magnitude + (Scalar(1) + slope * slope).squareRoot())
        return slope < .zero ? -size : size
    }

    @inlinable
    mutating func turn(_ first: Int, _ second: Int, cosine: Scalar, sine: Scalar) {
        for column in line(first).indices {
            let (left, right) = (entry(first, column), entry(second, column))
            put(cosine * left - sine * right, first, column)
            put(sine * left + cosine * right, second, column)
        }
    }
}
