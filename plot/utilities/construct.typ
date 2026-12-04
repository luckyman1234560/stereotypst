#import "validate.typ": _assert-camera-fit, _assert-camera-rect, _assert-length, _assert-lighting, _assert-lim
#import "../../camera/utilities/validate.typ": _assert-camera-or-camera-spec
#import "../../validate.typ": _assert-bool, _assert-positive-number
#import "resolve.typ": _resolve-camera, _resolve-camera-rect, _resolve-canvas-rect
#import "constants.typ": _xlim-default, _ylim-default, _zlim-default
#import "../../validate.typ": _assert-positional-arguments

#let plot(
  width: auto,
  height: auto,
  aspect: auto,
  camera: auto,
  camera-rect: auto,
  camera-fit: "contain",
  xlim: _xlim-default,
  ylim: _ylim-default,
  zlim: _zlim-default,
  render-world-box: true,
  render-camera-rect: false,
  render-canvas-rect: false,
  lighting: auto,
  ..objs,
) = {
  if (width != auto) { _assert-length(width, name: "width") }
  if (height != auto) { _assert-length(height, name: "height") }
  if (aspect != auto) { _assert-positive-number(aspect) }
  if (camera != auto) { _assert-camera-or-camera-spec(camera) }
  if (camera-rect != auto) { _assert-camera-rect(camera-rect) }
  if (camera-fit != auto) { _assert-camera-fit(camera-fit) }
  for lim in (xlim, ylim, zlim) {
    _assert-lim(lim)
  }
  _assert-bool(render-world-box, name: "render-world-box")
  _assert-bool(render-camera-rect, name: "render-camera-frame")
  _assert-bool(render-canvas-rect, name: "render-canvas-frame")
  _assert-lighting(lighting)
  _assert-positional-arguments(objs)

  let (height, width, aspect) = _resolve-canvas-rect(height, width, aspect)

  let resolved-camera = _resolve-camera(camera, xlim, ylim, zlim, height, width, aspect)
  let resolved-camera-rect = _resolve-camera-rect(
    camera-rect,
    camera-fit,
    resolved-camera.projection.aspect,
    height,
    width,
    aspect,
  )

  return (
    form: "plot",
    width: width,
    height: height,
    aspect: aspect,
    camera: resolved-camera,
    camera-rect: resolved-camera-rect,
    xlim: xlim,
    ylim: ylim,
    zlim: zlim,
    render-world-box: render-world-box,
    render-camera-frame: render-camera-rect,
    render-canvas-frame: render-canvas-rect,
    lighting: lighting,
    objects: objs.pos(),
  )
}
