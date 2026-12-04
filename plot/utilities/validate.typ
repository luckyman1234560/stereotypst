#let _assert-camera-fit(fit) = {
  assert(fit in ("contain", "cover"), message: "camera-fit must be \"contain\" or \"cover\"")
}

#let _assert-length(l, name: "") = {
  assert(type(l) == length, message: "expected length" + if (name != "") { ": " + name })
}

#let _assert-array-with-2-lengths(point, name: ("", "")) = {
  assert(type(point) == array, message: "")
  assert(point.len() == 2, message: "")
  assert(type(point.at(0)) == length, message: "")
  assert(type(point.at(1)) == length, message: "")
}


#let _assert-array-with-2-lengths(point, name: ("first item", "second item")) = {
  let (first-name, second-name) = name

  assert(
    type(point) == array,
    message: "expected an array (" + first-name + ", " + second-name + ")",
  )
  assert(
    point.len() == 2,
    message: "expected exactly 2 items (" + first-name + ", " + second-name + "), got " + str(point.len()),
  )

  let (first, second) = point
  _assert-length(first, name: first-name)
  _assert-length(second, name: second-name)
}

#let _assert-camera-rect(rect) = {
  assert(type(rect) == array)
  assert(rect.len() == 2)

  let (start, size) = rect

  _assert-array-with-2-lengths(start, name: ("startx", "starty"))
  _assert-array-with-2-lengths(size, name: ("dx", "dy"))

  assert(size.all(value => value > 0pt))
}


#let _assert-lim(lim) = {
  assert(type(lim) == array, message: "limit must be a 2-item array like (min, max)")
  assert(lim.len() == 2, message: "limit must contain exactly two values: (min, max)")
  assert(lim.all(value => type(value) in (int, float)), message: "limit values must be numeric")
  assert(lim.first() < lim.last(), message: "limit must satisfy min < max")
}

#let _assert-lighting(lighting) = {
  assert(lighting in (auto, none), message: "Lighting has not been supported yet.")
}


#import "../../camera/utilities/validate.typ": _assert-camera
#import "../../validate.typ": _assert-bool, _assert-positive-number

#let _assert-plot(value) = {
  assert(
    type(value) == dictionary,
    message: "expected a value produced by plot(...)",
  )

  let expected-keys = (
    "form",
    "width",
    "height",
    "aspect",
    "camera",
    "camera-rect",
    "xlim",
    "ylim",
    "zlim",
    "render-world-box",
    "render-camera-frame",
    "render-canvas-frame",
    "lighting",
    "objects",
  )
  let missing = expected-keys.filter(key => key not in value)
  let unexpected = value.keys().filter(key => key not in expected-keys)

  assert(missing.len() == 0, message: "plot is missing key(s): " + missing.join(", "))
  assert(unexpected.len() == 0, message: "plot has unexpected key(s): " + unexpected.join(", "))
  assert(value.form == "plot", message: "plot.form must be \"plot\"")

  _assert-length(value.width, name: "width")
  _assert-length(value.height, name: "height")
  _assert-positive-number(value.aspect, name: "aspect")
  _assert-camera(value.camera)
  _assert-camera-rect(value.camera-rect)

  for lim in (value.xlim, value.ylim, value.zlim) {
    _assert-lim(lim)
  }

  _assert-bool(value.render-world-box, name: "render-world-box")
  _assert-bool(value.render-camera-frame, name: "render-camera-frame")
  _assert-bool(value.render-canvas-frame, name: "render-canvas-frame")
  _assert-lighting(value.lighting)
  assert(type(value.objects) == array, message: "plot.objects must be an array")
}
