#import "../../../object/utilities/point.typ": _point-to-canvas
#import "../../../object/utilities/segment.typ": _segment-to-canvas
#import "../../../object/utilities/triangle.typ": _triangle-to-canvas

#let _world-objects-to-canvas(objects, cam, camera-rect, xlim, ylim, zlim) = (
  objects
    .map(
      object => {
        if object.form == "point" {
          _point-to-canvas(object, cam, camera-rect, xlim, ylim, zlim)
        } else if object.form == "segment" {
          _segment-to-canvas(object, cam, camera-rect, xlim, ylim, zlim)
        } else if object.form == "ray" {
          panic("canvas conversion for ray is not supported yet")
        } else if object.form == "line" {
          panic("canvas conversion for line is not supported yet")
        } else if object.form == "triangle" {
          _triangle-to-canvas(object, cam, camera-rect, xlim, ylim, zlim)
        } else {
          panic("unknown object form: " + repr(object.form))
        }
      },
    )
    .filter(object => object != none)
)
