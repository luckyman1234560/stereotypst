#import "../../validate.typ": _assert-angle, _assert-number
#import "angles.typ": _angle-mod, _to-angle
#import "validate.typ": _assert-axis

//axisangle.typ
#let axis-angle(x, y, z, theta) = {
  _assert-number(x)
  _assert-number(y)
  _assert-number(z)
  _assert-angle(theta)
  _assert-axis(x, y, z)
  let norm = calc.sqrt(
    x * x + y * y + z * z,
  )
  x /= norm
  y /= norm
  z /= norm
  theta = _to-angle(theta)
  theta = _angle-mod(theta, 360deg)

  (form: "axis-angle", x: x, y: y, z: z, theta: theta)
}
#let axis-angle-id = axis-angle(0, 0, 1, 0deg)

#let sph-axis-angle(az, pol, theta) = {
  _assert-angle(az)
  _assert-angle(pol)
  _assert-angle(theta)
  az = _to-angle(az)
  pol = _to-angle(pol)
  theta = _to-angle(theta)

  az = _angle-mod(az, 360deg)
  pol = _angle-mod(pol, 360deg)
  theta = _angle-mod(theta, 360deg)

  if 180deg < pol and pol < 360deg {
    az = az + 180deg
    az = _angle-mod(az, 360deg)
    pol = 360deg - pol
  }

  (form: "sph-axis-angle", az: az, pol: pol, theta: theta)
}
#let sph-axis-angle-id = sph-axis-angle(0deg, 0deg, 0deg)


#let Rx(theta) = axis-angle(1, 0, 0, theta)
#let Ry(theta) = axis-angle(0, 1, 0, theta)
#let Rz(theta) = axis-angle(0, 0, 1, theta)
