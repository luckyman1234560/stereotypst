#import "../../validate.typ": _assert-positional-arguments
#import "quat.typ": quat
#import "validate.typ": _assert-rotation-structure

//quat-computing.typ
#let _2qmul(q1, q2) = {
  _assert-rotation-structure(q1, expected-form: "quat")
  _assert-rotation-structure(q2, expected-form: "quat")

  //doi:10.5772/20939
  //https://math.stackexchange.com/questions/1103399/alternative-quat-multiplication-method
  let A1 = (q1.x + q1.z) * (q2.x + q2.y)
  let A3 = (q1.w - q1.y) * (q2.w + q2.z)
  let A4 = (q1.w + q1.y) * (q2.w - q2.z)
  let A2 = A1 + A3 + A4
  let A5 = (A2 + (q1.z - q1.x) * (q2.x - q2.y)) / 2
  let w = A5 - A1 + (q1.z - q1.y) * (q2.y - q2.z)
  let x = A5 - A2 + (q1.x + q1.w) * (q2.x + q2.w)
  let y = A5 - A3 + (q1.w - q1.x) * (q2.y + q2.z)
  let z = A5 - A4 + (q1.z + q1.y) * (q2.w - q2.x)
  return (
    form: "quat",
    w: w,
    x: x,
    y: y,
    z: z,
  )
  /* {
    let v1 = (q1.x, q1.y, q1.z)
    let v2 = (q2.x, q2.y, q2.z)
    let vector-part = v1.map(a => a * q2.w)
    vector-part = vector-part.zip(v2.map(a => a * q1.w), cross(v1, v2)).map(array.sum)
    return (
      form: "quat",
      w: q1.w * q2.w - v1.zip(v2).map(array.product).sum(),
      ..("x y z".split()).zip(vector-part).to-dict(),
    )
  }
  {
    return (
      form: "quat",
      w: q1.w * q2.w - q1.x * q2.x - q1.y * q2.y - q1.z * q2.z,
      x: q1.w * q2.x + q1.x * q2.w + q1.y * q2.z - q1.z * q2.y,
      y: q1.w * q2.y - q1.x * q2.z + q1.y * q2.w + q1.z * q2.x,
      z: q1.w * q2.z + q1.x * q2.y - q1.y * q2.x + q1.z * q2.w,
    )
  } */
}


#let quatmul(..quats, reverse: false) = {
  _assert-positional-arguments(quats)
  let quats = quats.pos()

  if reverse {
    quats = quats.rev()
  }

  if quats.len() == 0 {
    return quat(1, 0, 0, 0)
  } else if quats.len() == 1 {
    return quats.first()
  } else {
    quats.reduce((q1, q2) => _2qmul(q1, q2))
  }
}

#let quatconj(q) = {
  _assert-rotation-structure(q, expected-form: "quat")
  q.x = -q.x
  q.y = -q.y
  q.z = -q.z
  return q
}

#let quatdot(q1, q2) = {
  _assert-rotation-structure(q1, expected-form: "quat")
  _assert-rotation-structure(q2, expected-form: "quat")
  return q1.w * q2.w + q1.x * q2.x + q1.y * q2.y + q1.z * q2.z
}

#let quatnormsquared(quat) = {
  _ = quat.remove("form")
  return quat.values().map(x => x * x).sum()
}

#let quatnorm(quat) = {
  return calc.sqrt(quatnormsquared(quat))
}

#let quatnormalize(q) = {
  return quat(q.w, q.x, q.y, q.z, normalize: true)
}
