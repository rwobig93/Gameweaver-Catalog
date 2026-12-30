// Stand-in for GitHub: git over smart HTTP on local bare repositories, and the one API request the
// mirror makes. Used by scripts/ci/tests/mirror-github.sh only; listens on 127.0.0.1.
//
// From Gameweaver v0.2.0 (9440d00), scripts/ci/tests/stub-github.mjs, without the releases.
//
// Usage: node scripts/ci/tests/stub-github.mjs <port file> <request log> <repository root>
//   Writes the chosen port to <port file> once listening and appends "METHOD /path STATUS" per
//   request to <request log>. /<owner>/<name>.git is <repository root>/<owner>/<name>.git.
// Env: STUB_TOKEN  the token every API request (Bearer) and push (Basic, any user) must carry
// Control endpoint (no token): POST /__config {"push": bool, "permission": bool} (refuse pushes;
//   report no push permission)
//
// Like GitHub: anyone can list the refs of a public repository, and a push without credentials gets
// 401 and is repeated with them.
import { spawn } from "node:child_process";
import { appendFileSync, existsSync, writeFileSync } from "node:fs";
import { createServer } from "node:http";
import { join } from "node:path";

const [portFile, logFile, repoRoot] = process.argv.slice(2);
const token = process.env.STUB_TOKEN;
if (!portFile || !logFile || !repoRoot || !token) {
	console.error("usage: STUB_TOKEN=<t> node stub-github.mjs <port file> <request log> <repository root>");
	process.exit(2);
}
const config = { push: true, permission: true };

const pktLine = (s) => (s.length + 4).toString(16).padStart(4, "0") + s;

/** Runs a git service on the repository; the response starts with `head`. */
function gitService(send, args, type, head, body) {
	const git = spawn("git", args, { stdio: ["pipe", "pipe", "inherit"] });
	const out = [Buffer.from(head)];
	git.stdout.on("data", (c) => out.push(c));
	git.on("close", (code) => send(code === 0 ? 200 : 500, Buffer.concat(out), { "Content-Type": type }));
	git.stdin.on("error", () => {});
	git.stdin.end(body);
}

function handleGit(req, send, url, body) {
	const m = url.pathname.match(/^\/([A-Za-z0-9-]+\/[A-Za-z0-9._-]+\.git)\/(info\/refs|git-upload-pack|git-receive-pack)$/);
	const dir = m && join(repoRoot, m[1]);
	if (!m || !existsSync(dir)) return send(404, { message: "Repository not found." });
	const service = m[2] === "info/refs" ? url.searchParams.get("service") : m[2];
	if (service !== "git-upload-pack" && service !== "git-receive-pack") return send(403, { message: "Forbidden" });
	if (service === "git-receive-pack") {
		const basic = Buffer.from((req.headers.authorization ?? "").replace(/^Basic /, ""), "base64").toString();
		if (basic.slice(basic.indexOf(":") + 1) !== token) {
			return send(401, { message: "Unauthorized" }, { "WWW-Authenticate": 'Basic realm="GitHub"' });
		}
	}
	const command = service.slice("git-".length);
	if (m[2] === "info/refs") {
		const head = `${pktLine(`# service=${service}\n`)}0000`;
		return gitService(send, [command, "--stateless-rpc", "--advertise-refs", dir], `application/x-${service}-advertisement`, head, "");
	}
	if (service === "git-receive-pack" && !config.push) return send(403, { message: "Permission denied" });
	return gitService(send, [command, "--stateless-rpc", dir], `application/x-${service}-result`, "", body);
}

function handle(req, send, url, body) {
	if (url.pathname === "/__config" && req.method === "POST") {
		Object.assign(config, JSON.parse(body.toString("utf8")));
		return send(200, config);
	}
	const api = url.pathname.match(/^\/api\/repos\/([A-Za-z0-9-]+\/[A-Za-z0-9._-]+)$/);
	if (!api) return handleGit(req, send, url, body);
	if (req.headers.authorization !== `Bearer ${token}`) return send(401, { message: "Bad credentials" });
	if (req.method !== "GET" || !existsSync(join(repoRoot, `${api[1]}.git`))) return send(404, { message: "Not Found" });
	return send(200, { permissions: { pull: true, push: config.permission } });
}

const server = createServer((req, res) => {
	const chunks = [];
	req.on("data", (c) => chunks.push(c));
	req.on("end", () => {
		const url = new URL(req.url, "http://127.0.0.1");
		const send = (status, payload, headers = {}) => {
			if (!url.pathname.startsWith("/__")) appendFileSync(logFile, `${req.method} ${url.pathname} ${status}\n`);
			res.writeHead(status, { "Content-Type": "application/json", ...headers });
			res.end(Buffer.isBuffer(payload) ? payload : JSON.stringify(payload));
		};
		handle(req, send, url, Buffer.concat(chunks));
	});
});
server.listen(0, "127.0.0.1", () => writeFileSync(portFile, String(server.address().port)));
