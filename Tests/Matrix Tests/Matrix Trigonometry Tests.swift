#if Rotation && Trigonometry
    import Angle
    import Foundation
    import Matrix
    import Rotation
    import Trigonometry
    import Testing

    extension `Matrix Rotation Tests` {
        @Suite struct `Turns by an angle need only circular trigonometry` {
            static let angles = [0.0, 0.3, Double.pi / 2, -2.1, Double.pi]

            @Test(arguments: angles)
            func `A plane turn moves x toward y`(angle: Double) throws {
                let turn = Matrix<2, 2, Double>.rotation(Angle.Radian.Value(angle))
                #expect(turn == Matrix(rows: [[Foundation.cos(angle), -Foundation.sin(angle)], [Foundation.sin(angle), Foundation.cos(angle)]]))
                let plane = try Rotation<2, Double>.Plane(first: .primary, second: .secondary, angle: Angle.Radian.Value(_unchecked: angle))
                #expect(Matrix(Rotation(plane)) == turn)
            }

            @Test(arguments: angles)
            func `A plane turn about a point keeps that point`(angle: Double) {
                let turn = Angle.Radian.Value(angle)
                let center = Vector(x: 640.0, y: 360.0)
                let map = Matrix<2, 3, Double>.rotation(turn, about: center)
                let kept = map.applied(to: center)
                #expect(abs(kept[0] - 640) < 1e-9 && abs(kept[1] - 360) < 1e-9)
                #expect(map.linear == .rotation(turn))
                #expect(Matrix<2, 3, Double>.rotation(turn) == Matrix(linear: .rotation(turn)))
            }

            @Test(arguments: angles)
            func `A turn about an axis of space is the rotation of the plane of the other two`(angle: Double) throws {
                let radian = Angle.Radian.Value(_unchecked: angle)
                let planes = [
                    try Rotation<3, Double>.Plane(first: .init(1), second: .init(2), angle: radian),
                    try Rotation<3, Double>.Plane(first: .init(2), second: .init(0), angle: radian),
                    try Rotation<3, Double>.Plane(first: .init(0), second: .init(1), angle: radian),
                ]
                let turns = [
                    Matrix<3, 3, Double>.rotation(aboutX: radian),
                    .rotation(aboutY: radian),
                    .rotation(aboutZ: radian),
                ]
                let maps = [
                    Matrix<4, 4, Double>.rotation(aboutX: radian),
                    .rotation(aboutY: radian),
                    .rotation(aboutZ: radian),
                ]
                #expect(maps == turns.map { Matrix<4, 4, Double>(linear: $0) })
                for (plane, turn) in zip(planes, maps) {
                    let expected = Matrix<4, 4, Double>(linear: Matrix(Rotation(plane)))
                    for row in (0..<4) {
                        for column in (0..<4) { #expect(abs(turn.rows[row][column] - expected.rows[row][column]) < 1e-15) }
                    }
                }
                #expect(Matrix<4, 4, Double>.rotation(aboutX: .zero) == .identity)
            }

            @Test func `An angle in degrees turns by its radians`() {
                let turn = Matrix<2, 2, Double>.rotation(Angle.Degree.Value<Double>(90).radians)
                let moved = turn.applied(to: Vector(x: 1.0, y: 0.0))
                #expect(abs(moved[0]) < 1e-15 && abs(moved[1] - 1) < 1e-15)
            }
        }
    }
#endif
