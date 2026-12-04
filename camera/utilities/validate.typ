#import "../../validate.typ": _assert-nonnegative-number, _assert-positive-number
#import "../../rotation/utilities/angles.typ": _to-angle
#import "../../rotation/utilities/validate.typ": _assert-SE3, _assert-rotation-structure, _assert-vec3, _is-vec3
#import "../../projection/utilities/validate.typ": _assert-aspect, _assert-fov, _assert-projection
#import "constants.typ": _parallel-threshold

#let _assert-projection-type(projection-type) = {
  assert(
    projection-type in ("perspective", "orthographic"),
    message: "projection-type must be \"perspective\", or \"orthographic\"",
  )
}

#let _is-face(face) = {
  if _is-vec3(face) { return face.any(value => value != 0) }
  return (
    type(face) == dictionary
      and face.len() == 2
      and "az" in face
      and "pol" in face
      and type(face.az) in (int, float, angle)
      and type(face.pol) in (int, float, angle)
  )
}
#let _assert-face(face) = {
  assert(_is-face(face), message: "face must be a nonzero vec3 or (az: ..., pol: ...)")
}

#let _assert-transverse-norm(norm) = {
  assert(norm > _parallel-threshold, message: "face must not be parallel or antiparallel to up")
}

#let _assert-camera(cam) = {
  assert(type(cam) == dictionary, message: "camera must be a dictionary produced by camera(...)")
  let expected-keys = ("form", "pose", "look-at-distance", "projection")
  let missing = expected-keys.filter(key => key not in cam)
  let unexpected = cam.keys().filter(key => key not in expected-keys)
  assert(missing.len() == 0, message: "camera is missing key(s): " + missing.join(", "))
  assert(unexpected.len() == 0, message: "camera has unexpected key(s): " + unexpected.join(", "))
  assert(cam.form == "camera", message: "camera.form must be \"camera\"")
  _assert-SE3(cam.pose)
  _assert-positive-number(cam.look-at-distance, name: "look-at-distance")
  _assert-projection(cam.projection)
}

#let _assert-camera-spec(cam-spec) = {
  assert(type(cam-spec) == dictionary, message: "camera-spec must be a dictionary produced by camera-spec(...)")
  let expected-keys = (
    "form",
    "pose",
    "at",
    "orientation",
    "look-at",
    "face",
    "look-at-distance",
    "up",
    "roll",
    "projection",
    "projection-type",
    "fov-x",
    "fov-y",
    "height",
    "width",
    "aspect",
    "near",
    "far",
  )
  let missing = expected-keys.filter(key => key not in cam-spec)
  let unexpected = cam-spec.keys().filter(key => key not in expected-keys)
  assert(missing.len() == 0, message: "camera-spec is missing key(s): " + missing.join(", "))
  assert(unexpected.len() == 0, message: "camera-spec has unexpected key(s): " + unexpected.join(", "))
  assert(cam-spec.form == "camera-spec", message: "camera-spec.form must be \"camera-spec\"")

  if cam-spec.pose != auto { _assert-SE3(cam-spec.pose) }
  if cam-spec.at != auto { _assert-vec3(cam-spec.at) }
  if cam-spec.orientation != auto { _assert-rotation-structure(cam-spec.orientation) }
  if cam-spec.look-at != auto { _assert-vec3(cam-spec.look-at) }
  if cam-spec.face != auto { _assert-face(cam-spec.face) }
  if cam-spec.look-at-distance != auto { _assert-positive-number(cam-spec.look-at-distance, name: "look-at-distance") }
  if cam-spec.up != auto { _assert-vec3(cam-spec.up) }
  if cam-spec.roll != auto { _to-angle(cam-spec.roll, name: "roll") }
  if cam-spec.projection != auto { _assert-projection(cam-spec.projection) }
  if cam-spec.projection-type != auto { _assert-projection-type(cam-spec.projection-type) }
  if cam-spec.fov-x != auto { _assert-fov(cam-spec.fov-x) }
  if cam-spec.fov-y != auto { _assert-fov(cam-spec.fov-y) }
  if cam-spec.height != auto { _assert-positive-number(cam-spec.height, name: "height") }
  if cam-spec.width != auto { _assert-positive-number(cam-spec.width, name: "width") }
  if cam-spec.aspect != auto { _assert-aspect(cam-spec.aspect) }
  if cam-spec.near != auto {
    if cam-spec.projection-type in ("perspective", "autoperspective") {
      _assert-positive-number(cam-spec.near, name: "near")
    } else {
      _assert-nonnegative-number(cam-spec.near, name: "near")
    }
  }
  if cam-spec.far != auto { _assert-positive-number(cam-spec.far, name: "far") }
}

#let _assert-camera-or-camera-spec(cam) = {
  assert(type(cam) == dictionary, message: "expected a camera or camera-spec dictionary")
  assert("form" in cam, message: "camera-like object must include the key \"form\"")
  assert(
    cam.form in ("camera", "camera-spec"),
    message: "expected a camera or camera-spec; got " + repr(cam.form),
  )

  if cam.form == "camera" {
    _assert-camera(cam)
  } else {
    _assert-camera-spec(cam)
  }
}
