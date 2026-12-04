#import "../../plot/utilities/total-transform.typ": world-to-canvas

#let _point(v1, stroke: auto, shape: auto, render: "2d", tag: none) = (
  // 圖元類型，供後續渲染流程辨識。
  form: "point",
  // 點在世界座標中的位置。
  at: v1,
  stroke: if stroke == auto { auto } else { std.stroke(stroke) }, //直徑
  shape: shape, //標記的形狀
  tag: tag,
  // 保留呼叫者指定的渲染模式，預設為 2d。
  render: render,
)

#let _point-to-canvas(point, cam, camera-rect, xlim, ylim, zlim) = {
  // 先在世界座標中裁切，保留恰好落在世界盒邊界上的點。
  for (coordinate, (lower, upper)) in point.at.zip((xlim, ylim, zlim)) {
    if coordinate < lower or coordinate > upper { return none }
  }

  let at = world-to-canvas(point.at, cam, camera-rect)
  if at == none { return none }
  point.at = at
  point
}