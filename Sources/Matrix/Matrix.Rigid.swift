extension Matrix where Rows == 4, Columns == 4, Scalar: FloatingPoint {

    public struct Rigid {
        public let rotation: Matrix<3, 3, Scalar>

        public let translation: Vector<3, Scalar>

        @usableFromInline
        init(unchecked rotation: Matrix<3, 3, Scalar>, translation: Vector<3, Scalar>) {
            self.rotation = rotation
            self.translation = translation
        }

        @inlinable
        public init?(rotation: Matrix<3, 3, Scalar>, translation: Vector<3, Scalar>, within tolerance: Scalar) {
            guard rotation.isRotation(within: tolerance), (0..<3).allSatisfy({ translation.components[$0].isFinite }) else { return nil }
            self.init(unchecked: rotation, translation: translation)
        }

        @inlinable
        public init?(_ matrix: Matrix<4, 4, Scalar>, within tolerance: Scalar) {
            guard matrix[3, 0] == 0, matrix[3, 1] == 0, matrix[3, 2] == 0, matrix[3, 3] == 1 else { return nil }
            self.init(rotation: matrix.linear, translation: matrix.translation, within: tolerance)
        }
    }
}

extension Matrix.Rigid: Swift::Equatable {}
extension Matrix.Rigid: Swift::Hashable where Scalar: Swift::Hashable {}
extension Matrix.Rigid: Swift::Sendable where Scalar: Swift::Sendable {}

extension Matrix.Rigid {

    @inlinable
    public static var identity: Self { Self(unchecked: .identity, translation: .zero) }

    @inlinable
    public var matrix: Matrix<4, 4, Scalar> { Matrix<4, 4, Scalar>(linear: rotation, translation: translation) }

    @inlinable
    public func applied(to point: Vector<3, Scalar>) -> Vector<3, Scalar> {
        rotation.applied(to: point) + translation
    }

    @inlinable
    public var inverse: Self {
        let turn = rotation.transposed
        let moved = turn.applied(to: translation)
        return Self(unchecked: turn, translation: .zero - moved)
    }

    @inlinable
    public func followed(by other: Self) -> Self {
        Self(
            unchecked: other.rotation.multiplied(by: rotation),
            translation: other.rotation.applied(to: translation) + other.translation
        )
    }
}
