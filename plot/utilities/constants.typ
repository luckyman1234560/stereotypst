#import "../../rotation/rotation.typ": SE3mul, euler, to-quat, vec3, vec3-normalize
#import "../../camera/utilities/orientation.typ": _face-orientation, _face-vector

#let _face-default = _face-vector(vec3(-1, -1, -1))
#let _orientation-default = _face-orientation(_face-default) // euler("ZXZ", 135deg, calc.atan(calc.sqrt(2)) - 180deg, 0deg)


#let _fov-y-default = 60deg
#let _camera-aspect-default = 4 / 3
#let _projection-type-default = "perspective"
#let _camera-width-default = 20

//預設在worldbox 外面多少
#let _looking-distance-scale = 1.05
#let _depth-margin-scale = 0.05
#let _plot-width-default = 200pt
#let _plot-aspect-default = 4 / 3


#let (_xlim-default, _ylim-default, _zlim-default) = ((-5, 5),) * 3
