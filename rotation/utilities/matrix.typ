

#let _3x3-det(mat) = {
  let det = 0
  for i in (0, 1, 2) {
    for j in (0, 1, 2).filter(it => it != i) {
      for k in (0, 1, 2).filter(it => it != i and it != j) {
        det += mat.at(0).at(i) * mat.at(1).at(j) * mat.at(2).at(k) * ((i - j) * (k - j) * (i - k) / 2)
      }
    }
  }
  return det
}
