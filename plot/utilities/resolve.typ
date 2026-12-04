#import "../../camera/utilities/construct.typ": camera, camera-spec
#import "../../camera/utilities/orientation.typ": _face-from-orientation, _face-orientation, _face-vector
#import "constants.typ": (
  _camera-width-default, _depth-margin-scale, _face-default, _fov-y-default, _looking-distance-scale,
  _plot-aspect-default, _plot-width-default, _projection-type-default,
)
#import "../../rotation/utilities/vec3.typ": vec3-distance, vec3-scale, vec3-sub
#import "../../projection/utilities/construct.typ": orthographic, perspective
#import "../../projection/utilities/validate.typ": _assert-aspect-match
#import "camera-rect.typ": camera-rect
#import "../../rotation/utilities/rigid-transform.typ": SE3mul, passive-transform-point



#let _is-determined(..x) = x.pos().map(x => x != auto)
#let _is-all-determined(..x) = _is-determined(..x).all(it => it)
#let _is-any-determined(..x) = _is-determined(..x).any(it => it)
#let _is-all-not-determined(..x) = not _is-any-determined(..x)

#let _resolve-canvas-rect(height, width, aspect) = {
  if _is-all-determined(height, width, aspect) {
    panic("height, width, aspect cannot be determined at the same time")
  }
  if _is-all-determined(width, aspect) {
    height = width / aspect
  } else if _is-all-determined(width, height) {
    aspect = width / height
  } else if _is-all-determined(height, aspect) {
    width = height * aspect
  } else if _is-all-determined(height) {
    aspect = _plot-aspect-default
    width = height * aspect
  } else if _is-all-determined(aspect) {
    width = _plot-width-default
    height = width / aspect
  } else if _is-all-determined(width) {
    aspect = _plot-aspect-default
    height = width / aspect
  } else {
    aspect = _plot-aspect-default
    width = _plot-width-default
    height = width / aspect
  }

  return (height, width, aspect)
}

#let _centerpoint-from-lims(xlim, ylim, zlim) = {
  (xlim.sum() / 2, ylim.sum() / 2, zlim.sum() / 2)
}

#let _at-from-lookat-lookatdistance-face(look-at, look-at-distance, face) = {
  return vec3-sub(look-at, vec3-scale(look-at-distance, face))
}
#let _vertices-from-lims(xlim, ylim, zlim) = {
  xlim
    .map(boundx => ylim.map(boundy => (boundx, boundy)))
    .join()
    .map(boundy => zlim.map(boundz => (..boundy, boundz)))
    .join()
}
#let _look-at-distance-from-lims-look-at(xlim, ylim, zlim, look-at) = {
  let vertices = _vertices-from-lims(xlim, ylim, zlim)
  let radius-max = calc.max(..vertices.map(vertex => vec3-distance(vertex, look-at)))
  let look-at-distance = radius-max * _looking-distance-scale
  return look-at-distance
}

#let _resolve-pose-look-at-distance(
  xlim,
  ylim,
  zlim,
  pose,
  at,
  orientation,
  look-at,
  face,
  look-at-distance,
  up,
  roll,
) = {
  if _is-all-determined(pose, look-at-distance) { return (pose, look-at-distance) }
  if _is-all-determined(pose) { panic("If pose is determined, look-at-distance must be determined at the same time.") }

  //pose is not determined...
  if _is-all-determined(orientation, face) { panic("orientation and face can not be determined at the same time.") }
  if _is-all-determined(at, look-at, face) { panic("at, look-at, and face cannot be determined simultaneously") }
  if _is-all-determined(at, orientation, look-at) {
    panic("at, orientation, and look-at cannot be determined simultaneously")
  }
  if _is-all-determined(orientation, up) {
    panic("orientation and up cannot be determined simultaneously")
  }
  if _is-all-determined(orientation, roll) {
    panic("orientation and roll cannot be determined simultaneously")
  }

  let centerpoint = _centerpoint-from-lims(xlim, ylim, zlim)

  let params-determined = _is-determined(at, orientation, look-at, face, look-at-distance)

  if params-determined == (false, false, false, false, false) {
    look-at = centerpoint
    face = _face-default
    look-at-distance = _look-at-distance-from-lims-look-at(xlim, ylim, zlim, look-at)
    at = _at-from-lookat-lookatdistance-face(look-at, look-at-distance, face)
    orientation = _face-orientation(face, up: up, roll: roll)
  } else if params-determined == (false, false, false, false, true) {
    look-at = centerpoint
    face = _face-default
    at = _at-from-lookat-lookatdistance-face(look-at, look-at-distance, face)
    orientation = _face-orientation(face, up: up, roll: roll)
  } else if params-determined == (false, false, false, true, false) {
    look-at = centerpoint
    look-at-distance = _look-at-distance-from-lims-look-at(xlim, ylim, zlim, look-at)
    at = _at-from-lookat-lookatdistance-face(look-at, look-at-distance, face)
    orientation = _face-orientation(face, up: up, roll: roll)
  } else if params-determined == (false, false, false, true, true) {
    look-at = centerpoint
    at = _at-from-lookat-lookatdistance-face(look-at, look-at-distance, face)
    orientation = _face-orientation(face, up: up, roll: roll)
  } else if params-determined == (false, false, true, false, false) {
    face = _face-default
    look-at-distance = _look-at-distance-from-lims-look-at(xlim, ylim, zlim, look-at)
    at = _at-from-lookat-lookatdistance-face(look-at, look-at-distance, face)
    orientation = _face-orientation(face, up: up, roll: roll)
  } else if params-determined == (false, false, true, false, true) {
    face = _face-default
    at = _at-from-lookat-lookatdistance-face(look-at, look-at-distance, face)
    orientation = _face-orientation(face, up: up, roll: roll)
  } else if params-determined == (false, false, true, true, false) {
    look-at-distance = _look-at-distance-from-lims-look-at(xlim, ylim, zlim, look-at)
    at = _at-from-lookat-lookatdistance-face(look-at, look-at-distance, face)
    orientation = _face-orientation(face, up: up, roll: roll)
  } else if params-determined == (false, false, true, true, true) {
    at = _at-from-lookat-lookatdistance-face(look-at, look-at-distance, face)
    orientation = _face-orientation(face, up: up, roll: roll)
  } else if params-determined == (false, true, false, false, false) {
    look-at = centerpoint
    face = _face-from-orientation(orientation)
    look-at-distance = _look-at-distance-from-lims-look-at(xlim, ylim, zlim, look-at)
    at = _at-from-lookat-lookatdistance-face(look-at, look-at-distance, face)
  } else if params-determined == (false, true, false, false, true) {
    look-at = centerpoint
    face = _face-from-orientation(orientation)
    at = _at-from-lookat-lookatdistance-face(look-at, look-at-distance, face)
  } else if params-determined == (false, true, true, false, false) {
    face = _face-from-orientation(orientation)
    look-at-distance = _look-at-distance-from-lims-look-at(xlim, ylim, zlim, look-at)
    at = _at-from-lookat-lookatdistance-face(look-at, look-at-distance, face)
  } else if params-determined == (false, true, true, false, true) {
    face = _face-from-orientation(orientation)
    at = _at-from-lookat-lookatdistance-face(look-at, look-at-distance, face)
  } else if params-determined == (true, false, false, false, false) {
    look-at = centerpoint
    face = _face-vector(vec3-sub(look-at, at))
    look-at-distance = vec3-distance(look-at, at)
    orientation = _face-orientation(face, up: up, roll: roll)
  } else if params-determined == (true, false, false, false, true) {
    face = _face-vector(vec3-sub(centerpoint, at))
    orientation = _face-orientation(face, up: up, roll: roll)
  } else if params-determined == (true, false, false, true, false) {
    panic("you must specify look-at-distance when at and face are both determined")
  } else if params-determined == (true, false, false, true, true) {
    orientation = _face-orientation(face, up: up, roll: roll)
  } else if params-determined == (true, false, true, false, false) {
    face = _face-vector(vec3-sub(look-at, at))
    look-at-distance = vec3-distance(look-at, at)
    orientation = _face-orientation(face, up: up, roll: roll)
  } else if params-determined == (true, false, true, false, true) {
    face = _face-vector(vec3-sub(look-at, at))
    orientation = _face-orientation(face, up: up, roll: roll)
  } else if params-determined == (true, true, false, false, false) {
    panic("you must specify look-at-distance when at and orientation are both determined")
  }

  if at == auto { panic("internal error: failed to resolve at") }
  if orientation == auto { panic("internal error: failed to resolve orientation") }
  if look-at-distance == auto { panic("internal error: failed to resolve look-at-distance") }

  pose = SE3mul(at, orientation)
  return (pose, look-at-distance)
}



#let _resolve-projection(
  xlim, //現在先不使用
  ylim, //現在先不使用
  zlim, //現在先不使用
  plot-aspect,
  plot-width, //現在先不使用
  plot-height, //現在先不使用
  projection-type,
  aspect,
  fov-x,
  fov-y,
  width,
  height,
  near,
  far,
) = {
  // let centerpoint = _centerpoint-from-lims(xlim, ylim, zlim)

  if projection-type == auto {
    let is-perspective = _is-any-determined(fov-x, fov-y)
    let is-orthographic = _is-any-determined(width, height)
    if is-perspective and is-orthographic {
      panic(
        "Cannot determine whether perspective or orthographic, try remove some arguments to assure there's only either orthographic arguments or perspective arguments",
      )
    } else if is-perspective {
      projection-type = "perspective"
    } else if is-orthographic {
      projection-type = "orthographic"
    } else {
      projection-type = _projection-type-default
    }
  }
  if projection-type == "perspective" {
    if _is-all-not-determined(fov-x, fov-y, aspect) {
      aspect = plot-aspect
      fov-y = _fov-y-default
    } else if _is-determined(fov-x, fov-y, aspect) in ((true, false, false), (false, true, false)) {
      aspect = plot-aspect
    } else if _is-determined(fov-x, fov-y, aspect) == (false, false, true) {
      fov-y = _fov-y-default
    }
    return perspective(aspect: aspect, fov-x: fov-x, fov-y: fov-y, far: far, near: near)
  }
  if projection-type == "orthographic" {
    if _is-all-not-determined(width, height, aspect) {
      aspect = plot-aspect
      width = _camera-width-default
    } else if _is-determined(width, height, aspect) in ((true, false, false), (false, true, false)) {
      aspect = plot-aspect
    } else if _is-determined(width, height, aspect) == (false, false, true) {
      width = _camera-width-default
    }
    return orthographic(aspect: aspect, width: width, height: height, far: far, near: near)
  }
}

#let _resolve-near-far(
  xlim,
  ylim,
  zlim,
  pose,
  near,
  far,
) = {
  // 明確指定的 near/far 具有最高優先權。
  if near != auto and far != auto {
    return (near, far)
  }

  let vertices = _vertices-from-lims(
    xlim,
    ylim,
    zlim,
  )

  // 把 world-box 八個頂點轉到 camera space。
  // 相機局部 +z 是前方，因此 z 就是各頂點的深度。
  let depths = vertices.map(
    vertex => passive-transform-point(pose, vertex).at(2),
  )

  let bounds-near = calc.min(..depths)
  let bounds-far = calc.max(..depths)

  // 使用 world-box 外接球半徑作為 margin 的尺度。
  let dx = xlim.last() - xlim.first()
  let dy = ylim.last() - ylim.first()
  let dz = zlim.last() - zlim.first()

  let radius = calc.sqrt(
    (dx / 2) * (dx / 2) + (dy / 2) * (dy / 2) + (dz / 2) * (dz / 2),
  )

  let margin = radius * _depth-margin-scale

  if near == auto {
    if bounds-near <= 0 {
      panic(
        "cannot automatically resolve near: " + "the world box intersects or lies behind the camera plane",
      )
    }

    // 避免 margin 把 near 推到 0 或負數。
    near = calc.max(
      bounds-near - margin,
      bounds-near / 2,
    )
  }

  if far == auto {
    if bounds-far <= 0 {
      panic(
        "cannot automatically resolve far: " + "the world box lies behind the camera",
      )
    }

    far = bounds-far + margin
  }

  if far <= near {
    panic("far must be greater than near")
  }

  return (near, far)
}


#let _resolve-camera(cam, xlim, ylim, zlim, plot-height, plot-width, plot-aspect) = {
  if (cam == auto) { cam = camera-spec() }
  if (cam.form == "camera") { return cam }

  let (pose, look-at-distance) = _resolve-pose-look-at-distance(
    xlim,
    ylim,
    zlim,
    cam.pose,
    cam.at,
    cam.orientation,
    cam.look-at,
    cam.face,
    cam.look-at-distance,
    cam.up,
    cam.roll,
  )

  let projection = if cam.projection != auto {
    // Canonical projection 具有最高優先權，包括它自己的 near/far。
    cam.projection
  } else {
    let (near, far) = _resolve-near-far(
      xlim,
      ylim,
      zlim,
      pose,
      cam.near,
      cam.far,
    )
    _resolve-projection(
      xlim,
      ylim,
      zlim,
      plot-aspect,
      plot-width,
      plot-height,
      cam.projection-type,
      cam.aspect,
      cam.fov-x,
      cam.fov-y,
      cam.width,
      cam.height,
      near,
      far,
    )
  }

  camera(pose, look-at-distance, projection)
}


#let _resolve-camera-rect(cam-rect, camera-fit, camera-aspect, plot-height, plot-width, plot-aspect) = {
  if _is-all-determined(cam-rect) {
    return cam-rect
  }
  let (startx, starty, dx, dy) = (0pt, 0pt, plot-width, plot-height)

  if camera-fit == "contain" {
    if camera-aspect > plot-aspect {
      // dx不變
      dy = dx / camera-aspect
      (startx, starty) = (0pt, (plot-height - dy) / 2)
    } else {
      // dy不變
      dx = dy * camera-aspect
      (startx, starty) = ((plot-width - dx) / 2, 0pt)
    }
  } else if camera-fit == "cover" {
    if camera-aspect > plot-aspect {
      // dy不變
      dx = dy * camera-aspect
      (startx, starty) = ((plot-width - dx) / 2, 0pt)
    } else {
      // dy不變
      dy = dx / camera-aspect
      (startx, starty) = (0pt, (plot-height - dy) / 2)
    }
  }

  return camera-rect(startx, starty, dx, dy)
}


