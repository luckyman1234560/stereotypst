#import "angles.typ": _angle-mod, _to-angle
#import "constants.typ": extrinsic, intrinsic
#import "validate.typ": _assert-dictionary-angle-order, _assert-frame, _assert-named-angles, _assert-order, _assert-order-with-frame, _assert-three-angles

//euler.typ
/* args can take many forms

noun definition:

(1) "frame" represents two str of one:
"intrinsic" and "extrinsic"

(2) "order" represents "xyz", "xzy", "xzx", ... 12 strings

(3) "order-with-frame" represents "order" and "frame" together by using upper case for "intrinsic" and lower case for "extrinsic"

(4) "proper-euler" represents "order" with characters duplication

(5) "tait-bryan" represents "order" without characters duplication

(6) "tait-bryan-with-frame" is defined similarly as (3)

(7) "number" represents int or float or angle


1.(canonical)
args = (frame, order, (number1, number2, number3))

2.(sinked angles)
args = (frame, order, number1, number2, number3)

3.(order with frame)
args = (order-with-frame, (number1, number2, number3))

4.(tait-bryan with pos x,y,z)
args = (frame, tait-bryan, (x: number, y:number, z:number))
(this feature is not compatible with order proper-euler)

We can combine 2, 3, and 4 in any way.
all possible args form: 1, 2, 3, 4, 23, 24, 34, 234
for 3, if there's an extra "frame" argument, explicitly stating the frame will override the frame implied by the order-with-frame
*/
#let euler(..args) = {
  let frame
  let order
  let angles

  let frame-processor(frame) = {
    _assert-frame(frame)
    return frame
  }
  let order-processor(order) = {
    order = lower(order) // explicitly stating the frame will override the frame implied by the order-with-frame
    _assert-order(order)
    return order
  }
  let order-with-frame-processor(order-with-frame) = {
    _assert-order-with-frame(order-with-frame)
    //determine frame
    let frame
    if lower(order-with-frame) == order-with-frame {
      // if lowercase of order is itself, then order is lowercase, then it's extrinsic
      frame = extrinsic
    } else {
      frame = intrinsic
    }
    //determine order
    let order = lower(order-with-frame)

    return (frame, order)
  }
  let angles-processor(order, angles-raw) = {
    if type(angles-raw) == array {
      //case 1
      _assert-three-angles(angles-raw)
      let angles = angles-raw.map(_to-angle)
      return angles
    } else if type(angles-raw) == dictionary {
      //case 4
      _assert-dictionary-angle-order(order)
      _assert-named-angles(angles-raw)
      let order-separated = order.clusters() //example: order="zyx" => order-separated=("z","y","x")
      let angles = order-separated.map(it => angles-raw.at(it)).map(_to-angle) //讀取angls-raw的keys, 然後對應到order上，最後再一一對應轉成有順序的angles
      return angles
    } else if type(angles-raw) in (int, float, angle) {
      panic("too few angles. there must be 3 arguments for the angles") //for rule out possibilities of the args being case 2
    } else {
      panic("angles must be an array, sinked array or dictionary when order is tait-bryan.")
    }
  }

  let pos = args.pos()
  let named = args.named()
  if named == (:) {
    //cases 1,2,3,23,4,34
    if pos.len() <= 1 {
      panic("too few positional variables")
    } else if pos.len() == 2 {
      //case 3,34
      (frame, order) = order-with-frame-processor(pos.first())
      angles = angles-processor(order, pos.last())
    } else if pos.len() == 3 {
      //cases 1, 4
      frame = frame-processor(pos.first())
      order = order-processor(pos.at(1))
      angles = angles-processor(order, pos.last())
    } else if pos.len() == 4 {
      //case 23
      (frame, order) = order-with-frame-processor(pos.first())
      angles = angles-processor(order, (pos.at(1), pos.at(2), pos.at(3)))
    } else if pos.len() == 5 {
      //case 2
      frame = frame-processor(pos.first())
      order = order-processor(pos.at(1))
      angles = angles-processor(order, (pos.at(2), pos.at(3), pos.at(4)))
    } else {
      panic("Too many positional arguments!")
    }
  } else {
    //cases 24,234
    if pos.len() == 0 {
      panic("too few positional variables")
    } else if pos.len() == 1 {
      //cases 234
      (frame, order) = order-with-frame-processor(pos.first())
      angles = angles-processor(order, named)
    } else if pos.len() == 2 {
      frame = frame-processor(pos.first())
      order = order-processor(pos.last())
      angles = angles-processor(order, named)
    }
  }

  angles = angles.map(x => _angle-mod(x, 360deg))

  return (
    form: "euler",
    frame: frame,
    order: order,
    angles: angles,
  )
}
#let euler-frame-converter(euler, frame) = {
  _assert-frame(frame)
  if frame == euler.frame {
    return euler
  } 
  euler.frame = frame
  euler.order = euler.order.rev()
  euler.angles = euler.angles.rev()
  return euler
}

#let euler-id = euler(extrinsic, "zyx", (0deg, 0deg, 0deg))
