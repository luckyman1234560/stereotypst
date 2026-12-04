#import "constants.typ": _match-threshold
#import "../../validate.typ": _assert-positive-number

#let _assert-fov(value) = {
  assert(type(value) == angle and 0deg < value and value < 180deg, message: "FOV must be between 0 and 180 degrees")
}

#let _assert-aspect(aspect) = {
  assert(
    type(aspect) in (int, float) and aspect > 0,
    message: "aspect must be a positive number",
  )
}


/* #let _assert-width-height-aspect-match(width, height, aspect) = {
  _assert-positive-number(width, name: "width")
  _assert-positive-number(height, name: "height")
  _assert-aspect(aspect)
  let expected = width / height
  let scale = calc.max(1, calc.abs(expected), calc.abs(aspect))
  assert(calc.abs(expected - aspect) <= _match-threshold * scale, message: "width, height, and aspect are inconsistent")
}
 */
/* #let _assert-fovs-aspect-match(fov-x, fov-y, aspect) = {
  _assert-fov(fov-x)
  _assert-fov(fov-y)
  _assert-aspect(aspect)
  let expected = calc.tan(fov-x / 2) / calc.tan(fov-y / 2)
  let scale = calc.max(1, calc.abs(expected), calc.abs(aspect))
  assert(calc.abs(expected - aspect) <= _match-threshold * scale, message: "fov-x, fov-y, and aspect are inconsistent")
} */



#let _assert-aspect-match(actual, expected) = {
  _assert-aspect(actual)
  _assert-aspect(expected)
  let scale = calc.max(1, calc.abs(actual), calc.abs(expected))
  assert(calc.abs(actual - expected) <= _match-threshold * scale, message: "aspect values conflict")
}

#let _assert-depth-range(near, far) = {
  assert(far > near, message: "far must be greater than near")
}

#let _panic-undetermined(name: "fov-x, fov-y") = {
  panic("undecidable: cannot determine projection parameters. Please specify at least two of " + name + ", and aspect.")
}


#let _assert-projection(projection) = {
  assert(
    type(projection) == dictionary,
    message: "projection must be produced by perspective(...) or orthographic(...), but got " + repr(type(projection)),
  )
  assert(
    "form" in projection,
    message: "projection is missing the key \"form\"; use perspective(...) or orthographic(...)",
  )
  assert(
    projection.form in ("perspective", "orthographic"),
    message: "unsupported projection form " + repr(projection.form) + "; expected  \"perspective\" or \"orthographic\"",
  )

  let expected-keys = if projection.form in ("perspective", "autoperspective") {
    ("form", "fov-x", "fov-y", "aspect", "near", "far")
  } else {
    ("form", "width", "height", "aspect", "near", "far")
  }
  let missing = expected-keys.filter(key => key not in projection)
  let unexpected = projection.keys().filter(key => key not in expected-keys)
  assert(
    missing.len() == 0,
    message: projection.form
      + " projection is missing key(s): "
      + missing.join(", ")
      + ". Use its constructor instead of a dictionary literal.",
  )
  assert(
    unexpected.len() == 0,
    message: projection.form + " projection has unexpected key(s): " + unexpected.join(", "),
  )
}
