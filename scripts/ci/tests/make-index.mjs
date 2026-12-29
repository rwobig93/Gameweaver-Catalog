// Writes an index as gw-server does, for the publish tests. On purpose without scripts/lib/, so a
// mistake there cannot hide itself.
//
// Usage: node scripts/ci/tests/make-index.mjs <tree> <commit> <created_at> <output>
import { execFileSync } from "node:child_process";
import { createHash } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";

const [tree, commit, createdAt, output] = process.argv.slice(2);
const paths = execFileSync("find", [".", "-type", "f"], { cwd: tree, encoding: "utf8" })
	.split("\n")
	.filter(Boolean)
	.map((path) => path.slice(2))
	.sort((a, b) => Buffer.compare(Buffer.from(a), Buffer.from(b)));
const slugs = paths.flatMap((path) => path.match(/^games\/(.+)\/game\.json$/)?.[1] ?? []).sort();
const index = {
	format: "gameweaver-catalog-index",
	schema_version: 1,
	sequence: 1,
	created_at: createdAt,
	commit,
	min_server_version: "0.3.0",
	files: paths.map((path) => {
		const bytes = readFileSync(`${tree}/${path}`);
		return { path, size: bytes.length, sha256: createHash("sha256").update(bytes).digest("hex") };
	}),
	games: slugs.map((slug) => ({ slug, path: `games/${slug}/game.json`, min_server_version: "0.3.0", min_woven_version: "0.3.0" })),
};
writeFileSync(output, `${JSON.stringify(index, null, 2)}\n`);
