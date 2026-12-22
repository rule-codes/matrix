import Matrix
import Testing

enum `Matrix Tests` {}

extension `Matrix Tests` {
    @Suite struct `Matrix products preserve shape and scalar evaluation order` {
        @Test func `Matrix reductions preserve scalar rounding order`() {
            let values = Matrix<1, 3, Double>(rows: [[1e16, 1, -1e16]])
            let factors = Matrix<3, 1, Double>(repeating: 1)
            #expect(values.multiplied(by: factors)[0, 0] == 0)
            #expect(values.applied(to: .init(repeating: 1))[0] == 0)
        }

        @Test func `Zero outer dimensions preserve product shape`() {
            let noRows = Matrix<0, 3, Int>(repeating: 7)
            let right = Matrix<3, 2, Int>(repeating: 5)
            #expect(noRows.multiplied(by: right) == Matrix<0, 2, Int>.zero)
            #expect(noRows.applied(to: .init(repeating: 1)) == Vector<0, Int>.zero)
            let noColumns = Matrix<3, 0, Int>(repeating: 7)
            #expect(right.transposed.multiplied(by: noColumns) == Matrix<2, 0, Int>.zero)
            #expect(noColumns.applied(to: .zero) == Vector<3, Int>.zero)
        }

        @Test func `Rectangular product and application agree`() {
            let a = Matrix<2, 3, Int>(rows: [[1, 2, 3], [4, 5, 6]])
            let b = Matrix<3, 2, Int>(rows: [[7, 8], [9, 10], [11, 12]])
            let product = a.multiplied(by: b)
            #expect(product == Matrix<2, 2, Int>(rows: [[58, 64], [139, 154]]))
            let vector = Vector<2, Int>([2, 3])
            #expect(product.applied(to: vector) == a.applied(to: b.applied(to: vector)))
            #expect(a.transposed.transposed == a)
        }
        @Test func `Zero inner dimension produces zero`() {
            let left = Matrix<2, 0, Int>(repeating: 99)
            let right = Matrix<0, 3, Int>(repeating: 99)
            #expect(left.multiplied(by: right) == Matrix<2, 3, Int>.zero)
            #expect(left.transposed.transposed == left)
        }
    }
}

extension `Matrix Tests` {
    @Suite struct `An entry is read and written at a row and a column position` {
        @Test func `A literal and an ordinal position name the same entry as the storage`() {
            var matrix = Matrix<2, 3, Int>(rows: [[1, 2, 3], [4, 5, 6]])
            let row: Ordinal = 1
            let column = Ordinal(UInt(2))
            #expect(matrix[1, 2] == 6)
            #expect(matrix[row, column] == matrix.rows[1][2])
            matrix[row, .zero] = 40
            #expect(matrix.rows[1][0] == 40)
        }
    }
}

extension `Matrix Tests` {
    @Suite struct `A function of one entry is taken over every entry` {
        struct Refusal: Swift.Error, Equatable {}

        @Test func `Mapping keeps the places and takes the result's type`() {
            let matrix = Matrix<2, 3, Int>(rows: [[1, 2, 3], [4, 5, 6]])
            #expect(matrix.map { Double($0) / 2 } == Matrix<2, 3, Double>(rows: [[0.5, 1, 1.5], [2, 2.5, 3]]))
        }

        @Test func `Mapping passes on the error of the function`() {
            let matrix = Matrix<2, 2, Int>(rows: [[1, 2], [3, 4]])
            #expect(throws: Refusal()) {
                try matrix.map { entry throws(Refusal) in
                    if entry == 3 { throw Refusal() }
                    return entry
                }
            }
        }

        @Test func `Interpolating moves every entry in a straight line`() {
            let start = Matrix<2, 2, Double>(rows: [[0, 1], [2, 3]])
            let end = Matrix<2, 2, Double>(rows: [[4, 1], [0, -5]])
            #expect(start.interpolated(to: end, at: 0) == start)
            #expect(start.interpolated(to: end, at: 0.25) == Matrix(rows: [[1, 1], [1.5, 1]]))
            #expect(start.interpolated(to: end, at: 1) == end)
        }

        @Test func `The determinant of integers is an integer`() {
            #expect(Matrix<2, 2, Int>(rows: [[1, 2], [3, 4]]).determinant == -2)
            #expect(Matrix<3, 3, Int>(rows: [[2, 0, 1], [1, 3, 2], [1, 1, 1]]).determinant == 0)
            #expect(Matrix<3, 3, Int>(rows: [[2, 0, 1], [1, 3, 2], [1, 1, 4]]).determinant == 18)
        }
    }
}

extension `Matrix Tests` {
    @Suite struct `Matrix addition and hashing` {
        static let small = Matrix<2, 2, Int>(rows: [[1, 2], [3, 4]])
        static let large = Matrix<2, 2, Int>(rows: [[10, 20], [30, 40]])

        @Test func `adding matrices adds their elements`() {
            #expect(Self.small + Self.large == Matrix<2, 2, Int>(rows: [[11, 22], [33, 44]]))
        }

        @Test func `matrices with the same elements are one member of a set`() {
            #expect(Set([Self.small, Self.small, Self.large]).count == 2)
        }
    }
}
