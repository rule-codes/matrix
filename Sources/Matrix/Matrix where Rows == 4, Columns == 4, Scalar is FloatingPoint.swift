extension Matrix where Rows == 4, Columns == 4, Scalar: FloatingPoint {

    @inlinable
    public static func looking(
        at target: Vector<3, Scalar>,
        from eye: Vector<3, Scalar>,
        up: Vector<3, Scalar>
    ) throws(Error) -> Self {
        func normalized(_ vector: Vector<3, Scalar>) throws(Error) -> Vector<3, Scalar> {
            do throws(Vector<3, Scalar>.Error) { return try vector.normalized } catch { throw .singular }
        }
        func size(_ vector: Vector<3, Scalar>) -> Scalar {
            Swift.max(vector[0].magnitude, vector[1].magnitude, vector[2].magnitude)
        }
        let sight = target - eye
        let forward = try normalized(sight)
        let across = forward.cross(try normalized(up))
        guard !Self.isRounding(size(across), of: Scalar(1) + (size(target) + size(eye)) / size(sight)) else { throw .singular }
        let right = try normalized(across)
        let above = right.cross(forward)
        let turn = Matrix<3, 3, Scalar>(
            rows: [
                [right[0], right[1], right[2]],
                [above[0], above[1], above[2]],
                [-forward[0], -forward[1], -forward[2]],
            ]
        )
        let moved = turn.applied(to: eye)
        let view = Self(linear: turn, translation: Vector([-moved[0], -moved[1], -moved[2]]))
        guard view.isFinite else { throw .singular }
        return view
    }
}

extension Matrix where Rows == 4, Columns == 4, Scalar: FloatingPoint {

    @inlinable
    public func isRigid(within tolerance: Scalar) -> Bool {
        Rigid(self, within: tolerance) != nil
    }
}
