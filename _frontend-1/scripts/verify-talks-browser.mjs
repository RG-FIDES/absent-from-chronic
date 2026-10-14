// Purpose: Exercise the three printed redirects and Reveal decks with HTTP(S)
// blocked. Uses local Edge/CDP only; never changes source or EDITED prose.
import { spawn } from "node:child_process";
import { mkdir, writeFile, readFile, rm } from "node:fs/promises";
import { resolve, join } from "node:path";
import { pathToFileURL } from "node:url";
import { createHash } from "node:crypto";

const frontend = resolve(process.argv[2] ?? "_frontend-1");
const edge = process.env.EDGE_EXE ??
  "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe";
const profile = join(frontend, ".quarto", "talk-browser-profile");
await mkdir(profile, { recursive: true });
const portFile = join(profile, "DevToolsActivePort");
await rm(portFile, { force: true });
const browser = spawn(edge, [
  "--headless=new", "--remote-debugging-port=0", `--user-data-dir=${profile}`,
  "--no-first-run", "--no-default-browser-check", "--disable-background-networking",
  "--disable-sync", "--disable-extensions", "--disable-component-update",
  "--edge-skip-compat-layer-relaunch", "about:blank"
], { stdio: ["ignore", "ignore", "pipe"] });
let ws;
try {
  browser.stderr.resume();
  let endpoint;
  for (let attempt = 0; attempt < 150; attempt++) {
    try {
      const [port, path] = (await readFile(portFile, "utf8")).trim().split(/\r?\n/);
      if (port && path) { endpoint = `ws://127.0.0.1:${port}${path}`; break; }
    } catch {}
    await new Promise(accept => setTimeout(accept, 200));
  }
  if (!endpoint) throw new Error("Edge CDP startup timeout");
  ws = new WebSocket(endpoint);
  await new Promise((accept, reject) => {
    ws.addEventListener("open", accept, { once: true });
    ws.addEventListener("error", reject, { once: true });
  });
  let counter = 0;
  const pending = new Map();
  const events = [];
  ws.addEventListener("message", event => {
    const message = JSON.parse(event.data);
    if (message.id) {
      const promise = pending.get(message.id);
      pending.delete(message.id);
      if (message.error) promise.reject(new Error(JSON.stringify(message.error)));
      else promise.accept(message.result);
    } else events.push(message);
  });
  const send = (method, params = {}, sessionId) => new Promise((accept, reject) => {
    const id = ++counter;
    pending.set(id, { accept, reject });
    ws.send(JSON.stringify({ id, method, params, sessionId }));
  });
  const results = [];
  for (const slug of ["minding-the-agents", "project-overview", "ai4-ds-teams"]) {
    const { targetId } = await send("Target.createTarget", { url: "about:blank" });
    const { sessionId } = await send("Target.attachToTarget", { targetId, flatten: true });
    const command = (method, params = {}) => send(method, params, sessionId);
    const evaluate = async expression => {
      const result = await command("Runtime.evaluate", { expression, returnByValue: true, awaitPromise: true });
      if (result.exceptionDetails) throw new Error(JSON.stringify(result.exceptionDetails));
      return result.result.value;
    };
    await command("Page.enable");
    await command("Network.enable");
    await command("Runtime.enable");
    await command("Network.emulateNetworkConditions", {
      offline: true, latency: 0, downloadThroughput: -1, uploadThroughput: -1
    });
    const stub = join(frontend, "_site", "content", "docs", `${slug}.html`);
    await command("Page.navigate", { url: pathToFileURL(stub).href });
    let ready = false;
    for (let attempt = 0; attempt < 100; attempt++) {
      await new Promise(accept => setTimeout(accept, 100));
      ready = await evaluate("!!(globalThis.Reveal && Reveal.isReady())");
      if (ready) break;
    }
    if (!ready) throw new Error(`${slug}: Reveal did not become ready`);
    const detail = await evaluate(`(async () => {
      const slides = Reveal.getSlides();
      for (const slide of slides) {
        const index = Reveal.getIndices(slide);
        Reveal.slide(index.h, index.v);
      }
      for (const image of document.images) {
        if (image.dataset.src) image.src = image.dataset.src;
        image.loading = "eager";
      }
      await Promise.all([...document.images].map(image => image.decode().catch(() => {})));
      await document.fonts.ready;
      Reveal.slide(0);
      return {
        url: location.href, ready: Reveal.isReady(), slides: Reveal.getTotalSlides(),
        images: document.images.length,
        brokenImages: [...document.images].filter(image => !image.naturalWidth).map(image => image.src),
        mathElements: document.querySelectorAll("math").length
      };
    })()`);
    const failures = events.filter(event => event.sessionId === sessionId &&
      ["Network.loadingFailed", "Runtime.exceptionThrown"].includes(event.method)).map(event => {
        const request = events.find(request => request.sessionId === sessionId &&
          request.method === "Network.requestWillBeSent" &&
          request.params.requestId === event.params.requestId);
        return { ...event, url: request?.params.request.url, documentURL: request?.params.documentURL };
      });
    const remoteRequests = events.filter(event => event.sessionId === sessionId &&
      event.method === "Network.requestWillBeSent" && /^https?:/.test(event.params.request.url));
    const deck = join(frontend, "_site", "content", "docs", slug, "slides.html");
    const expectedUrl = pathToFileURL(deck).href;
    const stubUrl = pathToFileURL(stub).href;
    const deckFailures = failures.filter(failure => failure.documentURL !== stubUrl);
    const deckRemoteRequests = remoteRequests.filter(event => event.params.documentURL !== stubUrl);
    const passed = detail.ready && detail.url.split("#")[0] === expectedUrl &&
      !detail.brokenImages.length && !deckFailures.length && !deckRemoteRequests.length;
    const result = {
      slug, status: passed ? "PASS" : "FAIL", ...detail,
      failedRequestsOrExceptions: deckFailures,
      remoteRequests: deckRemoteRequests.length,
      preexistingStubRemoteRequests: remoteRequests.filter(event => event.params.documentURL === stubUrl).map(event => ({
        url: event.params.request.url, documentURL: event.params.documentURL
      })),
      deck_sha256: createHash("sha256").update(await readFile(deck)).digest("hex").toUpperCase()
    };
    results.push(result);
    console.log(JSON.stringify(result));
    await send("Target.closeTarget", { targetId });
  }
  await writeFile(join(frontend, "scripts", "talk-browser-results.json"),
    JSON.stringify(results, null, 2) + "\n");
  if (results.some(result => result.status !== "PASS")) process.exitCode = 1;
  await send("Browser.close");
} finally {
  ws?.close();
  if (browser.exitCode === null) browser.kill();
}
