#import "../constants.typ": _stroke-default

// 維護提醒：Typst 更新 stroke 行為時，請核對欄位、輸入轉換及 auto 繼承規則，並同步調整此函式。
// 由左到右套用筆畫。後面的明確值覆蓋前值，auto 則繼承。
#let _combine-stroke(..strokes) = {
  let combined = std.stroke()
  for value in strokes.pos() {
    if value == auto { continue }
    let next = std.stroke(value)
    let inherit(value, fallback) = if value == auto { fallback } else { value }
    combined = std.stroke(
      paint: inherit(next.paint, combined.paint),
      thickness: inherit(next.thickness, combined.thickness),
      cap: inherit(next.cap, combined.cap),
      join: inherit(next.join, combined.join),
      dash: inherit(next.dash, combined.dash),
      miter-limit: inherit(next.miter-limit, combined.miter-limit),
    )
  }
  combined
}

#let _resolve-canvas-stroke(object) = {
  let form = object.form
  if form == "triangle" { return object }
  if form not in _stroke-default { panic("unsupported canvas object form: " + repr(form)) }
  object.stroke = _combine-stroke(_stroke-default.at(form), object.stroke)
  object
}



