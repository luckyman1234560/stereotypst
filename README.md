# Stereotypst

3D plotting in Typst.

## 快速開始

把下方範例存到 `stereost copy` 根目錄。本文的匯入路徑都以這個資料夾為基準。

```typst
#import "object/object.typ": point
#import "plot/plot.typ": plot
#import "render/render.typ": render

#render(plot(point(0, 0, 0, tag: [O])))
```

## 建立與繪製場景

| 公開入口 | 函式 | 用途 |
| --- | --- | --- |
| `object/object.typ` | `point(x, y, z, stroke: auto, shape: auto, tag: none)` | 建立點。也可用 `point((x, y, z))`。座標須為有限數字。 |
| `plot/plot.typ` | `plot(..objects)` | 建立場景。可用具名參數設定畫布尺寸、相機、畫框及 `xlim`、`ylim`、`zlim`。 |
| `render/render.typ` | `render(scene, engine: std)` | 將場景輸出為 Typst 內容。目前原生後端支援點。 |

預設圓點用筆畫的粗細作為直徑、顏色作為填色。`shape` 可傳入自訂 Typst 內容。`tag` 接受字串或 Typst 內容，與點同層繪製。

## 相機、投影與座標

| 公開入口 | 函式 | 用途 |
| --- | --- | --- |
| `camera/camera.typ` | `camera-spec(...)` | 指定部分相機參數，例如 `camera-spec(aspect: 1)`，交由 `plot` 求值。 |
| `camera/camera.typ` | `camera(pose, look-at-distance, projection)` | 建立參數完整的相機。 |
| `projection/projection.typ` | `perspective(...)`、`orthographic(...)` | 建立透視或正交投影，設定視角或視野尺寸，以及近、遠裁切面。 |
| `plot/plot.typ` | `camera-rect(x, y, width, height)` | 明確指定相機框的左上角位置和尺寸。 |
| `projection/projection.typ` | `project-point(projection, point)` | 將相機座標中的點投影為 `(x-ndc, y-ndc, depth)`。視錐外回傳 `none`。 |
| `plot/plot.typ` | `world-to-canvas(point, camera, camera-rect)` | 將世界座標轉成 `(畫布 x, 畫布 y, depth)`。視錐外回傳 `none`。 |

未指定相機框時，`plot` 預設用 `camera-fit: "contain"` 等比例置中並保留完整相機框。`"cover"` 會等比例填滿畫布。用 `render-camera-rect: true` 或 `render-canvas-rect: true` 可顯示對應框線。

投影深度越小越近，近裁切面的深度為零。令 `z` 為相機空間深度，正交投影使用 `z - near`，透視投影使用 `1 - near / z`。

## 旋轉與剛體變換

從 `rotation/rotation.typ` 匯入。常用函式包括 `vec3`、`Rx`、`Ry`、`Rz`、`euler`、`quat`、`rotate-vector`、`to-SE3`、`SE3mul` 和 `SE3inv`。`SE3-id` 是單位剛體變換。
