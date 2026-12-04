

#let _valid-form = ("quat", "axis-angle", "sph-axis-angle", "euler", "rot-mat")
#let _every-form-keys = (
  "quat": ("w", "x", "y", "z"),
  "axis-angle": ("x", "y", "z", "theta"),
  "sph-axis-angle": ("az", "pol", "theta"),
  "euler": ("frame", "order", "angles"),
  "rot-mat": ("mat",),
)


#let extrinsic = "extrinsic"
#let intrinsic = "intrinsic"
#let _valid-frame = (extrinsic, intrinsic)
#let _valid-proper-euler = ("xyx", "yxy", "xzx", "zxz", "yzy", "zyz")
#let _valid-tait-bryan = ("xyz", "xzy", "yxz", "yzx", "zxy", "zyx")
#let _valid-order = _valid-proper-euler + _valid-tait-bryan

#let _valid-proper-euler-with-frame = _valid-proper-euler + _valid-proper-euler.map(upper)
#let _valid-tait-bryan-with-frame = _valid-tait-bryan + _valid-tait-bryan.map(upper)
#let _valid-order-with-frame = _valid-proper-euler-with-frame + _valid-tait-bryan-with-frame
