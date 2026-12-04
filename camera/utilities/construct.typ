#import "validate.typ": _assert-face, _assert-projection-type
#import "../../validate.typ": _assert-nonnegative-number, _assert-positive-number
#import "../../rotation/utilities/validate.typ": (
  _assert-SE3, _assert-rotation-structure, _assert-vec3, _is-angle, _is-vec3,
)
#import "../../rotation/utilities/angles.typ": _to-angle
#import "../../projection/utilities/validate.typ": _assert-aspect, _assert-fov, _assert-projection
#import "orientation.typ": _face-vector


// Right-handed camera coordinates: +x right, +y down, +z forward.
// Lowest-level canonical constructor. No auto survives this boundary.
#let camera(pose, look-at-distance, projection) = {
  _assert-SE3(pose)
  _assert-positive-number(look-at-distance)
  _assert-projection(projection)
  return (
    form: "camera",
    pose: pose,
    look-at-distance: look-at-distance,
    projection: projection,
  )
}

/*
1. pose, is a SE(3)
  pose: auto,
step-by-step decision
(1) position
  at: auto,
(2) orientation, is a rotation
  orientation: auto,
step-by-step decision
 determine face and look-at-distance at the same time
  look-at: auto,
 determine respectively
  face: auto,
  look-at-distance: auto,
 determine roll
  up: auto,
  roll: auto,
2. projection
  projection: auto,
step-by-step decision
  projection-type: "autoperspective",
(1) perspective
  fov-x: auto,
  fov-y: auto,
(2) perspective
  height: auto,
  width: auto,
(3) common
  aspect: auto,
  near: auto,
  far: auto, 
*/
#let camera-spec(
  pose: auto,
  at: auto,
  orientation: auto,
  look-at: auto,
  face: auto,
  look-at-distance: auto,
  up: auto,
  roll: auto,
  projection: auto,
  projection-type: auto,
  fov-x: auto,
  fov-y: auto,
  height: auto,
  width: auto,
  aspect: auto,
  near: auto,
  far: auto,
) = {
  {
    if (pose != auto) { _assert-SE3(pose) }
    if (at != auto) { _assert-vec3(at) }
    if (orientation != auto) { _assert-rotation-structure(orientation) }
    if (look-at != auto) { _assert-vec3(look-at) }
    if (face != auto) { face = _face-vector(face) }
    if (look-at-distance != auto) { _assert-positive-number(look-at-distance, name: "look-at-distance") }
    if (up != auto) { _assert-vec3(up) }
    if (roll != auto) { roll = _to-angle(roll) }
    if (projection != auto) { _assert-projection(projection) }
    if (projection-type != auto) { _assert-projection-type(projection-type) }
    if (fov-x != auto) { _assert-fov(fov-x) }
    if (fov-y != auto) { _assert-fov(fov-y) }
    if (height != auto) { _assert-positive-number(height, name: "height") }
    if (width != auto) { _assert-positive-number(width, name: "width") }
    if (aspect != auto) { _assert-aspect(aspect) }
    if (near != auto) {
      if projection-type == "orthographic" {
        _assert-nonnegative-number(near)
      } else {
        _assert-positive-number(near)
      }
    }
    if (far != auto) { _assert-positive-number(far) }
  }
  return (
    form: "camera-spec",
    pose: pose,
    at: at,
    orientation: orientation,
    look-at: look-at,
    face: face,
    look-at-distance: look-at-distance,
    up: up,
    roll: roll,
    projection: projection,
    projection-type: projection-type,
    fov-x: fov-x,
    fov-y: fov-y,
    height: height,
    width: width,
    aspect: aspect,
    near: near,
    far: far,
  )
}


