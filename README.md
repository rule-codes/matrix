# matrix

Use this package when you need a fixed-size, stack-stored Rows × Columns grid of scalars with the dimensions checked at compile time: matrix products, applying a matrix to a Vector<Columns, Scalar>, transposition, the matrix form of a Scale, Shear, Rotation, Quaternion or Projection, affine maps of the plane as Matrix<2, 3, Scalar>...

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/matrix", branch: "main")`
- `.product(name: "Matrix", package: "matrix")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Matrix` (library)

## Traits

- `Projection`
- `Quaternion`
- `Rotation`
- `Scale`
- `Shear`
- `Trigonometry`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Matrix

- `Matrix` (struct)
- `Matrix.Error` (enum)
- `Matrix.Rigid` (struct)
- `Matrix.Singular` (struct)
