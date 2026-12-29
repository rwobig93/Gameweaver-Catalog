// The index servers check a downloaded catalog with (index.json). gw-server writes it; the publish job
// checks it against the files, sets the sequence and never signs what it has not checked.
import { createHash } from "node:crypto";
import { lstatSync, readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

export const INDEX_FORMAT = "gameweaver-catalog-index";
/** The index cannot list itself or its signature. */
const PUBLISHED = new Set(["index.json", "index.json.minisig2"]);
const VERSION = /^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$/;
/** How far the clock of the job that made the index may be ahead. */
const MAX_AHEAD_MS = 10 * 60 * 1000;

/** A problem with the index; the message is all that is needed. */
export class IndexError extends Error {}

export class CatalogIndex {
	constructor(text) {
		try {
			this.data = JSON.parse(text);
		} catch (error) {
			throw new IndexError(`the index is not JSON: ${error.message}`);
		}
		if (this.data?.format !== INDEX_FORMAT) {
			throw new IndexError(`the format is not ${INDEX_FORMAT}`);
		}
		if (this.render() !== text) {
			throw new IndexError("the index is not in the form gw-server writes; it may hold a duplicate key");
		}
	}

	static read(path) {
		if (!lstatSync(path).isFile()) {
			throw new IndexError(`${path} is not a regular file`);
		}
		return new CatalogIndex(readFileSync(path, "utf8"));
	}

	/** Every file below `dir` with size and SHA-256, ordered by path; anything but files is refused. */
	static files(dir) {
		const found = [];
		const walk = (prefix) => {
			for (const entry of readdirSync(join(dir, prefix), { withFileTypes: true })) {
				const path = prefix ? `${prefix}/${entry.name}` : entry.name;
				if (entry.isDirectory()) {
					walk(path);
				} else if (!entry.isFile()) {
					throw new IndexError(`${path} is not a regular file`);
				} else if (!PUBLISHED.has(path)) {
					const bytes = readFileSync(join(dir, path));
					found.push({ path, size: bytes.length, sha256: createHash("sha256").update(bytes).digest("hex") });
				}
			}
		};
		walk("");
		return found.sort((a, b) => Buffer.compare(Buffer.from(a.path), Buffer.from(b.path)));
	}

	render() {
		return `${JSON.stringify(this.data, null, 2)}\n`;
	}

	/** Fails unless the index describes exactly the files in `dir`, made from `commit`. */
	check(dir, commit, now = Date.now()) {
		const { data } = this;
		if (data.commit !== commit) {
			throw new IndexError(`the index is for commit ${data.commit}, not ${commit}`);
		}
		const created = Date.parse(data.created_at);
		if (!Number.isFinite(created) || created > now + MAX_AHEAD_MS) {
			throw new IndexError("created_at is not a time in the past");
		}
		if (!Number.isSafeInteger(data.sequence) || data.sequence < 1) {
			throw new IndexError("the sequence is not a positive number");
		}
		const files = CatalogIndex.files(dir);
		const [listed, present] = [data.files ?? [], files].map((list) => list.map((f) => `${f.path} ${f.size} ${f.sha256}`));
		if (JSON.stringify(listed) !== JSON.stringify(present)) {
			const wrong = [...listed.filter((f) => !present.includes(f)), ...present.filter((f) => !listed.includes(f))].map((f) => f.split(" ")[0]);
			throw new IndexError(`the index does not match the files: ${[...new Set(wrong)].slice(0, 5).join(", ") || "their order"}`);
		}
		const slugs = files.map((f) => /^games\/([^/]+)\/game\.json$/.exec(f.path)?.[1]).filter(Boolean).sort();
		const games = data.games ?? [];
		const known = games.every((g, i) => g.slug === slugs[i] && g.path === `games/${slugs[i]}/game.json` && VERSION.test(g.min_server_version) && VERSION.test(g.min_woven_version));
		if (!known || games.length !== slugs.length || slugs.length === 0) {
			throw new IndexError("the games of the index are not the entries of the catalog");
		}
		const catalog = JSON.parse(readFileSync(join(dir, "catalog.json"), "utf8"));
		if (data.min_server_version !== catalog.min_server_version || !VERSION.test(data.min_server_version)) {
			throw new IndexError("min_server_version is not the one of catalog.json");
		}
	}

	/** Whether `published` already holds what this index was made for, so a rerun has nothing to do. */
	isIn(published) {
		return published.data.commit === this.data.commit && Date.parse(published.data.created_at) >= Date.parse(this.data.created_at);
	}

	/** Takes the sequence after the one of `published`, or 1 when nothing was published. */
	follow(published) {
		const last = published === null ? 0 : published.data.sequence;
		if (!Number.isSafeInteger(last) || last < (published === null ? 0 : 1) || !Number.isSafeInteger(last + 1)) {
			throw new IndexError("the published index has no usable sequence");
		}
		this.data.sequence = last + 1;
	}
}
