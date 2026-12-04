#import "construct.typ": orthographic, perspective
#import "validate.typ": _assert-projection
#import "../../rotation/rotation.typ": vec3
#import "../../rotation/utilities/validate.typ": _assert-vec3

#let _perspective-transform(proj, point) = {
  let (x, y, z) = point

  vec3(x / (z * calc.tan(proj.fov-x / 2)), y / (z * calc.tan(proj.fov-y / 2)), 1 - proj.near / z)
}

#let _orthographic-transform(proj, point) = {
  let (x, y, z) = point

  vec3(2 * x / proj.width, 2 * y / proj.height, z - proj.near)
}

#let _project-clipped-point(proj, point) = {
  if proj.form == "perspective" {
    return _perspective-transform(proj, point)
  }

  if proj.form == "orthographic" {
    return _orthographic-transform(proj, point)
  }
  
  panic("project-point requires a canonical proj")
}

#let project-point(proj, point) = {
  _assert-projection(proj)
  _assert-vec3(point)
  let z = point.at(2)
  if z < proj.near or z > proj.far { return none }
  let (x, y, depth) = _project-clipped-point(proj, point)
  if calc.abs(x) <= 1 and calc.abs(y) <= 1 { (x, y, depth) }
}
