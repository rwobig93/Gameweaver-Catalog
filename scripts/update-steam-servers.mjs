// Refreshes steam/servers.json, the list of Steam games with a dedicated server. Run it now and then,
// read what it prints and review the diff. Needs Node and network access; takes about 20 minutes.
//
// It downloads a community copy of Steam's app list (only here, never on a server), picks the apps
// whose name allows a server, confirms names and types with Valve, reads the systems of each server
// from its app info and finds the game through the app's parent or its exact name. Decisions that need
// a person go in steam/overrides.json.
//
// From Gameweaver v0.2.0 (9440d00), scripts/update-steam-servers.mjs, with the paths of this repository.
//
// Usage: node scripts/update-steam-servers.mjs [--fill-gaps] [--force] [--dry-run] [--work-dir <dir>]
//   --fill-gaps  also ask Valve about the ids the community copy lacks, to find servers it does not
//                know; takes an hour more. What it finds stays on the list in later runs without it
//   --force      write the list even when more than a few percent of the entries disappear
//   --dry-run    print the result without writing the list
//   --work-dir   keep the answers in <dir> and reuse those already there; by default they go to a
//                new folder under temp/steam-servers/, which is removed after a complete run
//
// Exit: 0 written or unchanged, 1 failed and nothing written.
import { mkdirSync, mkdtempSync, readFileSync, rmSync } from "node:fs";
import { join, resolve } from "node:path";
import { parseArgs } from "node:util";
import { AppList, ListBuilder, ListError, ListFile, Mirror, NameRules, Overrides, PoliteClient, SOURCES, Valve } from "./lib/steam-server-list.mjs";

const ROOT = resolve(import.meta.dirname, "..");
const DATA = join(ROOT, "steam");
const APP_LIST_CAP = 48 * 1024 * 1024;

const log = (text) => process.stdout.write(`${text}\n`);

function section(title, rows, line) {
	if (rows.length > 0) {
		log(`\n${title} (${rows.length})`);
		for (const row of rows) {
			log(`  ${line(row)}`);
		}
	}
}

async function main() {
	const { values } = parseArgs({
		options: { "fill-gaps": { type: "boolean" }, force: { type: "boolean" }, "dry-run": { type: "boolean" }, "work-dir": { type: "string" } },
	});
	const temp = join(ROOT, "temp/steam-servers");
	mkdirSync(values["work-dir"] ?? temp, { recursive: true });
	const work = values["work-dir"] ? resolve(values["work-dir"]) : mkdtempSync(join(temp, "run-"));

	const client = new PoliteClient({ cacheDir: work });
	const rules = new NameRules();
	const overrides = new Overrides(JSON.parse(readFileSync(join(DATA, "overrides.json"), "utf8")));
	log("downloading the community copy of the app list");
	const apps = AppList.parse(await client.get(SOURCES.appList, APP_LIST_CAP));
	log(`${apps.apps.size} apps, ${apps.malformed} lines skipped`);
	const file = new ListFile(join(DATA, "servers.json"));
	const before = file.read();
	const listed = before.map((e) => e.server_app_id);
	const builder = new ListBuilder({ apps, valve: new Valve(client), mirror: new Mirror(client), rules, overrides, listed, log });
	if (values["fill-gaps"]) {
		await builder.fillGaps();
	}
	const { entries, evidence, unresolved, excluded } = await builder.build();
	const { added, removed, changed } = ListFile.compare(before, entries);
	const pair = (e) => `${e.server_app_id} ${e.server_name} -> ${e.game_app_id} ${e.name ?? e.game_name} [${e.systems?.join(", ") ?? "no systems"}]`;
	section("Unresolved", unresolved, (u) => `${u.id} ${u.name}: ${u.why}`);
	section("Kept out by hand", excluded, (e) => `${e.server_app_id}: ${e.reason}`);
	section("Added", added, pair);
	section("Removed", removed, pair);
	section("Changed", changed, pair);
	log(`\n${entries.length} entries: ${added.length} added, ${removed.length} removed, ${changed.length} changed; ${unresolved.length} unresolved`);

	const rests = Object.entries(Object.groupBy(evidence, (e) => e.evidence)).map(([on, list]) => `${on} ${list.length}`);
	log(`systems rest on: ${rests.join(", ")}`);
	log(`${evidence.filter((e) => !e.free).length} servers are not marked as free to download; some of them need a Steam account that owns the game`);

	ListFile.checkDrop(before, removed, values.force);
	if (values["dry-run"]) {
		log("dry run: nothing written");
	} else {
		file.write(entries);
		log(`written: ${file.path}`);
	}
	if (!values["work-dir"]) {
		rmSync(work, { recursive: true, force: true });
	}
}

try {
	await main();
} catch (error) {
	process.stderr.write(`update-steam-servers: ${error instanceof ListError ? error.message : (error.stack ?? error)}\n`);
	process.exitCode = 1;
}
