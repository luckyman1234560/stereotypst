#import "../../plot/utilities/viewport.typ": viewport-point
#import "../../projection/utilities/transform.typ": _project-clipped-point
#import "../../rotation/utilities/rigid-transform.typ": passive-transform-point

#let _clip-face(vertices, planes) = {
  for distance in planes {
    if vertices.len() < 3 { return () }
    let next = ()
    for (a, b) in vertices.zip(vertices.slice(1) + (vertices.first(),)) {
      let (da, db) = (distance(a), distance(b))
      if (da > 0 and db < 0) or (da < 0 and db > 0) {
        next.push(a.zip(b).map(((x, y)) => x + (y - x) * da / (da - db)))
      }
      if db >= 0 { next.push(b) }
    }
    vertices = next
  }
  vertices
}

#let _triangle-to-canvas(object, cam, rect, xlim, ylim, zlim) = {
  let box-planes = (xlim, ylim, zlim).enumerate().map(((i, (low, high))) => (
    p => p.at(i) - low, p => high - p.at(i),
  )).flatten()
  let vertices = _clip-face(object.vertices, box-planes).map(p => passive-transform-point(cam.pose, p))
  let proj = cam.projection
  let planes = (p => p.at(2) - proj.near,)
  if proj.far != float.inf { planes.push(p => proj.far - p.at(2)) }
  let half-size(p, i) = if proj.form == "perspective" {
    p.at(2) * calc.tan((proj.fov-x, proj.fov-y).at(i) / 2)
  } else { (proj.width, proj.height).at(i) / 2 }
  for i in range(2) {
    planes += (p => half-size(p, i) - p.at(i), p => half-size(p, i) + p.at(i))
  }
  vertices = _clip-face(vertices, planes)
  if vertices.len() < 3 { return none }
  object.vertices = vertices.map(p => viewport-point(rect, _project-clipped-point(proj, p)))
  object
}
