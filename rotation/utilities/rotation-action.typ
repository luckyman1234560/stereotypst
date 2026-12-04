#import "convert.typ": to-quat
#import "validate.typ": _assert-rotation-structure, _assert-vec3
#import "vec3.typ": vec3-cross, vec3-dot, vec3-scale, vec3-sum

#let _mat3-act(mat, v) = {
  mat.map(row => vec3-dot(row, v))
}

#let _quat-act(q, v) = {
  // = qvq*
  let u = (q.x, q.y, q.z)
  let t = vec3-scale(2, vec3-cross(u, v))
  return vec3-sum(v, vec3-scale(q.w, t), vec3-cross(u, t))
}

#let rotate-vector(rot, v) = {
  _assert-rotation-structure(rot)
  _assert-vec3(v)

  if rot.form == "rot-mat" {
    return _mat3-act(rot.mat, v)
  }

  let q = to-quat(rot)
  return _quat-act(q, v)
}
