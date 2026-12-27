#if Quaternion
    import Foundation
    import Matrix
    import Quaternion
    import Testing

    enum `Matrix Quaternion Tests` {}

    extension `Matrix Quaternion Tests` {
        static func turn(_ angle: Double, _ x: Double, _ y: Double, _ z: Double) -> Quaternion<Double> {
            let length = (x * x + y * y + z * z).squareRoot()
            let sine = Foundation.sin(angle / 2) / length
            return Quaternion(w: Foundation.cos(angle / 2), x: x * sine, y: y * sine, z: z * sine)
        }

        static func distance(_ a: Matrix<3, 3, Double>, _ b: Matrix<3, 3, Double>) -> Double {
            [0, 1, 2].flatMap { row in [0, 1, 2].map { column in abs(a.rows[row][column] - b.rows[row][column]) } }.max() ?? 0
        }

        static func distance(_ a: Quaternion<Double>, _ b: Quaternion<Double>) -> Double {
            func apart(_ b: Quaternion<Double>) -> Double {
                [abs(a.w - b.w), abs(a.x - b.x), abs(a.y - b.y), abs(a.z - b.z)].max() ?? 0
            }
            return min(apart(b), apart(-b))
        }

        static let samples: [Quaternion<Double>] = [
            .identity,
            turn(0.3, 1, 0, 0),
            turn(-1.2, 0, 0, 1),
            turn(1.7, 1, 2, 3),
            turn(3.1, 1, 0.1, 0.2),
            turn(3.1, 0.1, 1, 0.2),
            turn(3.1, 0.1, 0.2, 1),
            turn(Double.pi, 0, 0, 1),
            turn(Double.pi, 1, 1, 0),
            turn(Double.pi, 1e-6, 1, 0),
            turn(4, 1, 0, 0),
            turn(4, 0, 1, 0),
            turn(4, 0, 0, 1),
        ]
    }

    extension `Matrix Quaternion Tests` {
        @Suite struct `Quaternion matrix conversion` {
            @Test func `A unit quaternion gives a rotation matrix`() throws {
                for quaternion in `Matrix Quaternion Tests`.samples {
                    let matrix = try #require(Matrix(quaternion))
                    let product = matrix.multiplied(by: matrix.transposed)
                    #expect(`Matrix Quaternion Tests`.distance(product, .identity) <= 1e-15)
                    let determinant =
                        matrix[0, 0] * (matrix[1, 1] * matrix[2, 2] - matrix[1, 2] * matrix[2, 1])
                        - matrix[0, 1] * (matrix[1, 0] * matrix[2, 2] - matrix[1, 2] * matrix[2, 0])
                        + matrix[0, 2] * (matrix[1, 0] * matrix[2, 1] - matrix[1, 1] * matrix[2, 0])
                    #expect(abs(determinant - 1) <= 1e-15)
                }
            }

            @Test func `A quarter turn about z moves x to y`() throws {
                let matrix = try #require(Matrix(`Matrix Quaternion Tests`.turn(Double.pi / 2, 0, 0, 1)))
                let moved = matrix.applied(to: Vector([1, 0, 0]))
                #expect(abs(moved[0]) <= 1e-15)
                #expect(abs(moved[1] - 1) <= 1e-15)
                #expect(abs(moved[2]) <= 1e-15)
            }

            @Test func `The product of quaternions is the product of matrices`() throws {
                for a in `Matrix Quaternion Tests`.samples {
                    for b in `Matrix Quaternion Tests`.samples {
                        let composed = try #require(Matrix(a.multiplied(by: b)))
                        let product = try #require(Matrix(a)).multiplied(by: try #require(Matrix(b)))
                        #expect(`Matrix Quaternion Tests`.distance(composed, product) <= 1e-14)
                    }
                }
            }

            @Test func `A matrix's quaternion has the same rotation and a non-negative real part`() throws {
                for quaternion in `Matrix Quaternion Tests`.samples {
                    let matrix = try #require(Matrix(quaternion))
                    let back = try #require(Quaternion(matrix, within: 1e-14))
                    #expect(back.w >= 0)
                    #expect(`Matrix Quaternion Tests`.distance(back, quaternion) <= 1e-14)
                    #expect(`Matrix Quaternion Tests`.distance(try #require(Matrix(back)), matrix) <= 1e-14)
                }
                #expect(Quaternion(Matrix<3, 3, Double>.identity, within: 0) == .identity)
                #expect(Matrix(Quaternion<Double>.identity) == .identity)
            }

            @Test func `The conjugate gives the transposed matrix`() throws {
                for quaternion in `Matrix Quaternion Tests`.samples {
                    let conjugate = try #require(quaternion.conjugate.matrix)
                    let distance = `Matrix Quaternion Tests`.distance(conjugate, try #require(quaternion.matrix).transposed)
                    #expect(distance <= 1e-15)
                }
            }

            @Test(arguments: [1e-200, 0.5, 2, 1e200])
            func `A quaternion of any length gives the rotation of its direction`(length: Double) throws {
                let half = try #require(Matrix(Quaternion(w: 0, x: length, y: 0, z: 0)))
                #expect(half == Matrix<3, 3, Double>(rows: [[1, 0, 0], [0, -1, 0], [0, 0, -1]]))
                let third = try #require(Matrix(Quaternion(w: length, x: length, y: length, z: length)))
                #expect(`Matrix Quaternion Tests`.distance(third, Matrix(rows: [[0, 0, 1], [1, 0, 0], [0, 1, 0]])) <= 1e-15)
            }

            @Test func `A quaternion without a direction gives no matrix`() {
                #expect(Matrix(Quaternion(w: 0.0, x: 0, y: 0, z: 0)) == nil)
                #expect(Matrix(Quaternion(w: 1, x: Double.nan, y: 0, z: 0)) == nil)
                #expect(Matrix(Quaternion(w: Double.infinity, x: 0, y: 0, z: 0)) == nil)
            }

            @Test func `A matrix that is no rotation gives no quaternion`() {
                let refused: [Matrix<3, 3, Double>] = [
                    Matrix(rows: [[-1, 0, 0], [0, -1, 0], [0, 0, -1]]),
                    Matrix(rows: [[2, 0, 0], [0, 2, 0], [0, 0, 2]]),
                    Matrix(rows: [[1, 0.5, 0], [0, 1, 0], [0, 0, 1]]),
                    Matrix(repeating: .nan),
                ]
                for matrix in refused { #expect(Quaternion(matrix, within: 1e-6) == nil) }
            }
        }
    }
#endif
