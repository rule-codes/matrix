import Matrix
import Testing

extension `Matrix Tests` {
    @Suite struct `A 2 × 3 matrix is an affine map of the plane` {
        typealias Map = Matrix<2, 3, Double>

        static let turn = Map(rows: [[0, -1, 5], [1, 0, -2]])
        static let stretch = Map(rows: [[2, 3, 7], [0, -4, 1]])

        @Test func `Applying to a point is applying to its homogeneous column`() {
            let point = Vector<2, Double>([3, 4])
            #expect(Self.stretch.applied(to: point) == Vector([25, -15]))
            #expect(Self.stretch.applied(to: point) == Self.stretch.applied(to: Vector<3, Double>([3, 4, 1])))
        }

        @Test func `The product applies its right operand first`() {
            let point = Vector<2, Double>([3, 4])
            let product = Self.turn.multiplied(by: Self.stretch)
            #expect(product == Map(rows: [[0, 4, 4], [2, 3, 5]]))
            #expect(product.applied(to: point) == Self.turn.applied(to: Self.stretch.applied(to: point)))
            #expect(product != Self.stretch.multiplied(by: Self.turn))
        }

        @Test func `The product is the top of the homogeneous 3 × 3 product`() {
            let left = Matrix<3, 3, Double>(rows: [[0, -1, 5], [1, 0, -2], [0, 0, 1]])
            let right = Matrix<3, 3, Double>(rows: [[2, 3, 7], [0, -4, 1], [0, 0, 1]])
            let full = left.multiplied(by: right)
            let product = Self.turn.multiplied(by: Self.stretch)
            for row in (0..<2) {
                for column in (0..<3) { #expect(product.rows[row][column] == full.rows[row][column]) }
            }
        }

        @Test func `The identity is neutral on both sides and moves no point`() {
            #expect(Map.identity == Map(rows: [[1, 0, 0], [0, 1, 0]]))
            #expect(Map.identity.multiplied(by: Self.stretch) == Self.stretch)
            #expect(Self.stretch.multiplied(by: Map.identity) == Self.stretch)
            #expect(Map.identity.applied(to: Vector([3, 4])) == Vector([3, 4]))
        }

        @Test func `Translations add their offsets`() {
            let first = Map.translation(Vector([3, -4]))
            let second = Map.translation(Vector([10, 20]))
            #expect(first == Map(rows: [[1, 0, 3], [0, 1, -4]]))
            #expect(first.multiplied(by: second) == Map.translation(Vector([13, 16])))
            #expect(first.applied(to: Vector([1, 1])) == Vector([4, -3]))
        }

        @Test func `Linear part and translation rebuild the map`() {
            #expect(Self.stretch.linear == Matrix<2, 2, Double>(rows: [[2, 3], [0, -4]]))
            #expect(Self.stretch.translation == Vector([7, 1]))
            #expect(Map(linear: Self.stretch.linear, translation: Self.stretch.translation) == Self.stretch)
            #expect(Map(linear: Self.stretch.linear) == Map(rows: [[2, 3, 0], [0, -4, 0]]))
        }

        @Test func `A linear map about a point keeps that point where it is`() {
            let center = Vector<2, Double>([3, -2])
            let map = Map(linear: Self.stretch.linear, about: center)
            #expect(map.applied(to: center) == center)
            #expect(map.linear == Self.stretch.linear)
            let conjugated = Map.translation(center).multiplied(by: Map(linear: Self.stretch.linear))
                .multiplied(by: Map.translation(Vector([-3, 2])))
            #expect(map == conjugated)
            #expect(Map(linear: Self.stretch.linear, about: .zero) == Map(linear: Self.stretch.linear))
        }

        @Test func `A scale about a point is the factor on the diagonal with the point kept`() {
            #expect(Map.scale(Vector([2, 3])) == Map(rows: [[2, 0, 0], [0, 3, 0]]))
            #expect(Map.scale(4) == Map(rows: [[4, 0, 0], [0, 4, 0]]))
            #expect(Map.scale(Vector([2, 3]), about: Vector([5, 7])) == Map(rows: [[2, 0, -5], [0, 3, -14]]))
            #expect(Map.scale(2, about: Vector([5, 7])).applied(to: Vector([5, 7])) == Vector([5, 7]))
            #expect(Map.scale(2, about: Vector([5, 7])).applied(to: Vector([6, 9])) == Vector([7, 11]))
        }

        @Test func `A scale about a point gives the translation as the point less the factor times the point`() {
            let (factor, x, y) = (1.37, 812.4, -33.9)
            let map = Matrix<2, 3, Double>.scale(factor, about: Vector([x, y]))
            #expect(map == Matrix<2, 3, Double>(rows: [[factor, 0, x - factor * x], [0, factor, y - factor * y]]))
        }
    }
}

extension `Matrix Tests` {
    @Suite struct `Inversion undoes a map and refuses a singular one` {
        @Test func `A 2 × 2 inverse divides the adjugate by the determinant`() throws {
            let matrix = Matrix<2, 2, Double>(rows: [[4, 7], [2, 6]])
            #expect(matrix.determinant == 10)
            #expect(try matrix.inverted() == Matrix<2, 2, Double>(rows: [[0.6, -0.7], [-0.2, 0.4]]))
        }

        @Test func `An affine inverse undoes the map on both sides`() throws {
            let map = Matrix<2, 3, Double>(rows: [[2, 0, 6], [0, 4, -8]])
            let inverse = try map.inverted()
            #expect(inverse == Matrix<2, 3, Double>(rows: [[0.5, 0, -3], [0, 0.25, 2]]))
            #expect(inverse.multiplied(by: map) == .identity)
            #expect(map.multiplied(by: inverse) == .identity)
            #expect(inverse.applied(to: map.applied(to: Vector([3, 5]))) == Vector([3, 5]))
        }

        @Test func `A translation inverts to the opposite translation`() throws {
            let inverse = try Matrix<2, 3, Double>.translation(Vector([3, -4])).inverted()
            #expect(inverse == .translation(Vector([-3, 4])))
        }

        @Test func `A zero determinant is the singular failure`() {
            let flat = Matrix<2, 2, Double>(rows: [[1, 2], [2, 4]])
            #expect(throws: Matrix<2, 2, Double>.Error.singular) { try flat.inverted() }
            let map = Matrix<2, 3, Double>(linear: flat, translation: Vector([1, 1]))
            #expect(throws: Matrix<2, 3, Double>.Error.singular) { try map.inverted() }
        }

        static let matrices: [Matrix<3, 3, Double>] = [
            Matrix(rows: [[4, 7, 1], [2, 6, -3], [0.5, 1, 9]]),
            Matrix(rows: [[1, 1, 1], [1, 1 + 1e-6, 1], [1, 1, 1 - 1e-6]]),
            Matrix(rows: [[0, 0, 3], [0, -2, 0], [7, 0, 0]]),
            Matrix(rows: [[1, 1.0 / 2, 1.0 / 3], [1.0 / 2, 1.0 / 3, 1.0 / 4], [1.0 / 3, 1.0 / 4, 1.0 / 5]]),
        ]

        static func distance<let N: Int>(_ a: Matrix<N, N, Double>, _ b: Matrix<N, N, Double>) -> Double {
            (a - b).largest
        }

        static func size(_ m: Matrix<2, 2, Double>) -> Double { abs(m[0, 0] * m[1, 1]) + abs(m[0, 1] * m[1, 0]) }

        static func size(_ m: Matrix<3, 3, Double>) -> Double {
            [(1, 2), (2, 0), (0, 1)].enumerated().reduce(0) { sum, pair in
                let (column, (left, right)) = pair
                return sum + abs(m.rows[0][column]) * (abs(m.rows[1][left] * m.rows[2][right]) + abs(m.rows[1][right] * m.rows[2][left]))
            }
        }

        @Test(arguments: [1e-90, 1, 1e90])
        func `The inverse times the matrix is the identity within the bound that refuses a matrix when it reaches one`(factor: Double) throws {
            for matrix in Self.matrices {
                let scaled = matrix.map { $0 * factor }
                let bound = 16 * Double.ulpOfOne * Self.size(scaled) / abs(scaled.determinant)
                #expect(bound < 1)
                #expect(Self.distance(try scaled.inverted().multiplied(by: scaled), .identity) <= bound)
            }
            for matrix in [Matrix<2, 2, Double>(rows: [[4, 7], [2, 6]]), Matrix(rows: [[1, 1], [1, 1 + 1e-9]]), Matrix(rows: [[0, 3], [-2, 0.1]])] {
                let scaled = matrix.map { $0 * factor }
                let bound = 16 * Double.ulpOfOne * Self.size(scaled) / abs(scaled.determinant)
                #expect(bound < 1)
                #expect(Self.distance(try scaled.inverted().multiplied(by: scaled), .identity) <= bound)
            }
        }

        @Test func `The size of the entries does not decide whether a matrix inverts`() throws {
            for size in [1e200, 1e-200] {
                let flat = Matrix<2, 2, Double>(rows: [[size, 0], [0, size]])
                #expect(Self.distance(try flat.inverted().map { $0 * size }, .identity) <= .ulpOfOne)
                let solid = Matrix<3, 3, Double>(rows: [[size, 0, 0], [0, size, 0], [0, 0, size]])
                #expect(Self.distance(try solid.inverted().map { $0 * size }, .identity) <= .ulpOfOne)
            }
            let mixed = Matrix<2, 2, Double>(rows: [[0x1p600, 0x1p-600], [0x1p600, 0x1p-599]])
            #expect(try mixed.inverted() == Matrix(rows: [[0x1p-599, -0x1p-600], [-0x1p600, 0x1p600]]))
        }

        @Test func `A determinant that only rounding keeps from zero is the singular failure`() {
            for factor in [0.1, 1.0 / 3, 0.7, 1e-9] {
                let flat = Matrix<2, 2, Double>(rows: [[0.1, 0.3], [0.1 * factor, 0.3 * factor]])
                #expect(throws: Matrix<2, 2, Double>.Error.singular) { try flat.inverted() }
                let solid = Matrix<3, 3, Double>(
                    rows: [[0.1, 0.3, 0.7], [1.1, -0.4, 0.2], [0.1 * factor + 1.1, 0.3 * factor - 0.4, 0.7 * factor + 0.2]]
                )
                #expect(throws: Matrix<3, 3, Double>.Error.singular) { try solid.inverted() }
            }
        }

        @Test(arguments: [Double.nan, .infinity])
        func `An entry that is no number is the singular failure`(entry: Double) {
            #expect(throws: Matrix<2, 2, Double>.Error.singular) { try Matrix<2, 2, Double>(rows: [[entry, 0], [0, 1]]).inverted() }
            #expect(throws: Matrix<3, 3, Double>.Error.singular) {
                try Matrix<3, 3, Double>(rows: [[1, 0, 0], [0, 1, 0], [0, entry, 1]]).inverted()
            }
        }

        @Test func `A row or a column of zeros is the singular failure`() {
            #expect(throws: Matrix<2, 2, Double>.Error.singular) { try Matrix<2, 2, Double>(rows: [[0, 0], [1, 1]]).inverted() }
            #expect(throws: Matrix<2, 2, Double>.Error.singular) { try Matrix<2, 2, Double>(rows: [[1, 0], [1, 0]]).inverted() }
        }

        @Test func `An inverse too large for the scalar is the singular failure`() {
            let tiny = Matrix<2, 2, Double>(rows: [[0x1p-1070, 0], [0, 1]])
            #expect(throws: Matrix<2, 2, Double>.Error.singular) { try tiny.inverted() }
            let far = Matrix<2, 3, Double>(rows: [[1e-200, 0, 1e200], [0, 1, 0]])
            #expect(throws: Matrix<2, 3, Double>.Error.singular) { try far.inverted() }
        }

        @Test func `A determinant of one rounding step is the singular failure in any block of the matrix`() {
            let step = 1 + Double.ulpOfOne
            let last = Matrix<3, 3, Double>(rows: [[1, 0, 0], [0, 1, 1], [0, 1, step]])
            #expect(throws: Matrix<3, 3, Double>.Error.singular) { try last.inverted() }
            let first = Matrix<3, 3, Double>(rows: [[1, 1, 0], [1, step, 0], [0, 0, 1]])
            #expect(throws: Matrix<3, 3, Double>.Error.singular) { try first.inverted() }
        }

        @Test func `A nearly singular matrix still inverts`() throws {
            let thin = Matrix<2, 2, Double>(rows: [[1, 0], [0, 0x1p-1000]])
            #expect(try thin.inverted() == Matrix<2, 2, Double>(rows: [[1, 0], [0, 0x1p1000]]))
        }
    }
}

extension `Matrix Tests` {
    @Suite struct `The square identity has ones on its diagonal only` {
        @Test func `Identity is neutral for the product`() {
            let matrix = Matrix<3, 3, Double>(rows: [[1, 2, 3], [4, 5, 6], [7, 8, 9]])
            #expect(Matrix<3, 3, Double>.identity == Matrix(rows: [[1, 0, 0], [0, 1, 0], [0, 0, 1]]))
            #expect(matrix.multiplied(by: .identity) == matrix)
            #expect(Matrix<3, 3, Double>.identity.multiplied(by: matrix) == matrix)
            #expect(Matrix<0, 0, Double>.identity == .zero)
        }
    }
}

extension `Matrix Tests` {
    @Suite struct `The affine map nearest to point correspondences is their least-squares fit` {
        typealias Map = Matrix<2, 3, Double>
        typealias Point = Vector<2, Double>

        static let square: InlineArray<4, Point> = [Point([0, 0]), Point([1, 0]), Point([1, 1]), Point([0, 1])]
        static let skew = Map(rows: [[3, 1.5, -2], [-0.5, 2, 7]])
        static let quadrilateral: InlineArray<4, Point> = [Point([0.1, -0.2]), Point([2.3, 0.4]), Point([1.9, 1.6]), Point([-0.3, 1.1])]

        static func near(_ a: Map, _ b: Map, within tolerance: Double = 1e-12) -> Bool {
            (0..<2).allSatisfy { row in (0..<3).allSatisfy { column in abs(a.rows[row][column] - b.rows[row][column]) <= tolerance } }
        }

        static func residual(_ map: Map, _ sources: InlineArray<4, Point>, _ targets: InlineArray<4, Point>) -> Double {
            sources.indices.reduce(0) { sum, index in
                let miss = map.applied(to: sources[index]) - targets[index]
                return sum + miss[0] * miss[0] + miss[1] * miss[1]
            }
        }

        static func moved(_ points: InlineArray<4, Point>, by map: Map) -> InlineArray<4, Point> {
            InlineArray { index in map.applied(to: points[index]) }
        }

        @Test func `A square onto a parallelogram fits exactly`() throws {
            let corners = Self.moved(Self.square, by: Self.skew)
            #expect(Self.near(try Map(fitting: Self.square, onto: corners), Self.skew))
            let rectangle: InlineArray<4, Point> = [Point([2, 3]), Point([6, 3]), Point([6, 4]), Point([2, 4])]
            #expect(Self.near(try Map(fitting: rectangle, onto: Self.moved(rectangle, by: Self.skew)), Self.skew))
        }

        @Test func `Three points not on a line fit exactly`() throws {
            let sources: InlineArray<3, Point> = [Point([0, 0]), Point([4, 1]), Point([-1, 3])]
            let targets: InlineArray<3, Point> = InlineArray { index in Self.skew.applied(to: sources[index]) }
            #expect(Self.near(try Map(fitting: sources, onto: targets), Self.skew, within: 1e-11))
        }

        @Test func `No nearby map has a smaller sum of squared distances`() throws {
            let fit = try Map(fitting: Self.square, onto: Self.quadrilateral)
            let best = Self.residual(fit, Self.square, Self.quadrilateral)
            #expect(best > 0)
            for row in (0..<2) {
                for column in (0..<3) {
                    for step in [1e-3, -1e-3, 0.1, -0.1] {
                        var nudged = fit
                        nudged.rows[row][column] += step
                        #expect(Self.residual(nudged, Self.square, Self.quadrilateral) > best)
                    }
                }
            }
        }

        @Test func `The misses sum to zero and are uncorrelated with the sources`() throws {
            let fit = try Map(fitting: Self.square, onto: Self.quadrilateral)
            var total: Point = .zero
            var weighted = Matrix<2, 2, Double>.zero
            for index in Self.square.indices {
                let miss = fit.applied(to: Self.square[index]) - Self.quadrilateral[index]
                total += miss
                for row in (0..<2) {
                    for column in (0..<2) { weighted.rows[row][column] += miss.components[row] * Self.square[index].components[column] }
                }
            }
            #expect(abs(total[0]) < 1e-12 && abs(total[1]) < 1e-12)
            for row in (0..<2) { for column in (0..<2) { #expect(abs(weighted.rows[row][column]) < 1e-12) } }
        }

        @Test func `Translating the targets translates the fit, and translating the sources precedes it`() throws {
            let fit = try Map(fitting: Self.square, onto: Self.quadrilateral)
            let offset = Point([12.5, -40])
            let shifted = Self.moved(Self.quadrilateral, by: .translation(offset))
            #expect(Self.near(try Map(fitting: Self.square, onto: shifted), Map.translation(offset).multiplied(by: fit)))
            let sources = Self.moved(Self.square, by: .translation(offset))
            let back = Map.translation(Point([-12.5, 40]))
            #expect(Self.near(try Map(fitting: sources, onto: Self.quadrilateral), fit.multiplied(by: back), within: 1e-11))
        }

        @Test func `Targets whose sum is too large for the scalar are the singular failure`() {
            let far: InlineArray<4, Point> = InlineArray(repeating: Point([.greatestFiniteMagnitude, 0]))
            #expect(throws: Map.Error.singular) { try Map(fitting: Self.square, onto: far) }
        }

        @Test func `Sources on one line, or none, are the singular failure`() {
            let line: InlineArray<4, Point> = [Point([0, 0]), Point([1, 1]), Point([2, 2]), Point([3, 3])]
            #expect(throws: Map.Error.singular) { try Map(fitting: line, onto: Self.quadrilateral) }
            for offset in [0, 1e3, -1e6, 1e9] {
                let rounded: InlineArray<4, Point> = InlineArray { index in
                    Point([offset + 0.1 * Double(index), offset + 0.3 * Double(index)])
                }
                #expect(throws: Map.Error.singular) { try Map(fitting: rounded, onto: Self.quadrilateral) }
            }
            let coincident: InlineArray<4, Point> = [Point([1, 2]), Point([1, 2]), Point([1, 2]), Point([1, 2])]
            #expect(throws: Map.Error.singular) { try Map(fitting: coincident, onto: Self.quadrilateral) }
            let thin: InlineArray<3, Point> = [Point([0, 0]), Point([1, 1]), Point([2, 2 + 0x1p-26])]
            #expect(throws: Map.Error.singular) { try Map(fitting: thin, onto: thin) }
            let none: InlineArray<0, Point> = []
            #expect(throws: Map.Error.singular) { try Map(fitting: none, onto: none) }
        }
    }
}

extension Matrix where Scalar == Double {
    fileprivate var largest: Double {
        (0..<(Rows * Columns)).map { abs(rows[$0 / Columns][$0 % Columns]) }.max() ?? 0
    }
}
