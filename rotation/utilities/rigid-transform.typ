#import "convert.typ": to-quat
#import "quat.typ": quat-id
#import "rotation-action.typ": rotate-vector
#import "rotation-ops.typ": rotapprox, rotinv, rotmul
#import "validate.typ": _assert-vec3, _is-SE3, _is-rotation, _is-vec3
#import "vec3.typ": vec3, vec3-add, vec3-approx, vec3-scale

//rigid-transform.typ
#let to-SE3(g) = {
  if _is-vec3(g) {
    return (translation: g, rotation: quat-id)
  }

  if _is-rotation(g) {
    return (translation: vec3(0, 0, 0), rotation: to-quat(g))
  }

  if _is-SE3(g) {
    return (translation: g.translation, rotation: to-quat(g.rotation))
  }

  panic("invalid argument: " + repr(g))
}

#let SE3-id = (translation: vec3(0, 0, 0), rotation: quat-id)

#let SE3-approx(g1, g2, translation-tolerance: 1e-14, rotation-tolerance: 1e-14) = {
  g1 = to-SE3(g1)
  g2 = to-SE3(g2)

  let is-t-eq = vec3-approx(g1.translation, g2.translation, tolerance: translation-tolerance)
  let is-r-eq = rotapprox(g1.rotation, g2.rotation, tolerance: rotation-tolerance)
  return is-t-eq and is-r-eq
}

#let SE3mul(g1, g2) = {
  g1 = to-SE3(g1)
  g2 = to-SE3(g2)

  let T1 = g1.translation
  let T2 = g2.translation
  let R1 = g1.rotation
  let R2 = g2.rotation
  return (
    translation: vec3-add(T1, rotate-vector(R1, T2)),
    rotation: rotmul(R1, R2),
  )
}

#let SE3inv(g) = {
  g = to-SE3(g)
  //T+Rv = v' ==> v = - R^(-1)T + R^(-1)v'
  g.rotation = rotinv(g.rotation)
  g.translation = vec3-scale(-1, rotate-vector(g.rotation, g.translation))
  return g
}

#let active-transform-point(g, P) = {
  g = to-SE3(g)
  _assert-vec3(P)

  vec3-add(g.translation, rotate-vector(g.rotation, P))
}

#let active-transform-direction(g, v) = {
  g = to-SE3(g)
  _assert-vec3(v)

  // Direction 不受 translation 影響。
  rotate-vector(g.rotation, v)
}

#let passive-transform-point(g, P) = {
  g = to-SE3(g)
  _assert-vec3(P)

  return active-transform-point(SE3inv(g), P)
}

#let passive-transform-direction(g, v) = {
  g = to-SE3(g)
  _assert-vec3(v)

  rotate-vector(rotinv(g.rotation), v)
}
