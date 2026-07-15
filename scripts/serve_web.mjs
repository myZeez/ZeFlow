import { createReadStream, existsSync, statSync } from "node:fs";
import { createServer } from "node:http";
import { extname, join, normalize } from "node:path";

const root = normalize(join(process.cwd(), "build", "web"));
const port = 8080;
const host = "127.0.0.1";

const types = new Map([
  [".html", "text/html; charset=utf-8"],
  [".js", "text/javascript; charset=utf-8"],
  [".css", "text/css; charset=utf-8"],
  [".json", "application/json; charset=utf-8"],
  [".png", "image/png"],
  [".svg", "image/svg+xml"],
  [".ico", "image/x-icon"],
  [".wasm", "application/wasm"],
]);

createServer((request, response) => {
  const url = new URL(request.url ?? "/", `http://${host}:${port}`);
  const requested = normalize(join(root, decodeURIComponent(url.pathname)));
  const fallback = join(root, "index.html");
  const file = requested.startsWith(root) && existsSync(requested) && statSync(requested).isFile()
    ? requested
    : fallback;

  response.writeHead(200, {
    "content-type": types.get(extname(file)) ?? "application/octet-stream",
  });
  createReadStream(file).pipe(response);
}).listen(port, host);
