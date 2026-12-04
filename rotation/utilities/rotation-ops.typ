#import "../../validate.typ": _assert-positional-arguments
#import "convert.typ": to-quat
#import "quat-ops.typ": quatconj, quatmul, quatnorm
#import "quat.typ": quat, quat-id
#import "validate.typ": _assert-rotation-structure

//rotation-ops.typ
#let rotmul(..rots, reverse: false) = {
  _assert-positional-arguments(rots)

  for rot in rots.pos() {
    _assert-rotation-structure(rot)
  }
  if rots.pos().len() == 0 {
    return quat-id
  }

  let quats = rots.pos().map(to-quat)
  let quatprod = quatmul(..quats, reverse: reverse)

  return quatprod
}

#let rotinv(rot) = {
  _assert-rotation-structure(rot)
  return quatconj(to-quat(rot))
}

#let rotapprox(r1, r2, tolerance: 1e-14) = {
  _assert-rotation-structure(r1)
  _assert-rotation-structure(r2)
  let q1 = to-quat(r1)
  let q2 = to-quat(r2)

  (
    quatnorm(quat(q1.w - q2.w, q1.x - q2.x, q1.y - q2.y, q1.z - q2.z, normalize: false)) <= tolerance
      or quatnorm(quat(q1.w + q2.w, q1.x + q2.x, q1.y + q2.y, q1.z + q2.z, normalize: false)) <= tolerance
  )
}
