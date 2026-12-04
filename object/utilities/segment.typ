#import "../../plot/utilities/viewport.typ": viewport-point
#import "../../projection/utilities/transform.typ": _project-clipped-point
#import "../../rotation/utilities/rigid-transform.typ": passive-transform-point

#let _segment(start, end, stroke: auto, tag: none) = (
  form: "segment",
  start: start,
  end: end,
  stroke: if stroke == auto { auto } else { std.stroke(stroke) },
  tag: tag,
)

#let _clip-segment-by-interval(segment, t0, t1) = {
  assert(t0 < t1, message: "internal error: segment subinterval requires t0 < t1")
  let endpoints = segment.start.zip(segment.end)
  let p(t) = endpoints.map(((a, b)) => a + (b - a) * t)
  if t0 != 0 { segment.start = p(t0) }
  if t1 != 1 { segment.end = p(t1) }
  segment
}

#let _clip-segment-to-cuboid(segment, xlim, ylim, zlim) = {
  // 用長方體三軸的參數區間交集裁切線段。
  let t0 = 0
  let t1 = 1
  for (i, (low, high)) in (xlim, ylim, zlim).enumerate() {
    let a = segment.start.at(i)
    let d = segment.end.at(i) - a
    if d == d * 0 {
      if a < low or a > high { return none }
    } else {
      let (u0, u1) = ((low - a) / d, (high - a) / d).sorted()
      t0 = calc.max(t0, u0)
      t1 = calc.min(t1, u1)
      if t0 >= t1 { return none }
    }
  }

  _clip-segment-by-interval(segment, t0, t1)
}

#let _clip-segment-to-world-box(segment, xlim, ylim, zlim) = (
  _clip-segment-to-cuboid(segment, xlim, ylim, zlim)
)

#let _clip-segment-to-frustum(segment, kx, ky, near, far) = {
  // 用透視視錐各平面的半空間裁切線段。
  let planes(p) = {
    let (x, y, z) = p
    let sides = (z - near, z * kx - x, z * kx + x, z * ky - y, z * ky + y)
    sides + if far != float.inf { (far - z,) } else { () }
  }
  let t0 = 0
  let t1 = 1
  for (a, b) in planes(segment.start).zip(planes(segment.end)) {
    if a < 0 and b < 0 { return none }
    if a < 0 { t0 = calc.max(t0, a / (a - b)) }
    if b < 0 { t1 = calc.min(t1, a / (a - b)) }
    if t0 >= t1 { return none }
  }
  _clip-segment-by-interval(segment, t0, t1)
}

// 輸入與輸出都在相機座標中。
#let _clip-segment-to-camera(segment, proj) = {
  if proj.form == "orthographic" {
    _clip-segment-to-cuboid(
      segment,
      (-proj.width / 2, proj.width / 2),
      (-proj.height / 2, proj.height / 2),
      (proj.near, proj.far),
    )
  } else if proj.form == "perspective" {
    _clip-segment-to-frustum(
      segment, calc.tan(proj.fov-x / 2), calc.tan(proj.fov-y / 2), proj.near, proj.far,
    )
  } else {
    panic("unsupported camera projection: " + repr(proj.form))
  }
}

#let _segment-to-canvas(segment, cam, camera-rect, xlim, ylim, zlim) = {
  //先到camera space
  let segment = _clip-segment-to-world-box(segment, xlim, ylim, zlim)
  if segment == none { return none }
  segment.start = passive-transform-point(cam.pose, segment.start)
  segment.end = passive-transform-point(cam.pose, segment.end)

  //再到ndc
  segment = _clip-segment-to-camera(segment, cam.projection)
  if segment == none { return none }

  //再到canvas
  let to-canvas(p) = viewport-point(camera-rect, _project-clipped-point(cam.projection, p))
  segment.start = to-canvas(segment.start)
  segment.end = to-canvas(segment.end)
  segment
}
