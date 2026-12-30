// Tests of the format checks: check-structure.mjs, lint-json.mjs, lint-text.mjs and check-upstream.mjs,
// and of update-games-table.mjs.
// Each case changes one thing in a small valid repository. No network.
//
// Usage: node --test scripts/ci/tests/checks.mjs
import assert from "node:assert/strict";
import { execFileSync, spawnSync } from "node:child_process";
import { chmodSync, mkdirSync, mkdtempSync, readFileSync, rmSync, symlinkSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { after, test } from "node:test";
import { StrictJson } from "../../lib/strict-json.mjs";
import { ListError } from "../../lib/steam-server-list.mjs";
import { UpstreamCheck } from "../check-upstream.mjs";

const CI = resolve(import.meta.dirname, "..");
const ENV = { ...process.env, GIT_CONFIG_NOSYSTEM: "1", GIT_CONFIG_GLOBAL: process.platform === "win32" ? "NUL" : "/dev/null" };
const folders = [];
after(() => folders.forEach((dir) => rmSync(dir, { recursive: true, force: true })));

const ENTRY = `{
  "id": "alpha",
  "game": {
    "slug": "alpha",
    "name": "Alpha"
  },
  "tested": [],
  "definition": {
    "schema_version": 1,
    "resources": [],
    "launch": []
  }
}
`;
const FILES = {
	"catalog.json": '{\n  "format": "gameweaver-catalog-repository",\n  "schema_version": 1,\n  "min_server_version": "0.3.0"\n}\n',
	"README.md": "# Catalog\n\nSee [alpha](games/alpha/README.md#known-limits) and [docs](docs/a.md)\n",
	LICENSE: "MIT\n",
	".gitattributes": "* text=auto eol=lf\n",
	"keys/catalog-signing.pub": "untrusted comment: x\nabc\n",
	"docs/a.md": "# A\n\n## Two words\n\n```text\n[not a link](nowhere.md)\n```\n",
	"games/alpha/game.json": ENTRY,
	"games/alpha/README.md": "# Alpha\n\n## Sources\n\n- [Site](https://example.test/a_(b))\n\n## Known limits\n\n- None\n",
	".gitlab-ci.yml": "stages:\n  - lint\n",
	".gitlab/ci/check.yml": "lint:a:\n  stage: lint\n  script:\n    - echo a\n",
};

/** A repository with FILES and changes: path to text, or null to leave it out. */
function repository(changes = {}, prepare = () => {}) {
	const root = mkdtempSync(join(tmpdir(), "catalog-checks-"));
	folders.push(root);
	for (const [path, text] of Object.entries({ ...FILES, ...changes })) {
		if (text !== null) {
			mkdirSync(dirname(join(root, path)), { recursive: true });
			writeFileSync(join(root, path), text);
		}
	}
	execFileSync("git", ["init", "-q", root], { env: ENV });
	prepare(root);
	return root;
}

function run(script, root, ...args) {
	const done = spawnSync(process.execPath, [join(CI, script), ...args], { encoding: "utf8", env: { ...ENV, GW_CHECK_ROOT: root } });
	return { status: done.status, output: done.stdout + done.stderr };
}

function accepts(script, changes) {
	const { status, output } = run(script, repository(changes));
	assert.equal(status, 0, output);
}

function refuses(script, message, changes, prepare) {
	const { status, output } = run(script, repository(changes, prepare));
	assert.equal(status, 1, `accepted: ${output}`);
	assert.match(output, message);
}

test("the fixture passes every check", () => {
	for (const script of ["check-structure.mjs", "lint-json.mjs", "lint-text.mjs"]) {
		accepts(script);
	}
});

test("structure: only files of the layout", () => {
	for (const path of ["package.json", "ci/x.sh", "games/alpha/logo.svg", "games/alpha/.gitattributes", "docs/images/a.md", "scripts/tool.py", "steam/other.json", ".github/CODEOWNERS"]) {
		refuses("check-structure.mjs", /is not part of the layout/, { [path]: "x\n" });
	}
	refuses("check-structure.mjs", /workflows are never mirrored/, { ".github/workflows/a.yml": "a: b\n" });
	refuses("check-structure.mjs", /belongs on the branch stable only/, { "index.json": "{}\n" });
	refuses("check-structure.mjs", /catalog\.json: is missing/, { "catalog.json": null });
	accepts("check-structure.mjs", { "schemas/game.schema.json": "{}\n", "scripts/ci/a.sh": "x\n", "keys/README.md": "x\n" });
});

test("structure: of the issue templates for GitHub only config.yml", () => {
	accepts("check-structure.mjs", { ".github/ISSUE_TEMPLATE/config.yml": "blank_issues_enabled: false\n" });
	for (const path of [".github/ISSUE_TEMPLATE/bug.yml", ".github/ISSUE_TEMPLATE/bug.md", ".github/ISSUE_TEMPLATE/sub/config.yml", ".github/config.yml"]) {
		refuses("check-structure.mjs", /is not part of the layout/, { [path]: "x\n" });
	}
});

test("structure: text files only", () => {
	refuses("check-structure.mjs", /a Windows line end/, { "docs/a.md": "# A\r\n" });
	refuses("check-structure.mjs", /hidden character U\+202E/, { "docs/a.md": "# A\n\u202e\n" });
	refuses("check-structure.mjs", /line 1 holds the hidden character U\+FEFF/, { "docs/a.md": "\ufeff# A\n" });
	refuses("check-structure.mjs", /not UTF-8/, { "docs/a.md": Buffer.from([0x23, 0x20, 0xff, 0x0a]) });
	refuses("check-structure.mjs", /no newline at the end/, { LICENSE: "MIT" });
	refuses("check-structure.mjs", /larger than 64 KiB/, { "games/alpha/README.md": "x".repeat(65_537) });
	refuses("check-structure.mjs", /would make a download differ/, { ".gitattributes": "docs export-ignore\n" });
	refuses("check-structure.mjs", /would make a download differ/, { ".gitattributes": "*.md eol=crlf\n" });
});

test("structure: no links and no programs outside scripts/", { skip: process.platform === "win32" }, () => {
	refuses("check-structure.mjs", /links, submodules/, {}, (root) => symlinkSync("/etc/passwd", join(root, "docs/b.md")));
	refuses("check-structure.mjs", /links, submodules/, {}, (root) => symlinkSync("nowhere", join(root, "docs/b.md")));
	refuses("check-structure.mjs", /only shell scripts may be executable/, {}, (root) => {
		chmodSync(join(root, "docs/a.md"), 0o755);
		execFileSync("git", ["-C", root, "add", "-A"], { env: ENV });
	});
});

test("structure: an entry is named after its folder and documented", () => {
	const at = (slug) => ({ "games/alpha/game.json": null, "games/alpha/README.md": null, "README.md": "# C\n", [`games/${slug}/game.json`]: ENTRY.replaceAll('"alpha"', JSON.stringify(slug)), [`games/${slug}/README.md`]: FILES["games/alpha/README.md"] });
	accepts("check-structure.mjs", at("alpha-2"));
	refuses("check-structure.mjs", /a slug has lower-case/, at("Alpha"));
	refuses("check-structure.mjs", /a slug has lower-case/, at("a--b"));
	refuses("check-structure.mjs", /must be the folder name, alpha/, { "games/alpha/game.json": ENTRY.replace('"slug": "alpha"', '"slug": "beta"') });
	refuses("check-structure.mjs", /game\.json: is missing/, { "games/alpha/game.json": null });
	refuses("check-structure.mjs", /needs the section "## Sources"/, { "games/alpha/README.md": null });
	refuses("check-structure.mjs", /needs the section "## Known limits"/, { "games/alpha/README.md": "# Alpha\n\n## Sources\n" });
});

test("json: a key twice in one object is refused, however it is written", () => {
	const twice = (key) => ({ "games/alpha/game.json": ENTRY.replace('    "launch": []', `    "launch": [],\n    ${key}: 2`) });
	refuses("lint-json.mjs", /line 12: the key "schema_version" appears twice/, twice('"schema_version"'));
	refuses("lint-json.mjs", /appears twice/, twice('"schema\\u005fversion"'));
	refuses("lint-json.mjs", /appears twice/, { "steam/overrides.json": '{"a": [{"b": 1, "b": 1}]}\n' });
	accepts("lint-json.mjs", { "steam/overrides.json": '{"a": [{"b": 1}, {"b": 1}], "b": {"a": 1}}\n' });
});

test("json: syntax errors name the line", () => {
	for (const text of ["{\n  'a': 1\n}\n", '{\n  "a": 1,\n}\n', '{\n  "a": 01\n}\n', '{\n  "a" 1\n}\n', '{\n  "a": 1 // x\n}\n', "{\n  a: 1\n}\n", "{}\n{}\n", "[1 2]\n", "", '{"a": "\u0001"}\n']) {
		assert.throws(() => StrictJson.parse(text), /^JsonError|line \d+: /, text);
		assert.throws(() => JSON.parse(text), undefined, text);
	}
	assert.throws(() => StrictJson.parse("[".repeat(5000)), /nested too deeply/);
});

test("json: reads what JSON.parse reads", () => {
	for (const value of [null, true, -1.5e300, "", 'a"\\\n\u2028é😀', [], {}, [[], {}], { a: { b: [1, { "": "c" }] }, __proto__x: 1 }]) {
		const text = JSON.stringify(value, null, 2);
		assert.equal(StrictJson.render(StrictJson.parse(text)), `${text}\n`);
	}
});

test("json: --write puts a file in order and changes no value", () => {
	const messy = '{"definition": {"launch": [], "resources": [], "schema_version": 1}, "tested": [],\n"game": {"name": "Alpha", "slug": "alpha"}, "id": "alpha"}';
	refuses("lint-json.mjs", /run node scripts\/ci\/lint-json\.mjs --write/, { "games/alpha/game.json": messy });
	const root = repository({ "games/alpha/game.json": messy });
	assert.equal(run("lint-json.mjs", root, "--write").status, 0);
	assert.equal(run("lint-json.mjs", root).status, 0);
	assert.equal(execFileSync("git", ["hash-object", "--no-filters", join(root, "games/alpha/game.json")], { encoding: "utf8" }), execFileSync("git", ["hash-object", "--stdin"], { input: ENTRY, encoding: "utf8" }));
});

test("text: links lead somewhere", () => {
	const page = (body) => ({ "docs/a.md": `# A\n\n${body}\n` });
	accepts("lint-text.mjs", page("[up](../README.md), [folder](../games), [here](#a), [web](https://example.test) and `[code](x.md)`"));
	refuses("lint-text.mjs", /b\.md leads nowhere/, page("[b](b.md)"));
	refuses("lint-text.mjs", /leads nowhere/, page("[out](../../secret.md)"));
	refuses("lint-text.mjs", /no heading #limits/, page("[b](../games/alpha/README.md#limits)"));
	for (const target of ["http://example.test", "javascript:alert(1)", "//example.test", "mailto:a@example.test"]) {
		refuses("lint-text.mjs", /must be https or a path/, page(`[b](${target})`));
	}
	refuses("lint-text.mjs", /a picture/, page("![b](https://example.test/a.png)"));
});

test("text: Markdown form", () => {
	refuses("lint-text.mjs", /must be the title/, { "docs/a.md": "Text\n" });
	refuses("lint-text.mjs", /a second title/, { "docs/a.md": "# A\n\n# B\n" });
	refuses("lint-text.mjs", /skips a level/, { "docs/a.md": "# A\n\n### B\n" });
	refuses("lint-text.mjs", /line 3: the code block is not closed/, { "docs/a.md": "# A\n\n```bash\nx\n" });
	refuses("lint-text.mjs", /without a language/, { "docs/a.md": "# A\n\n```\nx\n```\n" });
	refuses("lint-text.mjs", /blanks at the end/, { "docs/a.md": "# A \n" });
	accepts("lint-text.mjs", { ".gitlab/merge_request_templates/Default.md": "## Summary\n\n## Checklist\n" });
});

test("text: YAML form", () => {
	const job = (text) => ({ ".gitlab/ci/other.yml": text });
	accepts("lint-text.mjs", job("lint:b:\n  script:\n    - echo &x\n"));
	refuses("lint-text.mjs", /lint:a is defined in \.gitlab\/ci\/check\.yml already/, job("lint:a:\n  script: x\n"));
	refuses("lint-text.mjs", /anchors and merge keys/, job("lint:b: &b\n  script: x\n"));
	refuses("lint-text.mjs", /anchors and merge keys/, job("lint:b:\n  <<: *b\n"));
	refuses("lint-text.mjs", /a tab/, job("lint:b:\n\tscript: x\n"));
	refuses("lint-text.mjs", /multiple of two/, job("lint:b:\n   script: x\n"));
});

test("upstream: names what is gone", async () => {
	const body = (value) => Buffer.from(JSON.stringify(value));
	const answers = { "https://api.example.test/ok": body({ latest: { release: "1.2" } }), "https://api.example.test/moved": body({ latest: {} }), "https://api.example.test/html": Buffer.from("<html>") };
	const client = {
		get: async (url) => {
			if (!answers[url]) {
				throw new ListError("api.example.test answered HTTP 404");
			}
			return answers[url];
		},
	};
	const check = async (path, selector = "$.latest.release", allowed = ["*.example.test"]) => {
		const found = [];
		const entry = { version_check: { allowed_download_hosts: allowed, config: { url: `https://api.example.test/${path}`, version_selector: selector } } };
		await new UpstreamCheck([["games/a/game.json", entry]], { add: (_, message) => found.push(message) }, client).run();
		return found.join("\n");
	};
	assert.equal(await check("ok"), "");
	assert.equal(await check("html", "version ([0-9.]+)"), "");
	assert.equal(await check("moved", "$.versions[0].id"), "");
	assert.match(await check("moved"), /finds no version any more/);
	assert.match(await check("html"), /no longer answers with JSON/);
	assert.match(await check("gone"), /HTTP 404/);
	assert.match(await check("ok", "$.latest.release", ["example.test"]), /not one of allowed_download_hosts/);
});

const TABLE = "../update-games-table.mjs";
const MARKED = "# Catalog\n\n<!-- games:start -->\nold\n<!-- games:end -->\n\nAfter\n";

/** Files of one entry with the given name and further fields. */
function game(slug, name, info = {}, tested = []) {
	return {
		[`games/${slug}/game.json`]: `${JSON.stringify({ id: slug, game: { slug, name, ...info }, tested }, null, 2)}\n`,
		[`games/${slug}/README.md`]: FILES["games/alpha/README.md"],
	};
}

/** Writes the table and returns the repository and its README. */
function table(changes) {
	const root = repository({ "README.md": MARKED, ...changes });
	const { status, output } = run(TABLE, root);
	assert.equal(status, 0, output);
	return { root, readme: readFileSync(join(root, "README.md"), "utf8") };
}

test("games table: written from the entries, sorted by name", () => {
	const tested = [{ game_version: "1.0", os: "linux", date: "2027-01-15" }];
	const { root, readme } = table({
		...game("alpha", "Zulu", { supports_linux: true, supports_windows: false }),
		...game("beta", "echo", { supports_linux: true, supports_windows: true }, tested),
		...game("gamma", "Delta", { supports_windows: true }),
	});
	const rows = [
		"| Game | Folder | Tested on a real server | Host systems |",
		"| --- | --- | --- | --- |",
		"| Delta | [games/gamma](games/gamma/README.md) | No | Windows |",
		"| echo | [games/beta](games/beta/README.md) | Yes | Linux, Windows |",
		"| Zulu | [games/alpha](games/alpha/README.md) | No | Linux |",
	];
	assert.equal(readme, MARKED.replace("old", `\n${rows.join("\n")}\n`));
	assert.equal(run(TABLE, root, "--check").status, 0);
});

test("games table: --check names the command and writes nothing", () => {
	const root = repository({ "README.md": MARKED });
	const { status, output } = run(TABLE, root, "--check");
	assert.equal(status, 1, output);
	assert.match(output, /not current; run node scripts\/update-games-table\.mjs/);
	assert.equal(readFileSync(join(root, "README.md"), "utf8"), MARKED);
});

test("games table: a name cannot add cells, links, HTML or lines", () => {
	const name = "A | B [x](javascript:alert(1)) <img src=x> <!-- games:end --> `c\n# D";
	const { root, readme } = table(game("alpha", name));
	const row = readme.split("\n").find((line) => line.includes("[games/alpha]"));
	assert.ok(row.startsWith("| A \\| B \\[x\\]\\(javascript\\:alert\\(1\\)\\) \\<img src\\=x\\> \\<\\!\\-\\- games\\:end \\-\\-\\> \\`c \\# D | "), row);
	assert.equal(row.replace(/\\./g, "").split("|").length, 6, row);
	for (const script of ["check-structure.mjs", "lint-text.mjs"]) {
		const { status, output } = run(script, root);
		assert.equal(status, 0, output);
	}
	assert.equal(run(TABLE, root, "--check").status, 0);
});

test("games table: what cannot be used is refused", () => {
	const markers = /needs the line <!-- games:start -->/;
	for (const readme of ["# C\n", "# C\n\n<!-- games:end -->\n<!-- games:start -->\n", `${MARKED}<!-- games:end -->\n`]) {
		refuses(TABLE, markers, { "README.md": readme });
	}
	refuses(TABLE, /game\.name is missing/, { "README.md": MARKED, ...game("alpha", " ") });
	refuses(TABLE, /is not JSON/, { "README.md": MARKED, "games/alpha/game.json": "{\n" });
	refuses(TABLE, /not a slug/, { "README.md": MARKED, "games/alpha/game.json": null, ...game("a)b", "A") });
});
