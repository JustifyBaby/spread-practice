# 拡大描画

WebGPU を使い、箱の図を1倍と2倍で横に並べて表示します。

```sh
bun install
bun run dev
```

シェーダーでは、描画先の座標を `scale` で割って元の図の座標に戻します。元の図を判定する処理を共通に使うことで、形と線幅を一緒に拡大できます。

```wgsl
fn draw_box(position: vec2f, center: vec2f, scale: f32) -> vec3f {
  let p = (position - center) / scale + vec2f(106.5);
  // p を使って箱の面と輪郭を判定する
  // ...
}

let original = draw_box(position, vec2f(120.0, 240.0), 1.0);
let enlarged = draw_box(position, vec2f(480.0, 240.0), 2.0);
```
