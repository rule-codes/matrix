import Matrix
import Testing

extension `Matrix Tests` {
    @Suite struct `A 3 × 3 matrix is a projective map of the plane` {
        typealias Map = Matrix<3, 3, Double>

        static let square: InlineArray<4, Vector<2, Double>> = [Vector([0, 0]), Vector([1, 0]), Vector([1, 1]), Vector([0, 1])]
        static let card: InlineArray<4, Vector<2, Double>> = [Vector([10, 20]), Vector([90, 30]), Vector([80, 70]), Vector([25, 60])]

        static func near(_ a: Vector<2, Double>, _ b: Vector<2, Double>, _ tolerance: Double = 1e-9) -> Bool {
            abs(a[0] - b[0]) <= tolerance && abs(a[1] - b[1]) <= tolerance
        }

        @Test func `The fit takes each corner onto its target`() throws {
            let map = try Map(fitting: Self.square, onto: Self.card)
            for index in (0..<4) { #expect(Self.near(try #require(map.projected(Self.square[index])), Self.card[index])) }
            let wide: InlineArray<4, Vector<2, Double>> = [Vector([0, 0]), Vector([640, 0]), Vector([640, 360]), Vector([0, 360])]
            let other = try Map(fitting: wide, onto: Self.card)
            for index in (0..<4) { #expect(Self.near(try #require(other.projected(wide[index])), Self.card[index])) }
        }

        @Test func `The fit keeps straight lines straight and is not affine for a trapezoid`() throws {
            let map = try Map(fitting: Self.square, onto: Self.card)
            let ends = (try #require(map.projected(Vector([0, 0.5]))), try #require(map.projected(Vector([1, 0.5]))))
            let middle = try #require(map.projected(Vector([0.3, 0.5])))
            let cross = (ends.1[0] - ends.0[0]) * (middle[1] - ends.0[1]) - (ends.1[1] - ends.0[1]) * (middle[0] - ends.0[0])
            #expect(abs(cross) < 1e-9)
            #expect(map[2, 0] != 0 || map[2, 1] != 0)
        }

        @Test func `A parallelogram fits an affine map`() throws {
            let parallelogram: InlineArray<4, Vector<2, Double>> = [Vector([1, 2]), Vector([5, 3]), Vector([6, 7]), Vector([2, 6])]
            let map = try Map(fitting: Self.square, onto: parallelogram)
            #expect(abs(map[2, 0]) < 1e-12 && abs(map[2, 1]) < 1e-12 && map[2, 2] == 1)
        }

        @Test func `The inverse undoes the map`() throws {
            let map = try Map(fitting: Self.square, onto: Self.card)
            let inverse = try map.inverted()
            let point = Vector<2, Double>([0.25, 0.75])
            let moved = try #require(map.projected(point))
            #expect(Self.near(try #require(inverse.projected(moved)), point))
            #expect(throws: Matrix<3, 3, Double>.Error.singular) { try Map(repeating: 1).inverted() }
        }

        @Test func `Three points on a line fit nothing`() {
            let line: InlineArray<4, Vector<2, Double>> = [Vector([0, 0]), Vector([1, 1]), Vector([2, 2]), Vector([0, 1])]
            #expect(throws: Matrix<3, 3, Double>.Error.singular) { try Map(fitting: Self.square, onto: line) }
        }

        @Test func `An affine map lifted projects as it applies`() {
            let affine = Matrix<2, 3, Double>(rows: [[0.5, -1.25, 3], [2, 0.75, -4]])
            let point = Vector<2, Double>([1.1, -2.3])
            #expect(Map(affine).projected(point) == affine.applied(to: point))
        }

        @Test func `Three points on a line fit nothing, wherever the line lies and whichever three they are`() {
            let start = Vector<2, Double>([0.1, 0.7])
            for offset in [0, 1e3, -1e6] {
                for skipped in (0..<4) {
                    let corners: InlineArray<4, Vector<2, Double>> = InlineArray { index in
                        if index == skipped { return Vector([offset + 5, offset]) }
                        let step = Double((index + 4 - skipped) % 4)
                        return Vector([offset + start[0] + 0.1 * step, offset + start[1] + 0.3 * step])
                    }
                    #expect(throws: Map.Error.singular) { try Map(fitting: Self.square, onto: corners) }
                    #expect(throws: Map.Error.singular) { try Map(fitting: corners, onto: Self.square) }
                }
            }
        }

        @Test func `A point sent to infinity has no image`() {
            let horizon = Map(rows: [[1, 0, 0], [0, 1, 0], [1, 1, -0.3]])
            #expect(horizon.projected(Vector([0.3, 0])) == nil)
            #expect(horizon.projected(Vector([0.1, 0.2])) == nil)
            #expect(horizon.projected(Vector([.nan, 0])) == nil)
            #expect(Map(rows: [[0, 0, 0], [0, 0, 0], [0, 0, 0]]).projected(.zero) == nil)
            #expect(horizon.projected(Vector([1, 0.3])) == Vector([1, 0.3]))
            #expect(Map(rows: [[1e200, 0, 0], [0, 1, 0], [0, 0, 1e-200]]).projected(Vector([1, 0])) == nil)
            #expect(Map(rows: [[1, 0, 0], [0, 1e200, 0], [0, 0, 1e-200]]).projected(Vector([0, 1])) == nil)
        }

        @Test func `A fit whose entries are too large for the scalar fits nothing`() {
            func corners(_ size: Double) -> InlineArray<4, Vector<2, Double>> {
                [Vector([0, 0]), Vector([size, 0]), Vector([size, size]), Vector([0, size])]
            }
            #expect(throws: Map.Error.singular) { try Map(fitting: corners(0x1p-530), onto: corners(0x1p505)) }
        }

        @Test func `The affine part is read back, and only from a map that is affine`() {
            let affine = Matrix<2, 3, Double>(rows: [[0.5, -1.25, 3], [2, 0.75, -4]])
            #expect(Matrix<2, 3, Double>(Map(affine)) == affine)
            #expect(Matrix<2, 3, Double>(Map(rows: [[1, 0, 0], [0, 1, 0], [0.1, 0, 1]])) == nil)
            #expect(Matrix<2, 3, Double>(Map(rows: [[1, 0, 0], [0, 1, 0], [0, 0, 2]])) == nil)
        }
    }
}
