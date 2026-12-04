#import "validate.typ": _assert-array-with-2-lengths, _assert-camera-rect
#let camera-rect(startx, starty, dx, dy) = {
  let start = (startx, starty)
  let size = (dx, dy)
  _assert-array-with-2-lengths(start, name: ("startx", "starty"))
  _assert-array-with-2-lengths(size, name: ("dx", "dy"))
  let rect = (start, size)
  _assert-camera-rect(rect)
  return rect
}
