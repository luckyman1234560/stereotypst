#import "../../validate.typ": _assert-number, _is-angle, _is-number, _same-elements
#import "constants.typ": (
  _every-form-keys, _valid-form, _valid-frame, _valid-order, _valid-order-with-frame, _valid-tait-bryan,
)
#import "matrix.typ": _3x3-det

#let _is-frame = x => x in _valid-frame
#let _is-order = x => x in _valid-order
#let _is-3angles = x => (type(x) == array and x.len() == 3 and x.all(_is-angle))
#let _is-3x3-matrix = x => (
  type(x) == array
    and x.len() == 3
    and x.all(
      y => type(y) == array and y.len() == 3 and y.all(_is-number),
    )
)

#let _every-form-keys-types = (
  "quat": (_is-number, _is-number, _is-number, _is-number),
  "axis-angle": (_is-number, _is-number, _is-number, _is-angle),
  "sph-axis-angle": (_is-angle, _is-angle, _is-angle),
  "euler": (_is-frame, _is-order, _is-3angles),
  "rot-mat": (_is-3x3-matrix,),
)

#let _every-form-keys-types-names = (
  "quat": ("a number", "a number", "a number", "a number"),
  "axis-angle": ("a number", "a number", "a number", "an angle"),
  "sph-axis-angle": ("an angle", "an angle", "an angle"),
  "euler": (
    "\"intrinsic\" or \"extrinsic\"",
    "three-letter strings over (x,y,z) with no identical adjacent letters, e.g. \"xyx\" or \"zyz\"",
    "an array of 3 angles",
  ),
  "rot-mat": ("an array with shape 3x3",),
)


#let _is-rotation(rot) = (
  type(rot) == dictionary
    and "form" in rot.keys()
    and rot.form in _valid-form
    and _same-elements((rot.keys()), ("form", .._every-form-keys.at(rot.form)))
    and _every-form-keys
      .at(rot.form)
      .zip(_every-form-keys-types.at(rot.form))
      .all(pair => pair.last()(rot.at(pair.first())))
)

#let _is-vec3(v) = (
  type(v) == array and v.len() == 3 and v.all(x => type(x) in (int, float))
)

#let _assert-vec3(v) = {
  assert(
    _is-vec3(v),
    message: "expected an array of three numbers. use vec3() to construct a 3D vector.",
  )
}

#let _assert-rotation-structure(rot, expected-form: auto) = {
  //rot 本身型態的一致性檢查
  assert.eq(type(rot), dictionary, message: "The type of rotation must be dictionary")
  assert(rot.keys().contains("form"), message: "rotation must have the key \"form\"!")
  assert(_valid-form.contains(rot.form), message: "The form of the rotation is not valid!")
  if expected-form != auto {
    assert(_valid-form.contains(expected-form), message: "expected-form is not valid!")
    assert.eq(rot.form, expected-form, message: "rotation is not in the expected form")
  }

  //分各種form看待檢查內部: keys

  let missing = _every-form-keys.at(rot.form).filter(key => key not in rot)
  assert(
    missing.len() == 0,
    message: "rotation with form " + repr(rot.form) + " is missing key(s): " + missing.join(", "),
  )

  let unexpected = rot.keys().filter(key => key not in ("form", .._every-form-keys.at(rot.form)))

  assert(
    unexpected.len() == 0,
    message: "rotation with form " + repr(rot.form) + " has unexpected key(s): " + unexpected.join(", "),
  )

  //分各種form檢查內部: value的型別
  let keys = _every-form-keys.at(rot.form)
  let validators = _every-form-keys-types.at(rot.form)
  let names = _every-form-keys-types-names.at(rot.form)
  for (key, validator, name) in keys.zip(validators, names) {
    assert(
      validator(rot.at(key)),
      message: "invalid value for key "
        + repr(key)
        + " in rotation form "
        + repr(rot.form)
        + ": "
        + repr(rot.at(key))
        + ".\nIt must be "
        + name,
    )
  }
}

#let _is-SE3(g) = (
  type(g) == dictionary
    and "translation" in g.keys()
    and "rotation" in g.keys()
    and _is-vec3(g.translation)
    and _is-rotation(g.rotation)
)

#let _assert-SE3(g) = {
  assert(type(g) == dictionary)
  assert("translation" in g.keys())
  assert("rotation" in g.keys())
  _assert-vec3(g.translation)
  _assert-rotation-structure(g.rotation)
}

// Scalar and argument contracts shared by constructors and operations.
#let _assert-frame(frame) = {
  assert(_is-frame(frame), message: "invalid Euler frame: " + repr(frame))
}
#let _assert-order(order) = {
  assert(_is-order(order), message: "invalid Euler order: " + repr(order))
}
#let _assert-axis(x, y, z) = {
  assert(x != 0 or y != 0 or z != 0, message: "The rotation axis must be nonzero")
}
#let _assert-nonzero-norm(norm) = {
  assert(norm != 0, message: "cannot normalize a zero vector or quaternion")
}
#let _assert-order-with-frame(order) = {
  assert(order in _valid-order-with-frame, message: "invalid Euler order with frame: " + repr(order))
}
#let _assert-three-angles(angles) = {
  assert(_is-3angles(angles), message: "expected an array of three numbers or angles")
}
#let _assert-dictionary-angle-order(order) = {
  assert(order in _valid-tait-bryan, message: "named x/y/z angles require a Tait-Bryan order")
}
#let _assert-named-angles(angles) = {
  assert(
    angles.len() == 3 and ("x", "y", "z").all(key => key in angles) and angles.values().all(_is-angle),
    message: "expected x/y/z angles",
  )
}
#let _assert-vec3-sequence(vectors) = {
  assert(vectors.all(_is-vec3), message: "expected only vec3 arguments")
}
#let _assert-rotation-matrix(mat, tolerance) = {
  _assert-number(tolerance, name: "orthogonality-threshold")
  assert(tolerance > 0, message: "orthogonality-threshold must be positive")
  assert(_is-3x3-matrix(mat), message: "rotation matrix must be a numeric 3x3 array")
  for i in (0, 1, 2) {
    for j in (0, 1, 2) {
      let dot = mat.at(i).zip(mat.at(j)).map(array.product).sum()
      assert(calc.abs(dot - int(i == j)) <= tolerance, message: "matrix rows must be orthonormal")
    }
  }
  let det = _3x3-det(mat)
  assert(det > 0, message: "rotation matrix determinant must be positive")
}
