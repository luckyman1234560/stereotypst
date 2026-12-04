#import "../../../object/utilities/segment.typ": _clip-segment-to-cuboid

#let _clip-canvas-objects(objects, width, height) = objects.map(object => {
  if width.em != 0 or height.em != 0 { return object }
  if object.form == "triangle" { return object }
  // 自訂內容可能伸出圖元本身，交給最後的畫布裁切。
  if object.tag != none { return object }
  let pen = object.stroke
  if pen.thickness.em != 0 { return object }
  if object.form == "point" {
    if object.shape not in (auto, none) { return object }
    let (x, y, _) = object.at
    if x.em != 0 or y.em != 0 { return object }
    let r = pen.thickness / 2
    if x + r < 0pt or x - r > width or y + r < 0pt or y - r > height { return none }
    return object
  }
  // 留出完整線帽的空間，讓新端點落在畫布外。
  if (object.start.slice(0, 2) + object.end.slice(0, 2)).any(p => p.em != 0) { return object }
  let margin = pen.thickness + 1pt
  let clipped = _clip-segment-to-cuboid(
    object, (-margin, width + margin), (-margin, height + margin), (-float.inf, float.inf),
  )
  if clipped != none and pen.dash not in (auto, none) { object } else { clipped }
}).filter(object => object != none)
