import Matrix
import Testing

@Suite struct `Matrix where Rows == Columns, Scalar is FloatingPoint Tests` {
    static let rows: [Vector<3, Double>] = [
        Vector([1, 2, 3]), Vector([-4, 0.5, 2]), Vector([0, 3, -1]), Vector([7, 7, 7]), Vector([0, 0, 2]),
    ]

    @Test func `Every entry under the diagonal stays zero`() {
        let triangle = Self.rows.reduce(Matrix<3, 3, Double>.zero) { $0.triangular(adding: $1) }
        #expect(triangle[1, 0] == 0 && triangle[2, 0] == 0 && triangle[2, 1] == 0)
    }

    @Test func `The products of its columns are those of the rows`() {
        let triangle = Self.rows.reduce(Matrix<3, 3, Double>.zero) { $0.triangular(adding: $1) }
        let product = triangle.transposed.multiplied(by: triangle)
        for first in (0..<3) {
            for second in (0..<3) {
                let expected = Self.rows.reduce(0) { $0 + $1.components[first] * $1.components[second] }
                #expect((product.rows[first][second] - expected).magnitude < 1e-12)
            }
        }
    }

    @Test func `A row of zeros changes nothing`() {
        let triangle = Matrix<3, 3, Double>(rows: [[1, 2, 3], [0, 4, 5], [0, 0, 6]])
        #expect(triangle.triangular(adding: .zero) == triangle)
    }
}
