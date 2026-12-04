#import "../../validate.typ": _assert-number, _assert-positional-arguments
#import "validate.typ": _assert-rotation-matrix

//rot-mat.typ
#let rot-mat(..args, orthogonality-threshold: 1e-11) = {
  _assert-number(orthogonality-threshold, name: "orthogonality-threshold")
  _assert-positional-arguments(args)
  let mat = args.pos()

  // 3*3 matrix verification
  if mat.len() == 9 {
    mat = (
      (mat.at(0), mat.at(1), mat.at(2)),
      (mat.at(3), mat.at(4), mat.at(5)),
      (mat.at(6), mat.at(7), mat.at(8)),
    )
  } else if mat.len() == 3 {} else if mat.len() == 1 {
    mat = mat.first()
  } else {
    panic("not valid 3*3 matrix")
  }
  _assert-rotation-matrix(mat, orthogonality-threshold)

  return (form: "rot-mat", mat: mat)
}
#let rot-mat-id = rot-mat(1, 0, 0, 0, 1, 0, 0, 0, 1)
