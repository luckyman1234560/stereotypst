#import "../../rotation/utilities/angles.typ": _to-angle
#import "validate.typ": (
  _assert-aspect, _assert-aspect-match, _assert-depth-range, _assert-fov,  _panic-undetermined,
)
#import "../../validate.typ": _assert-nonnegative-number, _assert-positive-number
#import "constants.typ": (
  _orthographic-far-default, _orthographic-near-default, _perspective-far-default, _perspective-near-default,
)


#let _span-from-fov(fov, name) = {
  if fov == auto { return auto }

  fov = _to-angle(fov, name: name)
  _assert-fov(fov)

  return calc.tan(fov / 2)
}


#let _fov-from-span(span, name) = {
  _assert-positive-number(span, name: name)

  let fov = 2 * calc.atan(span)
  _assert-fov(fov)

  return fov
}


// Resolves two positive frame spans and their aspect ratio.
//
// Exactly two or three of `x`, `y`, and `aspect` must be determined.
// Their relation is:
//
//   aspect = x / y
//
// Interpretation:
//
// - Orthographic:
//     x = width
//     y = height
//
// - Perspective:
//     x = tan(fov-x / 2)
//     y = tan(fov-y / 2)
#let _resolve-frame(x, y, aspect, x-name: "x", y-name: "y") = {
  // Validate explicitly supplied values before inference.
  if x != auto { _assert-positive-number(x, name: x-name) }
  if y != auto { _assert-positive-number(y, name: y-name) }
  if aspect != auto { _assert-aspect(aspect) }

  // Infer the one missing value.
  if x == auto and y != auto and aspect != auto { x = y * aspect }
  if y == auto and x != auto and aspect != auto { y = x / aspect }
  if aspect == auto and x != auto and y != auto { aspect = x / y }

  // After inference, all three values must be determined.
  if x == auto or y == auto or aspect == auto {
    _panic-undetermined(name: x-name + ", " + y-name)
  }

  // Establish canonical output invariants.
  _assert-positive-number(x, name: x-name)
  _assert-positive-number(y, name: y-name)
  _assert-aspect(aspect)
  _assert-aspect-match(aspect, x / y)

  return (x, y, aspect)
}


// Canonical perspective projection constructor.
//
// At least two of `fov-x`, `fov-y`, and `aspect` must be determined.
// If all three are determined, their consistency is validated.
//
// This constructor only performs immediate algebraic inference.
// Scene-dependent automatic framing must be resolved before calling it.
#let perspective(fov-x: auto, fov-y: auto, aspect: auto, near: auto, far: auto) = {
  if near == auto { near = _perspective-near-default }
  if far == auto { far = _perspective-far-default }
  // Perspective FOVs become normalized half-spans so that they use
  // the same frame resolver as an orthographic projection.
  let x-span = _span-from-fov(fov-x, "fov-x")
  let y-span = _span-from-fov(fov-y, "fov-y")
  (x-span, y-span, aspect) = _resolve-frame(
    x-span,
    y-span,
    aspect,
    x-name: "perspective x-span",
    y-name: "perspective y-span",
  )

  // Convert the resolved spans back into canonical FOV angles.
  fov-x = _fov-from-span(x-span, "fov-x")
  fov-y = _fov-from-span(y-span, "fov-y")

  _assert-positive-number(near, name: "near")
  _assert-positive-number(far, name: "far")
  _assert-depth-range(near, far)

  return (
    form: "perspective",
    fov-x: fov-x,
    fov-y: fov-y,
    aspect: aspect,
    near: near,
    far: far,
  )
}


// Canonical orthographic projection constructor.
//
// At least two of `width`, `height`, and `aspect` must be determined.
// If all three are determined, their consistency is validated.
#let orthographic(width: auto, height: auto, aspect: auto, near: auto, far: auto) = {
  if near == auto { near = _orthographic-near-default }
  if far == auto { far = _orthographic-far-default }

  (width, height, aspect) = _resolve-frame(
    width,
    height,
    aspect,
    x-name: "width",
    y-name: "height",
  )

  _assert-nonnegative-number(near, name: "near")
  _assert-positive-number(far, name: "far")
  _assert-depth-range(near, far)

  return (
    form: "orthographic",
    width: width,
    height: height,
    aspect: aspect,
    near: near,
    far: far,
  )
}
