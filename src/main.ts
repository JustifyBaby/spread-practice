import { effect, frameLoop, init, surface } from "vgpu";
import { prepareShader } from "@vgpu/wgsl/prepare";
import shader from "./shaders/shader.wgsl?raw";

async function main() {
  const app = document.querySelector<HTMLDivElement>("#app")!;
  app.innerHTML = `
    <canvas aria-label="立体的な箱を1倍と2倍で横に並べた図"></canvas>
    <div class="labels" aria-hidden="true"><span>1倍</span><span>2倍</span></div>
  `;

  const canvas = app.querySelector("canvas")!;
  Object.assign(document.body.style, {
    margin: "0",
    minHeight: "100vh",
    display: "grid",
    placeItems: "center",
    background: "white",
  });
  Object.assign(canvas.style, {
    display: "block",
    width: "min(90vw, 900px)",
    aspectRatio: "3 / 2",
  });

  const labels = app.querySelector<HTMLDivElement>(".labels")!;
  Object.assign(labels.style, {
    display: "grid",
    gridTemplateColumns: "1fr 2fr",
    textAlign: "center",
    fontFamily: "sans-serif",
    color: "#222",
    marginTop: "0.5rem",
  });

  const gpu = await init();
  const target = surface(gpu, canvas);
  const picture = effect(gpu, prepareShader(shader));

  frameLoop(gpu, (currentFrame) => {
    currentFrame.pass(target, picture);
  });
}

main().catch((error: unknown) => {
  console.error(error);
  const app = document.querySelector<HTMLDivElement>("#app");
  if (app) app.textContent = "描画できませんでした。WebGPU 対応ブラウザで開いてください。";
});
