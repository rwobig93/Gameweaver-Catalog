// Stand-in for the package registry of Gameweaver: serves the files of a directory by path, without
// the query. Used by scripts/ci/tests/compatibility.sh only; listens on 127.0.0.1.
//
// Usage: node scripts/ci/tests/stub-packages.mjs <port file> <directory>
//   <directory>/<path> answers /<path>; <directory>/packages.json answers the package list
import { existsSync, readFileSync, statSync, writeFileSync } from "node:fs";
import { createServer } from "node:http";
import { join, normalize } from "node:path";

const [portFile, root] = process.argv.slice(2);
const server = createServer((req, res) => {
	const { pathname } = new URL(req.url, "http://127.0.0.1");
	const file = join(root, normalize(pathname === "/packages" ? "/packages.json" : pathname.replace(/^\/packages\//, "/")));
	if (req.method !== "GET" || !existsSync(file) || !statSync(file).isFile()) {
		res.writeHead(404).end();
		return;
	}
	res.writeHead(200).end(readFileSync(file));
});
server.listen(0, "127.0.0.1", () => writeFileSync(portFile, String(server.address().port)));
