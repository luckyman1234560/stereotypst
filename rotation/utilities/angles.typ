#import "../../validate.typ": _assert-angle

// Angle conversion and modular arithmetic.
#let _to-angle(value, name: "angle") = {
  _assert-angle(value, name: name)
  return if type(value) in (int, float) { value * 1rad } else { value }
}
#let _angle-mod(angle1, angle2) = {
  if type(angle1) == int or type(angle1) == float {
    angle1 = angle1 * 1rad
  }
  if type(angle2) == int or type(angle2) == float {
    angle2 = angle2 * 1rad
  }
  _assert-angle(angle1)
  _assert-angle(angle2)

  return calc.rem-euclid(angle1.deg(), angle2.deg()) * 1deg
}
