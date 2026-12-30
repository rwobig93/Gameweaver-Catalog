// The files of this repository as git has them: tracked files plus new ones that are not ignored.
// Shared by the checks in scripts/ci/.
import { execFileSync } from "node:child_process";
import { existsSync, lstatSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";

export class Repository {
	constructor(root = process.env.GW_CHECK_ROOT ?? resolve(import.meta.dirname, "../..")) {
		this.root = root;
	}

	#git(...args) {
		return execFileSync("git", ["-C", this.root, "-c", "core.quotePath=false", ...args], { encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
	}

	/** Paths with `/`, sorted. A file deleted but not yet staged is left out. */
	paths() {
		const listed = this.#git("ls-files", "-z", "--cached", "--others", "--exclude-standard").split("\0").filter(Boolean);
		return [...new Set(listed)].filter((path) => existsSync(join(this.root, path)) || lstatSync(join(this.root, path), { throwIfNoEntry: false })).sort();
	}

	/** The mode git stores for each tracked path, such as 100644 or 120000. */
	modes() {
		const rows = this.#git("ls-files", "-z", "--stage").split("\0").filter(Boolean);
		return new Map(rows.map((row) => [row.slice(row.indexOf("\t") + 1), row.slice(0, row.indexOf(" "))]));
	}

	stat(path) {
		return lstatSync(join(this.root, path));
	}

	bytes(path) {
		return readFileSync(join(this.root, path));
	}

	text(path) {
		return this.bytes(path).toString("utf8");
	}
}

/** Collects findings of a check and ends the process with them. */
export class Report {
	#problems = [];

	constructor(name) {
		this.name = name;
	}

	add(file, message) {
		// Names and content are untrusted: nothing that steers a terminal or a GitLab log section.
		this.#problems.push(`${file}: ${message}`.replace(/[\p{Cc}\p{Cf}\p{Zl}\p{Zp}]/gu, "?").slice(0, 400));
	}

	get count() {
		return this.#problems.length;
	}

	finish(done) {
		for (const problem of this.#problems) {
			process.stderr.write(`[fail] ${problem}\n`);
		}
		if (this.count > 0) {
			process.stderr.write(`${this.name}: ${this.count} problem(s)\n`);
			process.exitCode = 1;
		} else {
			process.stdout.write(`[ ok ] ${done}\n`);
		}
	}
}
