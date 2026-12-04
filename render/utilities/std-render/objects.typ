#let _point-render(point) = {
  let (x, y, _) = point.at
  let pen = point.stroke
  let radius = pen.thickness / 2
  let marker = if point.shape in (auto, none) {
    circle(radius: radius, fill: pen.paint)
  } else {
    point.shape
  }
  let tag = point.tag

  // 零尺寸容器以畫布座標為錨點，讓標記與註記一起繪製。
  place(left + top, dx: x, dy: y, box(width: 0pt, height: 0pt)[
    #place(center + horizon, marker)
    #if tag != none {
      place(left + horizon, dx: radius + 3pt, tag)
    }
  ])
}

#let _segment-render(segment) = {
  let start = segment.start.slice(0, 2)
  let end = segment.end.slice(0, 2)
  place(left + top, line(start: start, end: end, stroke: segment.stroke))
  if segment.tag != none {
    let (x, y) = start.zip(end).map(((a, b)) => (a + b) / 2)
    let gap = segment.stroke.thickness / 2 + 3pt
    place(left + top, dx: x, dy: y - gap, box(width: 0pt, height: 0pt)[
      #place(center + bottom, segment.tag)
    ])
  }
}

#let _render-canvas-object(object) = {
  if object.form == "point" {
    _point-render(object)
  } else if object.form == "segment" {
    _segment-render(object)
  } else if object.form == "triangle" {
    place(left + top, polygon(..object.vertices.map(p => p.slice(0, 2)), fill: object.fill, stroke: none))
  } else {
    panic("unsupported canvas object form: " + repr(object.form))
  }
}
