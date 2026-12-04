#import "../../rotation/utilities/rigid-transform.typ": passive-transform-point
#import "../../projection/utilities/transform.typ": project-point
#import "viewport.typ": viewport-point
#import "../../rotation/utilities/validate.typ": _assert-vec3
#import "../../camera/utilities/validate.typ": _assert-camera
#import "validate.typ": _assert-camera-rect

#let world-to-canvas(point, cam, camera-rect) = {
  _assert-vec3(point)
  _assert-camera(cam)
  _assert-camera-rect(camera-rect)

  let point-at-camera-frame = passive-transform-point(cam.pose, point)
  let point-at-ndc = project-point(cam.projection, point-at-camera-frame)
  if point-at-ndc == none { return none }
  let point-at-canvas = viewport-point(camera-rect, point-at-ndc)

  return point-at-canvas
}

