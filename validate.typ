// General validation; independent of rotation, camera and plot.

#let _is-number = x => type(x) in (int, float)

#let _is-finite-number(value) = (
  type(value) in (int, float) and -float.inf < value and value < float.inf and not float.is-nan(value)
)

#let _is-angle(x) = type(x) in (int, float, angle)

#let _same-elements = (x, y) => x.sorted() == y.sorted()

#let _assert-number(value, name: "value") = {
  assert(_is-number(value), message: name + " must be a number")
}

#let _assert-angle(value, name: "angle") = {
  assert(_is-angle(value), message: name + " must be an angle or a number in radians")
}

#let _assert-positive-number(value, name: "") = {
  _assert-number(value)
  assert(value > 0, message: "expected a positive number" + if (name != "") { ": " + name })
}

#let _assert-nonnegative-number(value, name: "") = {
  _assert-number(value)
  assert(value >= 0, message: "expected a nonnegative number" + if (name != "") { ": " + name })
}

#let _assert-positional-arguments(args) = {
  assert(args.named() == (:), message: "unexpected named arguments: " + args.named().keys().join(", "))
}

#let _assert-named-arguments(args) = {
  assert(args.pos() == (), message: "unexpected positional arguments: " + args.pos().keys().join(", "))
}

#let _assert-equation(eq, name: "equation") = {
  assert(
    type(eq) == content and eq.func() == math.equation,
    message: name + "must be an equation. Hint: wrap your expression by $...$.",
  )
}


#let _assert-bool(b, name: "") = {
  assert(type(b) == bool, message: (if name != "" { name } else { "value" }) + " must be a boolean")
}
