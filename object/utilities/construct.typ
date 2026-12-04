#import "../../validate.typ": _assert-positional-arguments
#import "point.typ": _point
#import "segment.typ": _segment
#import "validate.typ": _assert-point-position, _assert-point-style, _assert-segment-endpoint, _assert-object-stroke, _assert-object-tag
#import "validate.typ": _assert-triangle-vertices

#let point(stroke: auto, shape: auto, tag: none, ..coordinates) = {
  _assert-positional-arguments(coordinates)
  let values = coordinates.pos()
  let at = if values.len() == 1 { values.first() } else { values }
  _assert-point-position(at)
  _assert-point-style(stroke, shape, tag)
  _point(at, stroke: stroke, shape: shape, tag: tag)
}

#let segment(start, end, stroke: auto, tag: none) = {
  _assert-segment-endpoint(start, "start")
  _assert-segment-endpoint(end, "end")
  _assert-object-stroke(stroke, "segment")
  _assert-object-tag(tag, "segment")
  _segment(start, end, stroke: stroke, tag: tag)
}

#let triangle(a, b, c, fill: black) = {
  _assert-triangle-vertices((a, b, c))
  (form: "triangle", vertices: (a, b, c), fill: fill)
}
