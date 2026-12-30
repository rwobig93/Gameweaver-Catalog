// Checks which files the repository may hold, before anything reads their content.
//
// Usage: node scripts/ci/check-structure.mjs
//   GW_CHECK_ROOT  another working tree to check (for the tests)
//
// Refused:
//   - a file outside the layout below; gw-server has the same rule, this one also names the scripts
//   - links, submodules, programs outside scripts/, names that differ only in case
//   - files that are not UTF-8 text with \n line ends, hold hidden characters, or are too large, so
//     no pictures or archives: artwork belongs to its owners
//   - .gitattributes rules that make a download differ from the commit: the index lists every file
//   - workflows for GitHub, which the mirror never pushes
//   - an entry whose folder, id and slug differ, or without a README.md that names its sources
// Exit: 0 ok; 1 problems, one per line.
import { Report, Repository } from "../lib/repository.mjs";

const KIB = 1024;
const SLUG = /^[a-z0-9]+(-[a-z0-9]+)*$/;
/** What may be where, with the largest size. The first pattern that matches counts. */
const LAYOUT = [
	[/^catalog\.json$/, 16 * KIB],
	[/^(README|CONTRIBUTING)\.md$/, 64 * KIB],
	[/^LICENSE$/, 16 * KIB],
	[/^\.(editorconfig|gitattributes|gitignore|gitlab-ci\.yml)$/, 64 * KIB],
	[/^games\/[^/]+\/game\.json$/, 512 * KIB],
	[/^games\/[^/]+\/README\.md$/, 64 * KIB],
	[/^steam\/(servers|overrides)\.json$/, 1024 * KIB],
	[/^schemas\/[a-z]+\.schema\.json$/, 512 * KIB],
	[/^keys\/(README\.md|[a-z-]+\.pub)$/, 16 * KIB],
	[/^docs\/[a-z0-9-]+\.md$/, 128 * KIB],
	[/^\.gitlab\/(image-pins\.env|ci\/[a-z-]+\.yml|merge_request_templates\/[A-Za-z]+\.md)$/, 64 * KIB],
	[/^\.github\/PULL_REQUEST_TEMPLATE\.md$/, 16 * KIB],
	[/^\.github\/ISSUE_TEMPLATE\/config\.yml$/, 16 * KIB],
	[/^scripts\/([a-z-]+\/)*[a-z0-9-]+\.(sh|mjs)$/, 128 * KIB],
];
const MAX_FILES = 10_000;
/** Attributes that change content on the way into a download or a checkout. */
const CHANGING_ATTRIBUTE = /(^|\s)(export-ignore|export-subst|ident|filter=|working-tree-encoding=|eol=crlf)/;
const HIDDEN = /[\p{Cf}\p{Co}\p{Zl}\p{Zp}\u0000-\u0008\u000b-\u001f\u007f-\u009f]/u;

class StructureCheck {
	constructor(repository, report) {
		this.repository = repository;
		this.report = report;
		this.paths = repository.paths();
		this.modes = repository.modes();
	}

	run() {
		if (this.paths.length > MAX_FILES) {
			this.report.add(".", `more than ${MAX_FILES} files`);
			return;
		}
		const lower = new Map();
		for (const path of this.paths) {
			const other = lower.get(path.toLowerCase());
			if (other !== undefined) {
				this.report.add(path, `differs from ${other} only in case`);
			}
			lower.set(path.toLowerCase(), path);
			this.#file(path);
		}
		for (const path of ["catalog.json", "README.md", "LICENSE", "keys/catalog-signing.pub"]) {
			if (!this.paths.includes(path)) {
				this.report.add(path, "is missing");
			}
		}
		this.#games();
	}

	#file(path) {
		const add = (message) => this.report.add(path, message);
		const mode = this.modes.get(path);
		if (mode === "120000" || mode === "160000" || !this.repository.stat(path).isFile()) {
			add("links, submodules and special files are not allowed");
			return;
		}
		if (mode === "100755" && !/^scripts\/.*\.sh$/.test(path)) {
			add("only shell scripts may be executable");
		}
		if (/^\.github\/workflows(\/|$)/.test(path)) {
			add("workflows are never mirrored to GitHub");
			return;
		}
		if (/^index\.json(\.minisig2)?$/.test(path)) {
			add("belongs on the branch stable only, where the pipeline writes it");
			return;
		}
		const limit = LAYOUT.find(([pattern]) => pattern.test(path))?.[1];
		if (limit === undefined) {
			add("is not part of the layout (docs/entries.md#files)");
			return;
		}
		if (this.repository.stat(path).size > limit) {
			add(`is larger than ${limit / KIB} KiB`);
			return;
		}
		this.#text(path, add);
	}

	#text(path, add) {
		const bytes = this.repository.bytes(path);
		let text;
		try {
			text = new TextDecoder("utf-8", { fatal: true, ignoreBOM: true }).decode(bytes);
		} catch {
			add("is not UTF-8 text");
			return;
		}
		const at = text.search(HIDDEN);
		if (at >= 0) {
			const what = text[at] === "\r" ? "a Windows line end" : `the hidden character U+${text.codePointAt(at).toString(16).toUpperCase().padStart(4, "0")}`;
			add(`line ${text.slice(0, at).split("\n").length} holds ${what}`);
		}
		if (text !== "" && !text.endsWith("\n")) {
			add("has no newline at the end");
		}
		if (path === ".gitattributes") {
			for (const [i, line] of text.split("\n").entries()) {
				if (!line.startsWith("#") && CHANGING_ATTRIBUTE.test(line)) {
					add(`line ${i + 1} would make a download differ from the commit`);
				}
			}
		}
	}

	#games() {
		const folders = new Set(this.paths.filter((p) => p.startsWith("games/")).map((p) => p.split("/")[1]));
		for (const folder of folders) {
			const [file, readme] = [`games/${folder}/game.json`, `games/${folder}/README.md`];
			if (!SLUG.test(folder)) {
				this.report.add(`games/${folder}`, "a slug has lower-case letters, digits and single hyphens only");
			}
			if (!this.paths.includes(file)) {
				this.report.add(file, "is missing");
				continue;
			}
			let entry;
			try {
				entry = JSON.parse(this.repository.text(file));
			} catch {
				continue; // lint-json.mjs names the line
			}
			if (entry?.id !== folder || entry?.game?.slug !== folder) {
				this.report.add(file, `id and game.slug must be the folder name, ${folder}`);
			}
			const text = this.paths.includes(readme) ? this.repository.text(readme) : "";
			for (const heading of ["## Sources", "## Known limits"]) {
				if (!text.split("\n").includes(heading)) {
					this.report.add(readme, `needs the section "${heading}"`);
				}
			}
		}
	}
}

const report = new Report("check-structure");
const check = new StructureCheck(new Repository(), report);
check.run();
report.finish(`${check.paths.length} files fit the layout`);
