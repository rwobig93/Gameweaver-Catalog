// Writes the table of games in README.md from the entries, between the lines `<!-- games:start -->`
// and `<!-- games:end -->`. Run it after you add, rename or record a test of a game. No network.
//
// Usage: node scripts/update-games-table.mjs [--check]
//   --check        write nothing and fail when the table is not current
//   GW_CHECK_ROOT  another working tree (for the tests)
//
// A game is tested when `tested` of its entry is not empty (docs/entries.md#record-a-test).
// Exit: 0 written or current; 1 not current, or an entry or the markers cannot be used.
import { writeFileSync } from "node:fs";
import { join } from "node:path";
import { Report, Repository } from "./lib/repository.mjs";

const START = "<!-- games:start -->";
const END = "<!-- games:end -->";
const ENTRY = /^games\/([^/]+)\/game\.json$/;
const SLUG = /^[a-z0-9]+(-[a-z0-9]+)*$/;
const SYSTEMS = [
	["supports_linux", "Linux"],
	["supports_windows", "Windows"],
];
const COMMAND = "node scripts/update-games-table.mjs";

class GamesTable {
	constructor(repository, report) {
		this.repository = repository;
		this.report = report;
	}

	/** A name as plain text in a table cell: entries are untrusted, so no Markdown or HTML of theirs counts. */
	static cell(name) {
		const line = name.replace(/[\s\p{Cc}\p{Cf}\p{Co}\p{Cs}\p{Zl}\p{Zp}]+/gu, " ").trim();
		return line.replace(/[!-/:-@[-`{-~]/g, "\\$&");
	}

	/** README.md with the current table, or null when it cannot be made. */
	render(readme) {
		const rows = this.#rows();
		const lines = readme.split("\n");
		const [start, end] = [START, END].map((marker) => lines.indexOf(marker));
		if (start < 0 || end < start || [START, END].some((marker) => lines.indexOf(marker) !== lines.lastIndexOf(marker))) {
			this.report.add("README.md", `needs the line ${START} and after it the line ${END}, once each`);
		}
		if (this.report.count > 0) {
			return null;
		}
		const table = ["| Game | Folder | Tested on a real server | Host systems |", "| --- | --- | --- | --- |", ...rows];
		return [...lines.slice(0, start + 1), "", ...table, "", ...lines.slice(end)].join("\n");
	}

	#rows() {
		const collator = new Intl.Collator("en", { numeric: true });
		return this.repository
			.paths()
			.map((path) => ENTRY.exec(path))
			.filter(Boolean)
			.map(([path, slug]) => this.#game(path, slug))
			.filter(Boolean)
			.sort((a, b) => collator.compare(a.name, b.name) || collator.compare(a.slug, b.slug))
			.map(({ name, slug, tested, systems }) => `| ${GamesTable.cell(name)} | [games/${slug}](games/${slug}/README.md) | ${tested ? "Yes" : "No"} | ${systems} |`);
	}

	#game(path, slug) {
		if (!SLUG.test(slug)) {
			this.report.add(path, "the folder name is not a slug");
			return null;
		}
		let entry;
		try {
			entry = JSON.parse(this.repository.text(path));
		} catch (error) {
			this.report.add(path, `is not JSON: ${error.message}`);
			return null;
		}
		const name = entry?.game?.name;
		if (typeof name !== "string" || GamesTable.cell(name) === "") {
			this.report.add(path, "game.name is missing");
			return null;
		}
		const systems = SYSTEMS.filter(([key]) => entry.game[key] === true).map(([, system]) => system);
		return { name, slug, tested: Array.isArray(entry.tested) && entry.tested.length > 0, systems: systems.join(", ") || "None" };
	}
}

const check = process.argv[2] === "--check";
if (process.argv.length > (check ? 3 : 2)) {
	process.stderr.write(`usage: ${COMMAND} [--check]\n`);
	process.exit(1);
}
const repository = new Repository();
const report = new Report("update-games-table");
const readme = repository.text("README.md");
const wanted = new GamesTable(repository, report).render(readme);
if (wanted !== null && wanted !== readme) {
	if (check) {
		report.add("README.md", `the table of games is not current; run ${COMMAND}`);
	} else {
		writeFileSync(join(repository.root, "README.md"), wanted);
	}
}
report.finish(check || wanted === readme ? "the table of games is current" : "wrote the table of games to README.md");
