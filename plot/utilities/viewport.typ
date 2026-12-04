#let viewport-point(camera-rect, projected-point) = {
  let ((startx, starty), (width, height)) = camera-rect
  let (x-ndc, y-ndc, depth) = projected-point

  (
    startx + (x-ndc + 1) / 2 * width,
    starty + (y-ndc + 1) / 2 * height,
    depth,
  )
}
