import Matrix
import Testing

@Suite struct `Matrix.Singular Tests` {
    typealias Square = Matrix<3, 3, Double>

    static let grids = [
        Square(rows: [[2, -1, 0.5], [3, 4, 1], [-2, 0.25, 7]]),
        Square(rows: [[1, 2, 3], [2, 4, 6], [3, 6, 9]]),
        Square(rows: [[1e-200, 0, 2e-200], [0, 3e-200, 0], [1e-200, 1e-200, 0]]),
        Square(rows: [[4e200, 1e200, 0], [0, 3e200, -2e200], [1e200, 1e200, 5e200]]),
    ]

    @Test func `A diagonal matrix gives its entries, longest first`() {
        let found = Square(rows: [[2, 0, 0], [0, -5, 0], [0, 0, 3]]).singular
        #expect(found.values == Vector([5, 3, 2]))
        #expect(found.directions == Square(rows: [[0, 1, 0], [0, 0, 1], [1, 0, 0]]))
    }

    @Test(arguments: grids)
    func `The matrix takes each direction to a vector as long as its value`(grid: Square) {
        let found = grid.singular
        for index in (0..<3) {
            let image = grid.applied(to: Vector(found.directions.rows[index]))
            let largest = Swift.max(image[0].magnitude, image[1].magnitude, image[2].magnitude)
            let length = largest == 0 ? 0 : image.map { $0 / largest }.length * largest
            #expect((length - found.values.components[index]).magnitude <= 1e-14 * found.values[0])
        }
        #expect(found.values[0] >= found.values[1] && found.values[1] >= found.values[2])
    }

    @Test(arguments: grids)
    func `The directions are orthonormal`(grid: Square) {
        let directions = grid.singular.directions
        let product = directions.multiplied(by: directions.transposed)
        for row in (0..<3) {
            for column in (0..<3) { #expect((product.rows[row][column] - (row == column ? 1 : 0)).magnitude < 1e-14) }
        }
    }

    @Test func `A matrix of rank one has one value`() {
        let values = Self.grids[1].singular.values
        #expect((values[0] - 14).magnitude < 1e-13)
        #expect(values[1] < 1e-14 && values[2] < 1e-14)
    }

    @Test func `A small value keeps its precision beside a large one`() {
        let turn = Square(rows: [[0.6, -0.8, 0], [0.8, 0.6, 0], [0, 0, 1]])
        let values = Square(rows: [[1, 0, 0], [0, 1e-10, 0], [0, 0, 1e-12]]).multiplied(by: turn).singular.values
        #expect((values[1] / 1e-10 - 1).magnitude < 1e-5)
        #expect((values[2] / 1e-12 - 1).magnitude < 1e-3)
    }

    @Test func `A wide matrix has a direction that it takes to zero`() {
        let wide = Matrix<2, 3, Double>(rows: [[1, 2, 3], [4, 5, 6]])
        let found = wide.singular
        let lost = wide.applied(to: Vector(found.directions.rows[2]))
        #expect(found.values[1] > 0.5 && found.values[2] < 1e-14)
        #expect(lost.length < 1e-14)
    }

    @Test func `Zero has only zero values`() {
        let found = Square.zero.singular
        #expect(found.values == .zero)
        #expect(found.directions == .identity)
    }

    @Test func `A matrix that is not finite has no finite values`() {
        #expect(Square(repeating: .infinity).singular.values == Vector(repeating: .infinity))
    }
}
