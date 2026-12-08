// 座標は参照画像の 213 × 213 の比率に合わせる。
fn segment_distance(p: vec2f, a: vec2f, b: vec2f) -> f32 {
  let ab = b - a;
  let t = clamp(dot(p - a, ab) / dot(ab, ab), 0.0, 1.0);
  return distance(p, a + t * ab);
}

// 描画先の座標を倍率で割り、元の図の座標に戻してから判定する。
// これにより形状と線幅が中心から scale 倍に拡大される。
fn draw_box(position: vec2f, center: vec2f, scale: f32) -> vec3f {
  let p = (position - center) / scale + vec2f(106.5);
  let outline = array<vec2f, 10>(
    vec2f(3, 40), vec2f(81, 13), vec2f(125, 19), vec2f(176, 1),
    vec2f(212, 18), vec2f(212, 161), vec2f(69, 212), vec2f(33, 195),
    vec2f(33, 174), vec2f(3, 150)
  );

  var inside = false;
  var line = 1000.0;
  for (var i = 0u; i < 10u; i++) {
    let a = outline[i];
    let b = outline[(i + 1u) % 10u];
    if ((a.y > p.y) != (b.y > p.y)) {
      let crossing = a.x + (p.y - a.y) * (b.x - a.x) / (b.y - a.y);
      if (p.x < crossing) { inside = !inside; }
    }
    line = min(line, segment_distance(p, a, b));
  }

  // 上面、側面と前面の境界、および前面の枠。
  let segments = array<vec2f, 20>(
    vec2f(3, 40), vec2f(69, 69),
    vec2f(33, 53), vec2f(176, 1),
    vec2f(33, 53), vec2f(33, 174),
    vec2f(69, 69), vec2f(212, 18),
    vec2f(69, 69), vec2f(69, 212),
    vec2f(98, 82), vec2f(195, 48),
    vec2f(195, 48), vec2f(195, 144),
    vec2f(195, 144), vec2f(98, 179),
    vec2f(98, 179), vec2f(98, 82),
    vec2f(81, 13), vec2f(125, 19)
  );
  for (var i = 0u; i < 20u; i += 2u) {
    line = min(line, segment_distance(p, segments[i], segments[i + 1u]));
  }

  let background = select(vec3f(1.0), vec3f(1.0, 1.0, 0.8), inside);
  let ink = 1.0 - smoothstep(0.45, 0.9, line);
  return mix(background, vec3f(0.1), ink);
}

@fragment
fn fs_main(@location(0) uv: vec2f) -> @location(0) vec4f {
  let position = uv * vec2f(720.0, 480.0);
  let original = draw_box(position, vec2f(120.0, 240.0), 1.0);
  let enlarged = draw_box(position, vec2f(480.0, 240.0), 2.0);
  return vec4f(min(original, enlarged), 1.0);
}
