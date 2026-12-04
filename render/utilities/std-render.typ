#import "../../object/utilities/world-box.typ": _world-box
#import "std-render/sort.typ": _sort-canvas-objects
#import "std-render/frames.typ": _render-camera-rect, _render-canvas-rect
#import "std-render/canvas-clip.typ": _clip-canvas-objects
#import "std-render/objects.typ": _render-canvas-object
#import "std-render/combine-stroke.typ": _resolve-canvas-stroke
#import "std-render/world-objects-to-canvas.typ": _world-objects-to-canvas


#let _render-all(renders, width, height, camera-rect, render-camera-frame, render-canvas-frame) = block(
  width: width,
  height: height,
  breakable: false,
)[

  #block(width: width, height: height, clip: true, breakable: false)[
    #renders.join()
    #if render-camera-frame {
      _render-camera-rect(camera-rect)
    }
  ]

  #if render-canvas-frame { _render-canvas-rect(width, height) }

]


#let _std-render-plot(plot) = {
  let box-edges = if plot.render-world-box { _world-box(plot.xlim, plot.ylim, plot.zlim) } else { () }
  let separate-box = plot.objects.any(object => object.form == "triangle")
  //把auto stroke可以自動合併
  plot.objects = plot.objects.map(_resolve-canvas-stroke)
  
  //開始動作
  let canvas-objects = _world-objects-to-canvas(
    plot.objects + if separate-box { () } else { box-edges.map(_resolve-canvas-stroke) },
    plot.camera,
    plot.camera-rect,
    plot.xlim,
    plot.ylim,
    plot.zlim,
  )
  let sorted-objects = _sort-canvas-objects(_clip-canvas-objects(canvas-objects, plot.width, plot.height))
  if separate-box and box-edges != () {
    let frame = _world-objects-to-canvas(
      box-edges.map(_resolve-canvas-stroke), plot.camera, plot.camera-rect, plot.xlim, plot.ylim, plot.zlim,
    )
    sorted-objects = _sort-canvas-objects(_clip-canvas-objects(frame, plot.width, plot.height)) + sorted-objects
  }
  let renders = sorted-objects.map(_render-canvas-object)

  _render-all(
    renders,
    plot.width,
    plot.height,
    plot.camera-rect,
    plot.render-camera-frame,
    plot.render-canvas-frame,
  )
}

