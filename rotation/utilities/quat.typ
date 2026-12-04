#import "../../validate.typ": _assert-number
#import "validate.typ": _assert-nonzero-norm

//quat.typ
#let quat(w, x, y, z, normalize: true) = {
  _assert-number(w)
  _assert-number(x)
  _assert-number(y)
  _assert-number(z)
  if normalize {
    let norm = calc.sqrt(
      w * w + x * x + y * y + z * z,
    )
    _assert-nonzero-norm(norm)
    w /= norm
    x /= norm
    y /= norm
    z /= norm
  }
  (form: "quat", w: w, x: x, y: y, z: z)
}
#let quat-id = quat(1, 0, 0, 0)
