// Checks weekly that what the entries rely on outside this repository still exists. Scheduled
// pipelines only, so a merge request never makes the runner contact an address it names.
//
// Usage: node scripts/ci/check-upstream.mjs
//   GW_CHECK_ROOT  another working tree to check (for the tests)
//
//   - Steam names every app id of the entries (steam_app_id, steam_server_app_id)
//   - every version check answers: https, on an allowed host, valid JSON when its selector is a
//     JSONPath, and a version for a selector made of names only, such as $.latest.release. Other
//     selectors are left to gw-server
// Exit: 0 ok; 1 something is gone or did not answer, one line each.
import { Report, Repository } from "../lib/repository.mjs";
import { ListError, PoliteClient, Valve } from "../lib/steam-server-list.mjs";

/** The cap gw-server has for one answer. */
const MAX_ANSWER = 5 * 1024 * 1024;

export class UpstreamCheck {
	constructor(entries, report, client = new PoliteClient()) {
		this.entries = entries;
		this.report = report;
		this.client = client;
	}

	async run() {
		await this.#steam();
		for (const [path, entry] of this.entries) {
			if (entry.version_check) {
				await this.#version(path, entry.version_check);
			}
		}
	}

	async #steam() {
		const valve = new Valve(this.client);
		const ids = this.entries.flatMap(([path, entry]) => ["steam_app_id", "steam_server_app_id"].filter((field) => entry[field]).map((field) => ({ path, field, id: entry[field] })));
		if (ids.length === 0) {
			return;
		}
		try {
			await valve.load(ids.map(({ id }) => id));
		} catch (error) {
			if (!(error instanceof ListError)) {
				throw error;
			}
			this.report.add("Steam", error.message);
			return;
		}
		for (const { path, field, id } of ids) {
			if (valve.get(id) === null) {
				this.report.add(path, `${field}: Steam does not name an app ${id}`);
			}
		}
	}

	/** Whether `host` is one of `allowed`, which may hold `*.suffix`. */
	static #allows(allowed, host) {
		return allowed.some((entry) => (entry.startsWith("*.") ? host.endsWith(entry.slice(1)) : host === entry));
	}

	async #version(path, { allowed_download_hosts: allowed, config }) {
		const add = (message) => this.report.add(path, `version_check: ${message}`);
		const { hostname } = new URL(config.url);
		if (!UpstreamCheck.#allows(allowed, hostname)) {
			add(`${hostname} is not one of allowed_download_hosts`);
			return;
		}
		let body;
		try {
			body = await this.client.get(config.url, MAX_ANSWER);
		} catch (error) {
			if (!(error instanceof ListError)) {
				throw error;
			}
			add(error.message);
			return;
		}
		if (!config.version_selector.startsWith("$")) {
			return;
		}
		let value;
		try {
			value = JSON.parse(body);
		} catch {
			add(`${hostname} no longer answers with JSON`);
			return;
		}
		if (/^\$(\.[A-Za-z_][\w-]*)+$/.test(config.version_selector)) {
			for (const name of config.version_selector.split(".").slice(1)) {
				value = value?.[name];
			}
			if ((typeof value !== "string" && typeof value !== "number") || value === "") {
				add(`${config.version_selector} finds no version any more`);
			}
		}
	}
}

if (import.meta.main) {
	const repository = new Repository();
	const files = repository.paths().filter((path) => /^games\/[^/]+\/game\.json$/.test(path));
	const report = new Report("check-upstream");
	await new UpstreamCheck(files.map((path) => [path, JSON.parse(repository.text(path))]), report).run();
	report.finish(`Steam and the vendors still know what ${files.length} entries name`);
}
