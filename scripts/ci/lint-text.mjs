// Checks the Markdown and YAML files. No network and no packages: the pipeline image has only Node.
//
// Usage: node scripts/ci/lint-text.mjs
//        node scripts/ci/lint-text.mjs --external
//   --external     request every https link instead and report the ones that do not answer. Scheduled
//                  pipelines only: a merge request must not make the runner contact other hosts
//   GW_CHECK_ROOT  another working tree to check (for the tests)
//
// Markdown: one title in the first line, headings that do not skip a level, closed code blocks with a
// language, no trailing blanks or tabs, no pictures, https links only, and relative links and anchors
// that exist.
// YAML: the pipeline files use two-space indentation, no tabs, no anchors or merge keys, and no job
// or key defined twice - GitLab would silently use the last one. GitLab checks the rest itself when
// it creates the pipeline.
// Exit: 0 ok; 1 problems, one per line.
import { posix } from "node:path";
import { Report, Repository } from "../lib/repository.mjs";

const LINK = /(!?)\[(?:[^\]\\]|\\.)*\]\(([^()\s]*(?:\([^()\s]*\)[^()\s]*)*)(?:\s+"[^"]*")?\)/g;

/** A Markdown file: its lines outside code, links and heading anchors. */
class Markdown {
	constructor(path, text) {
		this.path = path;
		// A merge request template is a form that starts with its first section, not a page with a title.
		this.form = path.startsWith(".gitlab/merge_request_templates/") || path.startsWith(".github/");
		this.lines = text.split("\n");
		this.problems = [];
		this.headings = [];
		this.links = [];
		this.#read();
	}

	/** The id GitLab and GitHub give a heading. */
	static slug(heading) {
		const plain = heading.replace(/`([^`]*)`/g, "$1").replace(/\[([^\]]*)\]\([^)]*\)/g, "$1");
		return plain.trim().toLowerCase().replace(/[^\p{L}\p{N}_ -]/gu, "").replace(/ /g, "-");
	}

	get anchors() {
		const seen = new Map();
		return new Set(
			this.headings.map(({ text }) => {
				const slug = Markdown.slug(text);
				const count = seen.get(slug) ?? 0;
				seen.set(slug, count + 1);
				return count === 0 ? slug : `${slug}-${count}`;
			}),
		);
	}

	#read() {
		let fence = null;
		let level = this.form ? 1 : 0;
		for (const [i, line] of this.lines.entries()) {
			const add = (message) => this.problems.push(`line ${i + 1}: ${message}`);
			if (/[ \t]$/.test(line)) {
				add("blanks at the end of the line");
			}
			if (line.includes("\t")) {
				add("a tab");
			}
			const mark = /^\s*(```+|~~~+)(.*)$/.exec(line);
			if (fence !== null) {
				if (mark && mark[1].startsWith(fence.mark) && mark[2].trim() === "") {
					fence = null;
				}
				continue;
			}
			if (mark) {
				fence = { mark: mark[1], line: i + 1 };
				if (mark[2].trim() === "") {
					add("a code block without a language");
				}
				continue;
			}
			const heading = /^(#{1,6}) (.+)$/.exec(line);
			if (heading) {
				const depth = heading[1].length;
				if (depth > level + 1) {
					add("the heading skips a level");
				}
				if (depth === 1 && this.headings.length > 0) {
					add("a second title");
				}
				level = depth;
				this.headings.push({ text: heading[2] });
			}
			for (const [, picture, target] of line.replace(/`[^`]*`/g, "``").matchAll(LINK)) {
				if (picture) {
					add("a picture; the repository holds no artwork");
				} else {
					this.links.push({ line: i + 1, target });
				}
			}
		}
		if (fence !== null) {
			this.problems.push(`line ${fence.line}: the code block is not closed`);
		}
		if (!this.form && !/^# \S/.test(this.lines[0])) {
			this.problems.push("line 1: must be the title, such as # Valheim");
		}
	}
}

class TextCheck {
	constructor(repository, report) {
		this.repository = repository;
		this.report = report;
		this.paths = repository.paths();
		this.folders = new Set(this.paths.flatMap((path) => path.split("/").slice(0, -1).map((_, i, parts) => parts.slice(0, i + 1).join("/"))));
		this.documents = new Map(this.paths.filter((path) => path.endsWith(".md")).map((path) => [path, new Markdown(path, repository.text(path))]));
	}

	markdown() {
		for (const [path, document] of this.documents) {
			for (const problem of document.problems) {
				this.report.add(path, problem);
			}
			for (const { line, target } of document.links) {
				const reason = this.#link(path, target);
				if (reason) {
					this.report.add(path, `line ${line}: ${reason}`);
				}
			}
		}
		return this.documents.size;
	}

	#link(path, target) {
		if (/^https:\/\/\S+$/.test(target)) {
			return null;
		}
		if (target === "" || /^[a-z][a-z0-9+.-]*:/i.test(target) || target.startsWith("//")) {
			return `the link ${target} must be https or a path in this repository`;
		}
		const [file, anchor] = target.split("#");
		const to = file === "" ? path : posix.normalize(posix.join(posix.dirname(path), decodeURI(file))).replace(/\/$/, "");
		if (!this.paths.includes(to) && !this.folders.has(to)) {
			return `the link ${target} leads nowhere`;
		}
		if (anchor !== undefined && !this.documents.get(to)?.anchors.has(anchor)) {
			return `${to} has no heading #${anchor}`;
		}
		return null;
	}

	yaml() {
		const files = this.paths.filter((path) => path.endsWith(".yml"));
		const defined = new Map();
		for (const path of files) {
			for (const [i, line] of this.repository.text(path).split("\n").entries()) {
				const add = (message) => this.report.add(path, `line ${i + 1}: ${message}`);
				if (/[ \t]$/.test(line)) {
					add("blanks at the end of the line");
				}
				if (line.includes("\t")) {
					add("a tab");
				}
				if (/^\s*(#|$)/.test(line)) {
					continue;
				}
				if (/^ *(?=[^ ])/.exec(line)[0].length % 2 !== 0) {
					add("indentation that is not a multiple of two");
				}
				if (/(^|\s)<<:|:\s+[&*][A-Za-z]/.test(line)) {
					add("anchors and merge keys are not used here; use extends");
				}
				const key = /^([^\s#][^:]*(?::[^\s:]+)*):(\s|$)/.exec(line)?.[1];
				// Every file may set these; GitLab merges them.
				if (key !== undefined && !(key === "variables" || key === "include")) {
					if (defined.has(key)) {
						add(`${key} is defined in ${defined.get(key)} already`);
					}
					defined.set(key, path);
				}
			}
		}
		return files.length;
	}

	async external() {
		const targets = new Map();
		for (const [path, document] of this.documents) {
			for (const { line, target } of document.links) {
				if (target.startsWith("https://") && !targets.has(target)) {
					targets.set(target, `line ${line} of ${path}`);
				}
			}
		}
		for (const [target, where] of targets) {
			const answer = await TextCheck.#ask(target);
			if (answer !== null) {
				this.report.add(where, `${target} ${answer}`);
			}
		}
		return targets.size;
	}

	/** Null when the page exists. Sites that refuse scripts (401, 403, 429) count as existing. */
	static async #ask(target) {
		for (const method of ["HEAD", "GET"]) {
			try {
				const response = await fetch(target.split("#")[0], {
					method,
					headers: { "user-agent": "link-check/1.0 (weekly, few requests)" },
					signal: AbortSignal.timeout(20_000),
				});
				await response.body?.cancel();
				if (response.ok || [401, 403, 429].includes(response.status)) {
					return null;
				}
				if (method === "GET") {
					return `answers HTTP ${response.status}`;
				}
			} catch (error) {
				if (method === "GET") {
					return `gives no answer (${error.cause?.code ?? error.name})`;
				}
			}
		}
		return null;
	}
}

const external = process.argv[2] === "--external";
if (process.argv.length > (external ? 3 : 2)) {
	process.stderr.write("usage: node scripts/ci/lint-text.mjs [--external]\n");
	process.exit(1);
}
const report = new Report("lint-text");
const check = new TextCheck(new Repository(), report);
if (external) {
	report.finish(`${await check.external()} links asked`);
} else {
	const markdown = check.markdown();
	report.finish(`${markdown} Markdown and ${check.yaml()} YAML files`);
}
