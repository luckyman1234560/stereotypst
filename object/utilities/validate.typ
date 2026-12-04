#import "../../validate.typ": _is-finite-number

#let _assert-triangle-vertices(vertices) = {
  for vertex in vertices {
    assert(type(vertex) == array and vertex.len() == 3 and vertex.all(_is-finite-number),
      message: "triangle vertices must be vec3 values with finite coordinates")
  }
}

#let _assert-segment-endpoint(value, name) = {
  assert(
    type(value) == array and value.len() == 3 and value.all(_is-finite-number),
    message: "segment " + name + " must be a vec3 with finite coordinates",
  )
}

#let _assert-point-position(at) = {
  assert(type(at) == array and at.len() == 3, message: "point expects a vec3 or three positional coordinates")
  for (axis, coordinate) in ("x", "y", "z").zip(at) {
    assert(_is-finite-number(coordinate), message: "point coordinate " + axis + " must be a finite number")
  }
}

#let _assert-object-stroke(pen, form) = {
  assert(
    pen == auto or type(pen) in (stroke, color, gradient, tiling, length, dictionary),
    message: form + " stroke must be auto, a stroke, a color, a gradient, a tiling, a length, or a dictionary",
  )
}

#let _assert-object-tag(tag, form) = {
  assert(tag == none or type(tag) in (str, content), message: form + " tag must be none, a string, or content")
}

#let _assert-point-style(pen, shape, tag) = {
  _assert-object-stroke(pen, "point")
  assert(shape in (auto, none) or type(shape) == content, message: "point shape must be auto, none, or content")
  _assert-object-tag(tag, "point")
}
