#import "../../rotation/utilities/angles.typ": _to-angle
#import "../../rotation/utilities/axis-angle.typ": Rz
#import "../../rotation/utilities/rot-mat.typ": rot-mat
#import "../../rotation/utilities/rotation-ops.typ": rotmul
#import "../../rotation/utilities/rotation-action.typ": rotate-vector
#import "../../rotation/utilities/validate.typ": _assert-vec3, _is-vec3
#import "../../rotation/utilities/vec3.typ": vec3, vec3-cross, vec3-norm, vec3-normalize, vec3-sub
#import "../../validate.typ": _assert-positive-number
#import "constants.typ": _parallel-threshold, _roll-default, _up-default, _up-default-alt
#import "validate.typ": _assert-face, _assert-transverse-norm
#import "../../rotation/rotation.typ": euler




#let _face-vector(face) = {
  _assert-face(face)
  if _is-vec3(face) { return vec3-normalize(face) }
  let az = _to-angle(face.az, name: "face.az")
  let pol = _to-angle(face.pol, name: "face.pol")
  return vec3(
    calc.sin(pol) * calc.cos(az),
    calc.sin(pol) * calc.sin(az),
    calc.cos(pol),
  )
}

//輸入face, 輸出rotation
#let _face-orientation(face, up: auto, roll: auto) = {
  face = _face-vector(face)
  if up == auto {
    up = if vec3-norm(vec3-cross(face, _up-default)) > _parallel-threshold {
      _up-default
    } else {
      _up-default-alt
    }
  }
  if roll == auto { roll = _roll-default }
  _assert-vec3(up)
  roll = _to-angle(roll, name: "roll")

  // Zero-roll camera basis. The returned orientation below applies roll to
  // these two transverse axes; only the local +z/face axis stays fixed.
  // 朝右方：roll 前的相機局部 +x。
  let right-raw = vec3-cross(face, up)
  _assert-transverse-norm(vec3-norm(right-raw))
  let right-noroll = vec3-normalize(right-raw)
  // 朝下方：roll 前的相機局部 +y。
  let down-noroll = vec3-normalize(
    vec3-cross(face, right-noroll),
  )

  // Columns are camera basis vectors expressed in world coordinates.
  // base itself is the noroll orientation.
  let base = rot-mat(
    (right-noroll.at(0), down-noroll.at(0), face.at(0)),
    (right-noroll.at(1), down-noroll.at(1), face.at(1)),
    (right-noroll.at(2), down-noroll.at(2), face.at(2)),
  )
  // Composition acts on a camera-local vector from right to left:
  // first roll around local +z, then map the rolled basis into world space.
  return rotmul(base, Rz(roll))
}


#let _face-from-orientation(orientation) = {
  rotate-vector(orientation, vec3(0, 0, 1))
}
