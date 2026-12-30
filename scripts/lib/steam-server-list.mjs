// Builds the list of Steam dedicated servers. Imported by scripts/update-steam-servers.mjs, its test and
// scripts/ci/check-upstream.mjs; no dependencies beyond Node.
//
// From Gameweaver v0.2.0 (9440d00), scripts/lib/steam-server-list.mjs, unchanged but for this header.
//
// Everything fetched is untrusted: hosts and schemes are fixed, redirects are refused, answers are
// capped in size and only parsed, ids must be positive integers and names lose control characters.
import { createHash } from "node:crypto";
import { existsSync, mkdirSync, readFileSync, renameSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";

const MIB = 1024 * 1024;

/** Where the three sources live. */
export const SOURCES = Object.freeze({
	appList: "https://raw.githubusercontent.com/NearlyTRex/SteamAppIDList/main/steamcmd_appid.csv",
	confirm: "https://api.steampowered.com/ICommunityService/GetApps/v1/",
	info: "https://api.steamcmd.net/v1/info/",
});

export const SCHEMA_VERSION = 2;
/** Share of the current entries that may disappear before a refresh stops. */
export const MAX_DROP = 0.05;
/** A complete community copy holds far more apps than this. */
export const MIN_APPS = 200_000;
const USER_AGENT = "steam-server-list-updater/1.0 (maintenance script, few requests)";
const CONFIRM_BATCH = 100;
const MAX_NAME = 128;
const MAX_APP_ID = 2 ** 32 - 1;
/** Far above the ids Steam gives to new apps; the few higher ones are its own. */
const MAX_NEW_APP = 10_000_000;
/** `app_type` of a released or upcoming game, and of a tool, in Valve's answer. */
const TYPE_GAME = 1;
const TYPE_TOOL = 4;
/** The operating systems an entry can name, in the order of the file. */
export const SYSTEMS = Object.freeze(["windows", "linux"]);
const SYSTEM_NAMES = Object.freeze({ windows: "Windows", linux: "Linux" });
/** Steam's own runtime files; they come with every kind of app and say nothing about it. */
const SHARED_APPS = new Set([1002, 1007, 228980]);
const SHARED_DEPOTS = new Set([1004, 1005, 1006]);
/** Smaller depots are placeholders without a server in them. */
const MIN_DEPOT = MIB;

/** A problem the maintainer has to look at; the message is all they need. */
export class ListError extends Error {}

/** `value` as a Steam app id, or null when it is none. */
export function appId(value) {
	const id = typeof value === "string" && /^\d{1,10}$/.test(value) ? Number(value) : value;
	return Number.isSafeInteger(id) && id > 0 && id <= MAX_APP_ID ? id : null;
}

/** `value` on one line without control and formatting characters, cut to a sane length. */
export function cleanName(value) {
	if (typeof value !== "string") {
		return "";
	}
	const kept = value
		.replace(/[\p{Cc}\p{Cf}\p{Zl}\p{Zp}\p{Co}\p{Cs}]/gu, " ")
		.replace(/\s+/gu, " ")
		.trim();
	return [...kept].slice(0, MAX_NAME).join("").trim();
}

/** Fetches from fixed https hosts, one request at a time, with a pause between them. */
export class PoliteClient {
	#next = 0;

	/**
	 * With `cacheDir`, answers are kept there and read back instead of asking again, so an
	 * interrupted run continues where it stopped.
	 */
	constructor({ fetchImpl = fetch, interval = 1000, backoff = 60_000, retries = 3, timeout = 60_000, cacheDir = null } = {}) {
		this.fetchImpl = fetchImpl;
		this.interval = interval;
		this.backoff = backoff;
		this.retries = retries;
		this.timeout = timeout;
		this.cacheDir = cacheDir;
	}

	async get(url, cap) {
		const file = this.cacheDir && join(this.cacheDir, `${createHash("sha256").update(url).digest("hex")}.body`);
		if (file && existsSync(file)) {
			return readFileSync(file, "utf8");
		}
		const body = await this.#fetch(url, cap);
		if (file) {
			writeFileSync(`${file}.part`, body);
			renameSync(`${file}.part`, file);
		}
		return body.toString("utf8");
	}

	async #fetch(url, cap) {
		const { protocol, host } = new URL(url);
		if (protocol !== "https:") {
			throw new ListError(`refusing ${url}: not https`);
		}
		for (let attempt = 0; ; attempt += 1) {
			await this.#pause();
			let problem;
			try {
				const response = await this.fetchImpl(url, {
					headers: { "user-agent": USER_AGENT },
					redirect: "error",
					signal: AbortSignal.timeout(this.timeout),
				});
				if (response.status === 200) {
					return await PoliteClient.#read(response, cap, host);
				}
				await response.body?.cancel();
				problem = `HTTP ${response.status}`;
				if (response.status !== 429 && response.status < 500) {
					throw new ListError(`${host} answered ${problem}`);
				}
			} catch (error) {
				if (error instanceof ListError) {
					throw error;
				}
				problem = error.cause?.code ?? error.name;
			}
			if (attempt >= this.retries) {
				throw new ListError(`${host} failed ${attempt + 1} times, last with ${problem}`);
			}
			await new Promise((resolve) => setTimeout(resolve, this.backoff * (attempt + 1)));
		}
	}

	static async #read(response, cap, host) {
		const chunks = [];
		let size = 0;
		for await (const chunk of response.body) {
			size += chunk.length;
			if (size > cap) {
				throw new ListError(`${host} sent more than ${cap} bytes`);
			}
			chunks.push(chunk);
		}
		return Buffer.concat(chunks);
	}

	async #pause() {
		const wait = this.#next - Date.now();
		if (wait > 0) {
			await new Promise((resolve) => setTimeout(resolve, wait));
		}
		this.#next = Date.now() + this.interval;
	}
}

/** Tells by name which apps may be servers and which are test builds. */
export class NameRules {
	static #BUILDS = ["beta", "test", "demo", "playtest", "experimental", "soundtrack", "sdk", "editor", "developer build", "dev build"];
	/** Words that only say what kind of server app it is. */
	static #EXTRA = ["dedicated", "server", "dedicatedserver", "linux", "windows", "win32", "win64"];

	/** Whether `name` calls the app a dedicated server, which needs no further proof. */
	isDedicated(name) {
		return /dedicated ?server/i.test(name);
	}

	/** Whether `name` may be the name of a server; Valve has to call such an app a tool. */
	isServer(name) {
		return /server|serveur|servidor|dedicated|服务器|伺服器|サーバー|서버|сервер/iu.test(name.replace(/observer/gi, ""));
	}

	static words(name) {
		return name
			.toLowerCase()
			.split(/[^\p{Alphabetic}\p{N}]+/u)
			.filter(Boolean);
	}

	/** The words of `name` without those that only mark a server app, joined by spaces. */
	base(name) {
		return NameRules.words(name)
			.filter((word) => !NameRules.#EXTRA.includes(word))
			.join(" ");
	}

	/** Whether `name` marks a beta, demo, test or tool build. */
	isBuild(name) {
		const text = ` ${NameRules.words(name).join(" ")} `;
		return NameRules.#BUILDS.some((phrase) => text.includes(` ${phrase} `));
	}
}

/** The community copy: every app Steam knows, by id and by the words of its name. */
export class AppList {
	constructor(apps, malformed = 0) {
		this.apps = apps;
		this.malformed = malformed;
	}

	/** Reads lines of `id,"name"`; a quote inside a name is doubled. */
	static parse(csv, minimum = MIN_APPS) {
		const apps = new Map();
		let malformed = 0;
		for (const line of csv.split("\n")) {
			if (line.trim() === "") {
				continue;
			}
			const match = /^(\d{1,10}),"((?:[^"]|"")*)"\r?$/.exec(line);
			const id = appId(match?.[1]);
			if (id === null || apps.has(id)) {
				malformed += 1;
				continue;
			}
			const name = cleanName(match[2].replaceAll('""', '"'));
			if (name) {
				apps.set(id, name);
			}
		}
		if (apps.size < minimum || malformed > apps.size / 100) {
			throw new ListError(`the community copy is unusable: ${apps.size} apps, ${malformed} malformed or repeated lines`);
		}
		return new AppList(apps, malformed);
	}

	/** Ids of the apps whose name allows a server, ascending. */
	servers(rules) {
		return [...this.apps]
			.filter(([, name]) => rules.isServer(name))
			.map(([id]) => id)
			.sort((a, b) => a - b);
	}

	/** Ids below the highest one that the copy does not name; Steam hands out multiples of ten. */
	gaps() {
		let last = 0;
		for (const id of this.apps.keys()) {
			if (id > last && id < MAX_NEW_APP) {
				last = id;
			}
		}
		return Array.from({ length: Math.floor(last / 10) }, (_, i) => (i + 1) * 10).filter((id) => !this.apps.has(id));
	}

	/** Ids per name for the apps that are no servers, limited to the names in `wanted`. */
	byName(rules, wanted) {
		const index = new Map();
		for (const [id, name] of this.apps) {
			if (rules.isServer(name)) {
				continue;
			}
			const words = NameRules.words(name).join(" ");
			if (wanted.has(words)) {
				index.set(words, [...(index.get(words) ?? []), id]);
			}
		}
		return index;
	}
}

/** Asks Valve for the names and types of given ids; the endpoint cannot list. */
export class Valve {
	#known = new Map();

	constructor(client, url = SOURCES.confirm) {
		this.client = client;
		this.url = url;
	}

	/** Loads `ids`; those Valve does not name stay unknown. */
	async load(ids) {
		const open = [...new Set(ids)].filter((id) => !this.#known.has(id)).sort((a, b) => a - b);
		for (let at = 0; at < open.length; at += CONFIRM_BATCH) {
			const batch = open.slice(at, at + CONFIRM_BATCH);
			const query = batch.map((id, i) => `appids%5B${i}%5D=${id}`).join("&");
			const body = await this.client.get(`${this.url}?${query}`, 4 * MIB);
			for (const id of batch) {
				this.#known.set(id, null);
			}
			for (const app of Valve.#parse(body)) {
				const id = appId(app?.appid);
				const name = cleanName(app?.name);
				if (batch.includes(id) && name) {
					this.#known.set(id, { id, name, type: Number.isSafeInteger(app.app_type) ? app.app_type : 0 });
				}
			}
		}
	}

	static #parse(body) {
		let apps;
		try {
			apps = JSON.parse(body)?.response?.apps;
		} catch {
			apps = undefined;
		}
		if (!Array.isArray(apps)) {
			throw new ListError("Valve's answer holds no apps; the endpoint may have changed");
		}
		return apps;
	}

	/** `{ id, name, type }`, or null when Valve does not name the app. */
	get(id) {
		return this.#known.get(id) ?? null;
	}

	/** Whether Valve calls the app a tool, as it does with most dedicated servers. */
	isTool(id) {
		return this.get(id)?.type === TYPE_TOOL;
	}

	/** The app when Valve says it is a game. */
	game(id) {
		const app = this.get(id);
		return app?.type === TYPE_GAME ? app : null;
	}
}

/** What Steam's app info says about a server app. */
export class AppInfo {
	constructor(data) {
		const record = (value) => (value !== null && typeof value === "object" ? value : {});
		const common = record(data?.common);
		/** Whether Steam shows the app to everybody; without that nothing below is known. */
		this.known = data?.common !== undefined && data?._missing_token !== true;
		this.parent = appId(common.parent);
		this.listed = AppInfo.#systems(common.oslist);
		const filled = Object.entries(record(data?.depots))
			.filter(([id, depot]) => appId(id) !== null && !SHARED_DEPOTS.has(appId(id)) && !depot?.dlcappid && AppInfo.#hasFiles(depot))
			.map(([, depot]) => AppInfo.#systems(depot?.config?.oslist));
		/** Systems with files of their own. */
		this.depots = SYSTEMS.filter((system) => filled.some((list) => list.length === 1 && list[0] === system));
		/** Whether there are files that Steam sends to every system. */
		this.plainDepot = filled.some((list) => list.length !== 1);
		/** Whether the public branch holds anything to install. */
		this.installable = filled.length > 0;
		const launch = Object.values(record(record(data?.config).launch));
		this.launch = SYSTEMS.filter((system) => launch.some((entry) => AppInfo.#starts(entry, system)));
		/** Steam lets an account that does not own the game download the app. */
		this.free = String(common.freetodownload ?? "") === "1";
	}

	/** Whether `depot` brings files of the server, its own or those of the game, not only placeholders. */
	static #hasFiles(depot) {
		const from = appId(depot?.depotfromapp);
		if (SHARED_APPS.has(from)) {
			return false;
		}
		const manifest = depot?.manifests?.public;
		const size = Number(manifest?.size);
		// Neither the depots of another app nor old answers name a size.
		return Number.isFinite(size) ? size >= MIN_DEPOT : Boolean(manifest) || from !== null;
	}

	static #systems(list) {
		const names = typeof list === "string" ? list.split(",").map((name) => name.trim()) : [];
		return SYSTEMS.filter((system) => names.includes(system));
	}

	static #starts(entry, system) {
		const named = entry?.config?.oslist;
		if (named) {
			return AppInfo.#systems(named).includes(system);
		}
		const file = typeof entry?.executable === "string" ? entry.executable.toLowerCase().trim() : "";
		return (system === "windows" ? /\.(exe|bat|cmd)$/ : /\.(sh|x86|x86_64|x64)$/).test(file);
	}

	/**
	 * The systems the server runs on and what that rests on, strongest first: files for one system, a
	 * system in the name, the systems Steam lists, the launch entries. Several servers of a game often
	 * share one description, so the name says more than the list. `systems` is empty when nothing tells.
	 */
	systems(name) {
		const union = (...lists) => SYSTEMS.filter((system) => lists.some((list) => list.includes(system)));
		if (this.depots.length > 0) {
			// Files for every system can hold the server of a system that Steam lists as well.
			const systems = this.plainDepot ? union(this.depots, this.listed) : this.depots;
			return { systems, evidence: systems.length === this.depots.length ? "files" : "files and system list" };
		}
		const words = NameRules.words(name);
		const named = SYSTEMS.filter((system) => words.some((word) => word === system || (system === "windows" && /^win(32|64)$/.test(word))));
		if (named.length > 0) {
			return { systems: named, evidence: "name" };
		}
		if (this.listed.length > 0) {
			return { systems: this.listed, evidence: "system list" };
		}
		return { systems: this.launch, evidence: this.launch.length > 0 ? "launch entries" : "nothing" };
	}
}

/** Reads app info from the mirror of SteamCMD's answers. */
export class Mirror {
	constructor(client, url = SOURCES.info) {
		this.client = client;
		this.url = url;
	}

	async info(id) {
		const body = await this.client.get(`${this.url}${id}`, 4 * MIB);
		try {
			return new AppInfo(JSON.parse(body)?.data?.[id]);
		} catch {
			throw new ListError(`the app info of ${id} is not JSON`);
		}
	}
}

/**
 * The hand-kept decisions: pairs that count whatever their names say, with a name or systems of their
 * own where the sources are silent or wrong, and servers that stay out.
 */
export class Overrides {
	constructor({ pairs = [], exclude = [] } = {}) {
		this.pairs = new Map(pairs.map((p) => [p.server_app_id, p]));
		this.exclude = new Map(exclude.map((e) => [e.server_app_id, e]));
		const ids = [...pairs, ...exclude].map((entry) => entry.server_app_id);
		const valid =
			[...ids, ...pairs.map((p) => p.game_app_id)].every((id) => typeof id === "number" && appId(id) !== null) &&
			[...pairs, ...exclude].every((entry) => cleanName(entry.reason) !== "") &&
			new Set(ids).size === ids.length;
		if (!valid) {
			throw new ListError("the overrides need unique server ids, game ids and a reason for each entry");
		}
		for (const pair of pairs) {
			const systems = pair.systems === undefined || (Array.isArray(pair.systems) && pair.systems.length > 0 && SYSTEMS.filter((s) => pair.systems.includes(s)).join() === pair.systems.join());
			if (!systems || (pair.name !== undefined && (pair.name === "" || cleanName(pair.name) !== pair.name))) {
				throw new ListError(`the override of ${pair.server_app_id} has an unusable name or systems other than ${SYSTEMS.join(", ")}`);
			}
		}
	}
}

/** Turns the three sources into entries and a list of what needs a person. */
export class ListBuilder {
	/** `listed` holds the server ids of the current list; they stay candidates whatever the copy knows. */
	constructor({ apps, valve, mirror, rules, overrides, listed = [], log = () => {} }) {
		Object.assign(this, { apps, valve, mirror, rules, overrides, listed, log });
	}

	/** Asks Valve about every id the community copy lacks, which is slow, and adds what it names. */
	async fillGaps() {
		const gaps = this.apps.gaps();
		this.log(`asking Valve about ${gaps.length} ids that the community copy lacks`);
		await this.valve.load(gaps);
		for (const app of gaps.map((id) => this.valve.get(id)).filter(Boolean)) {
			this.apps.apps.set(app.id, app.name);
		}
	}

	/** `{ entries, unresolved, excluded, evidence }`, sorted by server id; `evidence` says per entry what its systems rest on. */
	async build() {
		const { rules, overrides, valve } = this;
		const ids = [...new Set([...this.apps.servers(rules), ...this.listed, ...overrides.pairs.keys()])].filter((id) => !overrides.exclude.has(id)).sort((a, b) => a - b);
		this.log(`${ids.length} apps may be servers by name; confirming them with Valve`);
		await valve.load(ids);
		const unresolved = [];
		const note = (id, why) => unresolved.push({ id, name: valve.get(id)?.name ?? this.apps.apps.get(id) ?? "", why });
		const named = [];
		for (const id of ids) {
			const app = valve.get(id);
			const known = this.apps.apps.get(id) ?? "";
			if (app && (overrides.pairs.has(id) || rules.isDedicated(app.name) || (rules.isServer(app.name) && valve.isTool(id)))) {
				named.push(app);
			} else if (rules.isDedicated(known) || overrides.pairs.has(id)) {
				note(id, app ? "Valve's name is no server name" : "Valve does not name it");
			}
		}

		this.log(`reading the app info of ${named.length} servers`);
		const infos = new Map();
		for (const [done, app] of named.entries()) {
			infos.set(app.id, await this.mirror.info(app.id));
			if (done > 0 && done % 100 === 0) {
				this.log(`${done} of ${named.length} read`);
			}
		}
		const sameName = this.apps.byName(rules, new Set(named.map((app) => rules.base(app.name)).filter(Boolean)));
		await valve.load([...[...overrides.pairs.values()].map((p) => p.game_app_id), ...[...infos.values()].map((info) => info.parent).filter(Boolean), ...[...sameName.values()].flat()]);

		const found = [];
		for (const server of named) {
			const info = infos.get(server.id);
			const pinned = overrides.pairs.get(server.id);
			const game = this.#gameOf(server, info.parent, sameName.get(rules.base(server.name)) ?? []);
			if (typeof game === "string") {
				note(server.id, game);
			} else if (!info.known && !pinned?.systems) {
				note(server.id, `its app info is not public, game ${game.id} (${game.name}); an override can name its systems`);
			} else if (!info.installable && !pinned?.systems) {
				note(server.id, `nothing to install in its public branch, game ${game.id} (${game.name})`);
			} else {
				const { systems, evidence } = pinned?.systems ? { systems: pinned.systems, evidence: "by hand" } : info.systems(server.name);
				if (systems.length === 0) {
					note(server.id, `no source tells its system, game ${game.id} (${game.name})`);
				} else {
					found.push({ server, game, systems, evidence, free: info.free, pinned });
				}
			}
		}
		const kept = this.#perGame(found, note).sort((a, b) => a.server.id - b.server.id);
		const byId = (a, b) => a.id - b.id;
		return {
			entries: kept.map(({ server, game, systems, name }) => ({ server_app_id: server.id, server_name: server.name, game_app_id: game.id, game_name: game.name, systems, ...(name && name !== game.name ? { name } : {}) })),
			evidence: kept.map(({ server, evidence, free }) => ({ id: server.id, evidence, free })),
			unresolved: unresolved.sort(byId),
			excluded: [...overrides.exclude.values()],
		};
	}

	/** The game of `server`, or why there is none. */
	#gameOf(server, parent, sameName) {
		const pinned = this.overrides.pairs.get(server.id);
		if (pinned) {
			return this.valve.get(pinned.game_app_id) ?? "Valve does not name the game of its override";
		}
		const exact = sameName.map((id) => this.valve.game(id)).filter(Boolean);
		const game = this.valve.game(parent) ?? (exact.length === 1 ? exact[0] : null);
		if (!game) {
			const parentText = parent ? `parent ${parent} is no game or not public; ` : "";
			return `${parentText}${exact.length === 0 ? "no game of that name" : `several games of that name: ${exact.map((g) => g.id).join(", ")}`}`;
		}
		if (this.rules.isServer(game.name)) {
			return `its game ${game.id} is a server itself`;
		}
		if (this.rules.isBuild(server.name) || this.rules.isBuild(game.name)) {
			return `looks like a beta, demo, test or tool build, game ${game.id} (${game.name}); add an override if it is a game of its own`;
		}
		return game;
	}

	/**
	 * Names the servers of each game. Servers for different systems all stay and carry the system in
	 * their name. Of servers that share a system a person picks: pinned ones win, then the only one
	 * named after the game.
	 */
	#perGame(found, note) {
		const groups = new Map();
		for (const pair of found) {
			groups.set(pair.game.id, [...(groups.get(pair.game.id) ?? []), pair]);
		}
		const kept = [];
		for (const group of groups.values()) {
			const pinned = group.filter((p) => p.pinned);
			const named = group.filter((p) => this.rules.base(p.server.name) === NameRules.words(p.game.name).join(" "));
			const apart = (list) => list.length > 0 && SYSTEMS.every((system) => list.filter((p) => p.systems.includes(system)).length <= 1);
			const winners = [group, pinned, named].find(apart) ?? (pinned.length > 0 && pinned.every((p) => p.pinned.name) ? pinned : []);
			for (const pair of winners) {
				const own = winners.length > 1 ? `${pair.game.name} (${pair.systems.map((system) => SYSTEM_NAMES[system]).join(", ")})` : pair.game.name;
				kept.push({ ...pair, name: pair.pinned?.name ?? own });
			}
			for (const pair of group.filter((p) => !winners.includes(p))) {
				note(pair.server.id, `another server of ${pair.game.id} (${pair.game.name})${winners.length > 0 ? `, which has ${winners.map((p) => p.server.id).join(", ")}` : ", none stands out"}`);
			}
		}
		return kept;
	}
}

/** The committed list: one entry per line, sorted, so a refresh gives a readable diff. */
export class ListFile {
	constructor(path) {
		this.path = path;
	}

	read() {
		return existsSync(this.path) ? JSON.parse(readFileSync(this.path, "utf8")).servers : [];
	}

	static render(entries) {
		const lines = entries.map((entry) => `    ${JSON.stringify(entry)}`).join(",\n");
		return `{\n  "schema_version": ${SCHEMA_VERSION},\n  "servers": [\n${lines}\n  ]\n}\n`;
	}

	write(entries) {
		mkdirSync(dirname(this.path), { recursive: true });
		writeFileSync(`${this.path}.part`, ListFile.render(entries));
		renameSync(`${this.path}.part`, this.path);
	}

	/** What differs between two lists; an entry whose names or game changed counts as changed. */
	static compare(before, after) {
		const [old, now] = [before, after].map((list) => new Map(list.map((e) => [e.server_app_id, e])));
		return {
			added: after.filter((e) => !old.has(e.server_app_id)),
			removed: before.filter((e) => !now.has(e.server_app_id)),
			changed: after.filter((e) => old.has(e.server_app_id) && JSON.stringify(old.get(e.server_app_id)) !== JSON.stringify(e)),
		};
	}

	/** Refuses a refresh that loses many entries, which means a source is broken rather than Steam. */
	static checkDrop(before, removed, force) {
		if (!force && removed.length > before.length * MAX_DROP) {
			throw new ListError(`${removed.length} of ${before.length} entries would disappear; check the sources, then use --force if this is right`);
		}
	}
}
