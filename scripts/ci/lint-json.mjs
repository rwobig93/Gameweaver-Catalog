// Checks the form of every JSON file: valid, no key twice in an object, keys in the order of the
// catalog, two spaces. What the values mean is checked by gw-server (check-compatibility.sh), which
// cannot see a key that appears twice.
//
// Usage: node scripts/ci/lint-json.mjs [--write]
//   --write        rewrite the files that differ only in form
//   GW_CHECK_ROOT  another working tree to check (for the tests)
//
// steam/servers.json has the form its script writes, one entry per line. steam/overrides.json is kept
// by hand and only checked for keys that appear twice.
// Exit: 0 ok; 1 problems, one per line.
import { writeFileSync } from "node:fs";
import { join } from "node:path";
import { Report, Repository } from "../lib/repository.mjs";
import { ListFile } from "../lib/steam-server-list.mjs";
import { JsonError, StrictJson } from "../lib/strict-json.mjs";

const CATALOG_ORDER = { "": ["format", "schema_version", "min_server_version"] };
const ITEM = ["path", "category", "key", "value", "duplicate_key", "friendly_name"];
/** The order gw-server itself writes the fields in. */
const GAME_ORDER = {
	"": ["id", "game", "steam_app_id", "steam_server_app_id", "eula", "version_check", "tested", "paths_revision", "changes", "definition"],
	game: ["slug", "name", "description", "supports_windows", "supports_linux", "store_url", "developers", "publishers", "genres", "cover_image_url", "header_image_url"],
	eula: ["url", "placeholder"],
	version_check: ["allowed_download_hosts", "auto_fetch", "config"],
	"version_check.config": ["url", "version_selector", "download_url_selector", "hash_selector", "hash_algo", "follow"],
	"tested[]": ["game_version", "os", "date"],
	changes: ["renamed", "removed"],
	"changes.renamed[]": ["type", "resource", "step", "key", "item", "renamed_from"],
	"changes.renamed[].item": ITEM,
	"changes.renamed[].renamed_from": ITEM,
	"changes.removed[]": ["type", "resource", "step", "key", "item"],
	"changes.removed[].item": ITEM,
	definition: ["schema_version", "resources", "launch", "stop", "readiness", "query", "ports", "requires", "mods", "backup"],
	"definition.resources[]": ["key", "kind", "content", "path_windows", "path_linux", "load_existing", "restart_required", "items"],
	"definition.resources[].items[]": ITEM,
	"definition.launch[]": ["key", "os", "executable", "interpreter", "interpreter_args", "args", "priority", "env", "options", "extra_args", "primary"],
	"definition.launch[].options[]": ["key", "args", "enabled", "friendly_name"],
	"definition.stop": ["method", "command", "graceful_timeout_secs"],
	"definition.readiness": ["checks", "stall_timeout_secs"],
	"definition.readiness.checks[]": ["type", "role", "pattern"],
	"definition.query": ["protocol", "port_role"],
	"definition.ports.ports[]": ["role", "protocol", "offset_from"],
	"definition.ports.ports[].offset_from": ["role", "offset"],
	"definition.requires": ["java_min_major", "min_ram_mb", "min_disk_gb"],
	"definition.mods": ["mod_dir", "workshop_app_id", "file_layout"],
	"definition.backup": ["include", "exclude_globs", "quiesce"],
	"definition.backup.quiesce": ["before", "after", "wait_secs", "via"],
};

/** The text a file should have, or null when only its keys are checked. */
function wanted(path, node, text) {
	if (path === "steam/overrides.json") {
		return null;
	}
	if (path === "steam/servers.json") {
		return ListFile.render(JSON.parse(text).servers);
	}
	const orders = path === "catalog.json" ? CATALOG_ORDER : path.startsWith("games/") ? GAME_ORDER : {};
	return StrictJson.render(StrictJson.order(node, orders));
}

const write = process.argv[2] === "--write";
if (process.argv.length > (write ? 3 : 2)) {
	process.stderr.write("usage: node scripts/ci/lint-json.mjs [--write]\n");
	process.exit(1);
}
const repository = new Repository();
const report = new Report("lint-json");
const files = repository.paths().filter((path) => path.endsWith(".json"));
for (const path of files) {
	const text = repository.text(path);
	try {
		const want = wanted(path, StrictJson.parse(text), text);
		if (want === null || want === text) {
			continue;
		}
		if (write) {
			writeFileSync(join(repository.root, path), want);
			process.stdout.write(`rewrote ${path}\n`);
			continue;
		}
		const [have, expected] = [text.split("\n"), want.split("\n")];
		const line = expected.findIndex((row, i) => row !== have[i]);
		report.add(path, `line ${line + 1}: expected ${JSON.stringify(expected[line])}; run node scripts/ci/lint-json.mjs --write`);
	} catch (error) {
		report.add(path, error instanceof JsonError ? error.message : `cannot be read: ${error.message}`);
	}
}
report.finish(`${files.length} JSON files`);
