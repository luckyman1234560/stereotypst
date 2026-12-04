#import "../constants.typ": _camera-frame-stroke-default, _canvas-frame-stroke-default

#let _render-camera-rect(camera-rect) = {
  let ((x, y), (width, height)) = camera-rect
  place(left + top, dx: x, dy: y, rect(width: width, height: height, stroke: _camera-frame-stroke-default))
}

#let _render-canvas-rect(width, height) = {
  place(left + top, rect(width: width, height: height, stroke: _canvas-frame-stroke-default))
}

