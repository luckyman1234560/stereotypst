#import "../../../object/utilities/segment.typ": _clip-segment-by-interval
#import "../constants.typ": _clip-threshold, _cycle-split-padding-scale, _max-visibility-iterations, _render-threshold

// MARK: pairwise coverage analysis
//
// Results:
//   none
//   (form: "ordered", coverer: 0 or 1, at: (parameter-on-obj0, parameter-on-obj1))
//   (form: "split", target: 0 or 1, at: (parameter, ...), parts: (...))
//
// A smaller depth value is nearer. Equal depth means that neither object is a
// strict coverer, so it must not introduce an edge into the occlusion graph.

#let _depth-coverer(depth0, depth1, epsilon) = {
  let threshold = epsilon * calc.max(1, calc.abs(depth0), calc.abs(depth1))
  if depth0 < depth1 - threshold { return 0 }
  if depth1 < depth0 - threshold { return 1 }
  none
}

#let point-point-covers(point0, point1, epsilon: _clip-threshold) = {
  let (x0, y0, z0) = point0.at
  let (x1, y1, z1) = point1.at
  let dx = x0.pt() - x1.pt()
  let dy = y0.pt() - y1.pt()
  let radius = ((point0.stroke.thickness + point1.stroke.thickness) / 2 + _render-threshold).pt()

  if dx * dx + dy * dy > radius * radius { return none }
  let coverer = _depth-coverer(z0, z1, epsilon)
  if coverer == none { return none }
  (form: "ordered", coverer: coverer, at: (none, none))
}

#let segment-point-covers(segment, point, epsilon: _clip-threshold) = {
  let (x0-raw, y0-raw, z0) = segment.start
  let (x1-raw, y1-raw, z1) = segment.end
  let (px-raw, py-raw, pz) = point.at

  let x0 = x0-raw.pt()
  let y0 = y0-raw.pt()
  let x1 = x1-raw.pt()
  let y1 = y1-raw.pt()
  let px = px-raw.pt()
  let py = py-raw.pt()
  let dx = x1 - x0
  let dy = y1 - y0
  let wx = x0 - px
  let wy = y0 - py
  let radius = ((segment.stroke.thickness + point.stroke.thickness) / 2 + _render-threshold).pt()

  // |(x0,y0) + s(dx,dy) - (px,py)|^2 <= radius^2.
  let a = dx * dx + dy * dy
  let b = 2 * (wx * dx + wy * dy)
  let c = wx * wx + wy * wy - radius * radius
  let discriminant = b * b - 4 * a * c
  let discriminant-scale = calc.max(1, calc.abs(b * b), calc.abs(4 * a * c))

  if discriminant < -epsilon * discriminant-scale { return none }
  discriminant = calc.max(0, discriminant)

  let root = calc.sqrt(discriminant)
  let s0 = (-b - root) / (2 * a)
  let s1 = (-b + root) / (2 * a)
  let s-enter = calc.max(0, calc.min(s0, s1))
  let s-exit = calc.min(1, calc.max(s0, s1))

  if s-enter > s-exit + epsilon { return none }

  let dz = z1 - z0
  let s-mid = (s-enter + s-exit) / 2

  if calc.abs(dz) <= epsilon {
    let coverer = _depth-coverer(z0, pz, epsilon)
    if coverer == none { return none }
    return (form: "ordered", coverer: coverer, at: (s-mid, none))
  }

  let s-cross = (pz - z0) / dz

  if s-cross <= s-enter + epsilon or s-cross >= s-exit - epsilon {
    let z-mid = z0 + dz * s-mid
    let coverer = _depth-coverer(z-mid, pz, epsilon)
    if coverer == none { return none }
    return (form: "ordered", coverer: coverer, at: (s-mid, none))
  }

  let s-before = (s-enter + s-cross) / 2
  let s-after = (s-cross + s-exit) / 2
  let z-before = z0 + dz * s-before
  let z-after = z0 + dz * s-after

  (
    form: "split",
    target: 0,
    at: (s-cross,),
    parts: (
      (range: (s-enter, s-cross), coverer: if z-before < pz - epsilon { 0 } else { 1 }),
      (range: (s-cross, s-exit), coverer: if z-after < pz - epsilon { 0 } else { 1 }),
    ),
  )
}

#let segment-segment-covers(segment0, segment1, epsilon: _clip-threshold) = {
  // 筆畫矩形使用中心線參數及橫向筆畫距離。
  let strip(segment) = {
    let (x, y, z) = segment.start
    let (dx, dy) = ((segment.end.at(0) - x).pt(), (segment.end.at(1) - y).pt())
    let length = calc.sqrt(dx * dx + dy * dy)
    (x: x.pt(), y: y.pt(), ux: dx / length, uy: dy / length, length: length,
      z: z, dz: segment.end.at(2) - z, radius: segment.stroke.thickness.pt() / 2)
  }
  let (a, b) = (segment0, segment1).map(strip)
  let along(r, (x, y)) = (x - r.x) * r.ux + (y - r.y) * r.uy
  let across(r, (x, y)) = (y - r.y) * r.ux - (x - r.x) * r.uy
  let polygon = ((0, -a.radius), (a.length, -a.radius), (a.length, a.radius), (0, a.radius))
    .map(((x, y)) => (a.x + x * a.ux - y * a.uy, a.y + x * a.uy + y * a.ux))
  let lerp(p, q, t) = p.zip(q).map(((x, y)) => x + (y - x) * t)
  for distance in (p => along(b, p), p => b.length - along(b, p),
    p => b.radius + across(b, p), p => b.radius - across(b, p)) {
    if polygon == () { return none }
    polygon = (polygon.slice(1) + (polygon.first(),)).zip(polygon).map(((q, p)) => {
      let (u, v) = (distance(p), distance(q))
      let vertices = if u >= -epsilon { (p,) } else { () }
      if (u < -epsilon) != (v < -epsilon) { vertices.push(lerp(p, q, u / (u - v))) }
      vertices
    }).fold((), (acc, vertices) => acc + vertices)
  }
  if polygon == () { return none }

  let parameters(p) = (a, b).map(r => calc.max(0, calc.min(1, along(r, p) / r.length)))
  let dz(p) = { let (s, t) = parameters(p); a.z + a.dz * s - b.z - b.dz * t }
  let differences = polygon.map(dz)
  let (low, high) = (calc.min(..differences), calc.max(..differences))
  let tolerance = epsilon * calc.max(1, calc.abs(a.z), calc.abs(b.z), calc.abs(a.z + a.dz), calc.abs(b.z + b.dz))
  if low < -tolerance and high > tolerance {
    let roots = polygon.zip(polygon.slice(1) + (polygon.first(),)).map(((p, q)) => {
      let (u, v) = (dz(p), dz(q))
      if calc.abs(u) <= tolerance { (parameters(p),) }
      else if u * v < 0 { (parameters(lerp(p, q, u / (u - v))),) } else { () }
    }).fold((), (acc, vertices) => acc + vertices)
    let targets = (0, 1).sorted(key: i => {
      let r = (a, b).at(i)
      -calc.abs(r.dz) / r.length
    })
    for target in targets {
      let r = (a, b).at(target)
      let cuts = roots.map(ts => ts.at(target)).sorted()
      let t = cuts.find(t => t * r.length > _render-threshold.pt()
        and (1 - t) * r.length > _render-threshold.pt())
      if t != none { return (form: "split", target: target, at: (t,)) }
    }
  }
  let coverer = _depth-coverer(low + high, 0, epsilon)
  if coverer == none { return none }
  let center = (0, 1).map(i => polygon.map(p => p.at(i)).sum() / polygon.len())
  (form: "ordered", coverer: coverer, at: parameters(center))
}

#let covers(obj0, obj1, epsilon: _clip-threshold) = {
  if obj0.form == "point" and obj1.form == "point" {
    return point-point-covers(obj0, obj1, epsilon: epsilon)
  }

  if obj0.form == "segment" and obj1.form == "point" {
    return segment-point-covers(obj0, obj1, epsilon: epsilon)
  }

  if obj0.form == "point" and obj1.form == "segment" {
    let result = segment-point-covers(obj1, obj0, epsilon: epsilon)
    if result == none { return none }

    if result.form == "ordered" {
      return (form: "ordered", coverer: 1 - result.coverer, at: (result.at.at(1), result.at.at(0)))
    }

    return (
      form: "split",
      target: 1,
      at: result.at,
      parts: result.parts.map(part => (range: part.range, coverer: 1 - part.coverer)),
    )
  }

  if obj0.form == "segment" and obj1.form == "segment" {
    return segment-segment-covers(obj0, obj1, epsilon: epsilon)
  }

  panic("unsupported coverage pair: " + repr((obj0.form, obj1.form)))
}


#let _canvas-segment-is-degenerate(segment) = {
  segment.start.zip(segment.end).slice(0, 2).all(((x0, x1)) => calc.abs(x1 - x0) < _render-threshold)
}


#let _canvas-segment-length(segment) = {
  let dx = segment.end.at(0).pt() - segment.start.at(0).pt()
  let dy = segment.end.at(1).pt() - segment.start.at(1).pt()
  calc.sqrt(dx * dx + dy * dy)
}


#let _valid-canvas-split(segment, t) = (
  _clip-threshold < t
    and t < 1 - _clip-threshold
    and not _canvas-segment-is-degenerate(_clip-segment-by-interval(segment, 0, t))
    and not _canvas-segment-is-degenerate(_clip-segment-by-interval(segment, t, 1))
)

#let _coverage-pair(a, b, i, j) = {
  if (
    (a.form == "segment" and _canvas-segment-is-degenerate(a))
      or (b.form == "segment" and _canvas-segment-is-degenerate(b))
  ) { return none }
  let relation = covers(a, b)
  if relation == none { return none }
  if relation.form == "split" {
    let target = if relation.target == 0 { i } else { j }
    let segment = if relation.target == 0 { a } else { b }
    let t = relation.at.first()
    if not _valid-canvas-split(segment, t) { return none }
    return (pair: (i, j), split: (target: target, parameter: t))
  }
  let (back, front) = if relation.coverer == 0 { (1, 0) } else { (0, 1) }
  let pair = (i, j)
  (
    pair: pair,
    split: none,
    from: pair.at(back),
    to: pair.at(front),
    from-param: relation.at.at(back),
    to-param: relation.at.at(front),
  )
}

#let _topological-order(count, edges) = {
  let incoming = ((),) * count
  let outgoing = ((),) * count
  for edge in edges {
    incoming.at(edge.to).push(edge.from)
    outgoing.at(edge.from).push(edge.to)
  }
  let indegrees = incoming.map(nodes => nodes.len())
  let order = range(count).filter(i => indegrees.at(i) == 0)
  let cursor = 0
  while cursor < order.len() {
    for next in outgoing.at(order.at(cursor)) {
      indegrees.at(next) -= 1
      if indegrees.at(next) == 0 { order.push(next) }
    }
    cursor += 1
  }
  if order.len() == count { return (order: order, cycle: none) }

  // 剩餘節點向前追溯入邊，直到遇到重複節點。
  let node = indegrees.position(n => n > 0)
  let path = ()
  while node not in path {
    path.push(node)
    node = incoming.at(node).find(i => indegrees.at(i) > 0)
  }
  (order: order, cycle: (path.slice(path.position(i => i == node)) + (node,)).rev())
}

#let _cycle-split-request(objects, edges, cycle) = {
  for i in range(cycle.len() - 1) {
    let previous = cycle.at(calc.rem-euclid(i - 1, cycle.len() - 1))
    let node = cycle.at(i)
    let next = cycle.at(i + 1)

    if objects.at(node).form != "segment" { continue }

    let incoming = none
    let outgoing = none

    for edge in edges {
      if edge.from == previous and edge.to == node { incoming = edge }
      if edge.from == node and edge.to == next { outgoing = edge }
    }

    if incoming == none or outgoing == none { continue }
    if incoming.to-param == none or outgoing.from-param == none { continue }

    let parameter0 = incoming.to-param
    let parameter1 = outgoing.from-param
    let segment = objects.at(node)
    let segment-length = _canvas-segment-length(segment)
    if segment-length <= _render-threshold.pt() { continue }

    // `next` covers this segment at parameter1. Move the cut from that
    // coverage point toward parameter0 by at least the coverer's stroke width,
    // so the newly created endpoint is not left directly on the crossing.
    let coverer = objects.at(next)
    let padding = _cycle-split-padding-scale * coverer.stroke.thickness.pt() / segment-length
    let direction = if parameter0 < parameter1 { -1 } else { 1 }
    let parameter = parameter1 + direction * padding
    let lower = calc.min(parameter0, parameter1)
    let upper = calc.max(parameter0, parameter1)

    if parameter <= lower + _clip-threshold or parameter >= upper - _clip-threshold { continue }
    if not _valid-canvas-split(segment, parameter) { continue }
    return (target: node, parameter: parameter)
  }

  none
}


// 保留兩端皆未改變的配對，只更新被替換片段與新片段的關係。
#let _update-coverage(objects, relations, target, appended) = {
  let unchanged = relations.filter(relation => target not in relation.pair)
  for i in range(appended) {
    if i == target { continue }
    let (a, b) = (i, target).sorted()
    unchanged.push(_coverage-pair(objects.at(a), objects.at(b), a, b))
  }
  for i in range(appended) {
    unchanged.push(_coverage-pair(objects.at(i), objects.at(appended), i, appended))
  }
  unchanged.filter(relation => relation != none)
}

#let _occlusion-fallback(objects, relations) = {
  let edges = relations.filter(relation => relation.split == none)
  let result = _topological-order(objects.len(), edges)
  let pending = relations.filter(relation => relation.split != none).map(relation => relation.split.target)
  let affected = pending + if result.cycle == none { () } else { result.cycle }
  let icon = box(width: 12pt, height: 11pt)[
    #place(left + top, polygon((6pt, 0pt), (12pt, 11pt), (0pt, 11pt), fill: yellow, stroke: none))
    #place(center + horizon, dy: 1pt, text(size: 8pt, fill: black, weight: "bold")[!])
  ]
  let warning = icon + h(3pt) + text(size: 8pt)[Try thinner stroke]
  let order = result.order + range(objects.len()).filter(i => i not in result.order)
  order.map(i => {
    let object = objects.at(i)
    if object.form == "segment" and i in affected {
      object.tag = if object.tag == none { warning } else { object.tag + h(2pt) + warning }
    }
    object
  })
}

#let _sort-canvas-objects(objects) = {
  if objects.len() == 1 and objects.first().form == "triangle" { return objects }
  if objects.all(object => object.form == "point") {
    return objects.sorted(key: point => -point.at.at(2))
  }

  let relations = range(objects.len())
    .map(
      i => range(i + 1, objects.len()).map(
        j => _coverage-pair(objects.at(i), objects.at(j), i, j),
      ),
    )
    .flatten()
    .filter(relation => relation != none)

  for iteration in range(_max-visibility-iterations + 1) {
    let request = relations.find(relation => relation.split != none)
    let split = if request != none {
      request.split
    } else {
      let order = _topological-order(objects.len(), relations)
      if order.cycle == none { return order.order.map(i => objects.at(i)) }
      _cycle-split-request(objects, relations, order.cycle)
    }
    if split == none or iteration == _max-visibility-iterations {
      return _occlusion-fallback(objects, relations)
    }

    let segment = objects.at(split.target)
    let appended = objects.len()
    objects.at(split.target) = _clip-segment-by-interval(segment, 0, split.parameter)
    objects.push(_clip-segment-by-interval(segment, split.parameter, 1))
    relations = _update-coverage(objects, relations, split.target, appended)
  }
}
