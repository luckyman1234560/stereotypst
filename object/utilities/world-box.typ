#import "segment.typ": _segment

// 世界盒是由十二個世界座標線段組成的複合圖元。
#let _world-box(xlim, ylim, zlim) = {
  let limits = (xlim, ylim, zlim)
  range(3).map(axis => {
    let (u, v) = range(3).filter(i => i != axis)
    limits.at(u).map(a => limits.at(v).map(b => {
      let start = (0, 0, 0)
      start.at(axis) = limits.at(axis).first()
      start.at(u) = a
      start.at(v) = b
      let end = start
      end.at(axis) = limits.at(axis).last()
      _segment(start, end, stroke: gray + 0.5pt)
    }))
  }).flatten()
}
