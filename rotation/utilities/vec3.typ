#import "../../validate.typ": _assert-number, _assert-positional-arguments, _is-number
#import "validate.typ": _assert-nonzero-norm, _assert-vec3, _assert-vec3-sequence

//vec3.typ
#let vec3(x, y, z) = {
  _assert-number(x)
  _assert-number(y)
  _assert-number(z)
  (x, y, z)
}

#let vec3-add(a, b) = {
  _assert-vec3(a)
  _assert-vec3(b)
  a.zip(b).map(array.sum)
}

#let vec3-sum(..args) = {
  _assert-positional-arguments(args)
  let vec3s = args.pos()
  _assert-vec3-sequence(vec3s)
  if vec3s.len() == 0 { return vec3(0, 0, 0) }
  return vec3s.reduce(vec3-add)
}


#let vec3-sub(a, b) = {
  _assert-vec3(a)
  _assert-vec3(b)

  a
    .zip(b)
    .map(pair => (
      pair.first() - pair.last()
    ))
}

#let vec3-scale(c, v) = {
  if _is-number(v) { (c, v) = (v, c) }
  _assert-number(c)
  _assert-vec3(v)

  v.map(x => c * x)
}

#let vec3-dot(a, b) = {
  _assert-vec3(a)
  _assert-vec3(b)

  a.zip(b).map(array.product).sum()
}

#let vec3-cross(a, b) = {
  _assert-vec3(a)
  _assert-vec3(b)

  (
    a.at(1) * b.at(2) - a.at(2) * b.at(1),
    a.at(2) * b.at(0) - a.at(0) * b.at(2),
    a.at(0) * b.at(1) - a.at(1) * b.at(0),
  )
}

#let vec3-normsquared(v) = {
  vec3-dot(v, v)
}

#let vec3-norm(v) = {
  calc.sqrt(vec3-normsquared(v))
}

#let vec3-normalize(v) = {
  let norm = vec3-norm(v)

  _assert-nonzero-norm(norm)

  vec3-scale(1 / norm, v)
}

#let vec3-distance(v1, v2) = {
  _assert-vec3(v1)
  _assert-vec3(v2)

  return vec3-norm(vec3-sub(v1, v2))
}

#let vec3-approx(v1, v2, tolerance: 1e-14) = {
  _assert-vec3(v1)
  _assert-vec3(v2)

  return vec3-distance(v1, v2) <= tolerance
}

