#import "axis-angle.typ": axis-angle, axis-angle-id, sph-axis-angle
#import "constants.typ": extrinsic
#import "euler.typ": euler, euler-frame-converter
#import "quat-ops.typ": quatmul, quatnormalize
#import "quat.typ": quat
#import "rot-mat.typ": rot-mat
#import "validate.typ": _assert-frame, _assert-order, _assert-rotation-structure

#let _rot-mat-to-quat(rot) = {
  _assert-rotation-structure(rot, expected-form: "rot-mat")
  let R = rot.mat
  let R11 = R.at(0).at(0)
  let R12 = R.at(0).at(1)
  let R13 = R.at(0).at(2)
  let R21 = R.at(1).at(0)
  let R22 = R.at(1).at(1)
  let R23 = R.at(1).at(2)
  let R31 = R.at(2).at(0)
  let R32 = R.at(2).at(1)
  let R33 = R.at(2).at(2)

  let tr = R11 + R22 + R33
  let w
  let x
  let y
  let z

  import calc: *
  if tr > 0 {
    let s = 2 * sqrt(tr + 1)
    w = s / 4
    x = (R32 - R23) / s
    y = (R13 - R31) / s
    z = (R21 - R12) / s
  } else if R11 >= R22 and R11 >= R33 {
    let s = 2 * sqrt(1 + R11 - R22 - R33)
    w = (R32 - R23) / s
    x = s / 4
    y = (R12 + R21) / s
    z = (R13 + R31) / s
  } else if R22 >= R33 {
    let s = 2 * sqrt(1 + R22 - R11 - R33)
    w = (R13 - R31) / s
    x = (R12 + R21) / s
    y = s / 4
    z = (R23 + R32) / s
  } else {
    let s = 2 * sqrt(1 + R33 - R11 - R22)
    w = (R21 - R12) / s
    x = (R13 + R31) / s
    y = (R23 + R32) / s
    z = s / 4
  }
  return quat(w, x, y, z)
}

#let to-quat(rot) = {
  _assert-rotation-structure(rot)
  let q
  if rot.form == "quat" {
    q = quatnormalize(rot)
  } else if rot.form == "axis-angle" {
    let norm = calc.sqrt(rot.x * rot.x + rot.y * rot.y + rot.z * rot.z)
    rot.x /= norm
    rot.y /= norm
    rot.z /= norm
    q = quat(
      calc.cos(rot.theta / 2),
      calc.sin(rot.theta / 2) * rot.x,
      calc.sin(rot.theta / 2) * rot.y,
      calc.sin(rot.theta / 2) * rot.z,
    )
  } else if rot.form == "sph-axis-angle" {
    q = quat(
      calc.cos(rot.theta / 2),
      calc.sin(rot.theta / 2) * calc.cos(rot.az) * calc.sin(rot.pol),
      calc.sin(rot.theta / 2) * calc.sin(rot.az) * calc.sin(rot.pol),
      calc.sin(rot.theta / 2) * calc.cos(rot.pol),
    )
  } else if rot.form == "rot-mat" {
    q = _rot-mat-to-quat(rot)
  } else {
    // rot.form == "euler"
    rot = euler-frame-converter(rot, "extrinsic")
    let R((axis, theta)) = to-quat((
      form: "axis-angle",
      .."xyz".clusters().map(it => (it, int(it == axis))).to-dict(),
      theta: theta,
    ))

    q = quatmul(..rot.order.rev().clusters().zip(rot.angles.rev()).map(R))
  }
  let norm = calc.sqrt(q.w * q.w + q.x * q.x + q.y * q.y + q.z * q.z)
  q.w /= norm
  q.x /= norm
  q.y /= norm
  q.z /= norm
  return q
}

#let to-axis-angle(rot) = {
  import calc: *
  _assert-rotation-structure(rot)
  if rot.form == "axis-angle" {
    return rot
  } else if rot.form == "sph-axis-angle" {
    return axis-angle(sin(rot.pol) * cos(rot.az), sin(rot.pol) * sin(rot.az), cos(rot.pol), rot.theta)
  }
  rot = to-quat(rot)

  let w = calc.clamp(rot.w, -1, 1)
  let theta = 2 * calc.acos(w)
  let s = calc.sqrt(1 - w * w)

  let epsilon = 1e-15
  if s < epsilon {
    return axis-angle-id
  } else {
    return axis-angle(rot.x / s, rot.y / s, rot.z / s, theta)
  }
}

#let to-sph-axis-angle(rot) = {
  _assert-rotation-structure(rot)
  if rot.form == "sph-axis-angle" {
    return rot
  }
  rot = to-axis-angle(rot)
  let az = calc.atan2(rot.x, rot.y)
  let pol = calc.acos(calc.clamp(rot.z, -1, 1))
  return sph-axis-angle(az, pol, rot.theta)
}


#let to-rot-mat(rot) = {
  _assert-rotation-structure(rot)
  if rot.form == "rot-mat" {
    return rot
  }
  let q = to-quat(rot)
  let (w, x, y, z) = (q.w, q.x, q.y, q.z)
  let mat = (
    (
      1 - 2 * (y * y + z * z),
      2 * (x * y - w * z),
      2 * (x * z + w * y),
    ),
    (
      2 * (x * y + w * z),
      1 - 2 * (x * x + z * z),
      2 * (y * z - w * x),
    ),
    (
      2 * (x * z - w * y),
      2 * (y * z + w * x),
      1 - 2 * (x * x + y * y),
    ),
  )
  return rot-mat(mat)
}


#let _mat-to-extrinsic-euler(order, mat, gimbal-lock-threshold: 1e-7) = {
  import calc: *

  let (i, j, k) = order.clusters().map(str.to-unicode).map(it => it - "x".to-unicode())

  let proper = i == k

  if proper {
    k = 3 - i - j
  }

  let epsilon = (
    (i - j) * (j - k) * (k - i) / 2
  )

  let m = (row, col) => mat.at(row).at(col) //m是一個函數，m(i,j)表示mat[i][j]

  let alpha
  let beta
  let gamma

  if proper {
    let sy = sqrt(
      m(i, j) * m(i, j) + m(i, k) * m(i, k),
    )

    if sy > gimbal-lock-threshold {
      //far from sigularity
      alpha = atan2(m(i, k), m(i, j))
      beta = atan2(m(i, i), sy)
      gamma = atan2(-m(k, i), m(j, i))
    } else {
      //near the singularity
      alpha = atan2(m(j, j), -m(j, k))
      beta = atan2(m(i, i), sy)
      gamma = 0deg
    }
  } else {
    let cy = sqrt(
      m(i, i) * m(i, i) + m(j, i) * m(j, i),
    )

    if cy > gimbal-lock-threshold {
      //far from sigularity
      alpha = atan2(m(k, k), m(k, j))
      beta = atan2(cy, -m(k, i))
      gamma = atan2(m(i, i), m(j, i))
    } else {
      //near the singularity
      alpha = atan2(m(j, j), -m(j, k))
      beta = atan2(cy, -m(k, i))
      gamma = 0deg
    }
  }

  if epsilon < 0 {
    alpha = -alpha
    beta = -beta
    gamma = -gamma
  }

  if proper and beta < 0deg {
    alpha += 180deg
    beta = -beta
    gamma -= 180deg
  }

  return (alpha, beta, gamma)
}

#let _quat-to-extrinsic-euler(order, q, gimbal-lock-threshold: 1e-7) = {
  import calc: *
  let (i, j, k) = order.clusters().map(str.to-unicode).map(it => it - "x".to-unicode())
  let proper = (i == k)
  if proper {
    k = 3 - i - j
  }

  let epsilon = (i - j) * (j - k) * (k - i) / 2

  let w = q.w
  let v = (q.x, q.y, q.z)
  let (vi, vj, vk) = (v.at(i), v.at(j), v.at(k))
  let (a, b, c, d) = if proper {
    (w, vi, vj, epsilon * vk)
  } else {
    (w - vj, vi + epsilon * vk, w + vj, epsilon * vk - vi)
  }
  let n2 = a * a + b * b + c * c + d * d
  let cos-beta = clamp((2 * (a * a + b * b) / n2 - 1), -1, 1)
  let beta-raw = acos(cos-beta)
  let beta = if proper { beta-raw } else { beta-raw - 90deg }

  let alpha
  let gamma

  if calc.abs(beta-raw).rad() < gimbal-lock-threshold {
    alpha = 2 * calc.atan2(a, b)
    gamma = 0deg
  } else if calc.abs(beta-raw - 180deg).rad() < gimbal-lock-threshold {
    alpha = 2 * calc.atan2(c, -d)
    gamma = 0deg
  } else {
    let hp = atan2(a, b)
    let hm = atan2(c, -d)
    alpha = hp + hm
    gamma = if proper { hp - hm } else { (hp - hm) * epsilon }
  }

  return (alpha, beta, gamma)
}

#let to-euler(frame, order, rot) = {
  _assert-frame(frame)
  _assert-order(order)
  _assert-rotation-structure(rot)

  //to-euler algorithm(use extrinsic)
  if rot.form == "euler" and rot.frame == frame and rot.order == order {
    return rot
  }

  //統一用extrinsic
  let working-order = order
  if frame == "intrinsic" { working-order = working-order.rev() }

  let angles
  if rot.form == "rot-mat" {
    let mat = rot.mat
    angles = _mat-to-extrinsic-euler(working-order, mat)
  } else {
    let q = to-quat(rot)
    angles = _quat-to-extrinsic-euler(working-order, q)
  }

  let result = euler(extrinsic, working-order, angles)
  return euler-frame-converter(result, frame)
}
