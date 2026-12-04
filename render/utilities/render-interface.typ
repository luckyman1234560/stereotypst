#import "../../plot/utilities/validate.typ": _assert-plot
#import "std-render.typ": _std-render-plot

#let render(plot-value, engine: std) = {
  _assert-plot(plot-value)

  if engine in (std, "std", "typst") {
    return _std-render-plot(plot-value)
  }

  //engine choose
  import "@preview/cetz:0.5.2"
  import "@preview/scenery:0.1.0"
  if engine in (cetz, "cetz") {
    import "cetz-render.typ": _cetz-render-plot
    return _cetz-render-plot(plot-value)
  } else if engine in (scenery, "scenery") {
    import "scenery-render.typ": _scenery-render-plot
    return _scenery-render-plot(plot-value)
  } else {
    panic(
      "Engine " + repr(engine) + " is not supported!",
    )
  }
}



