// A JSON reader for files people edit: it refuses a key that appears twice in one object, which
// JSON.parse and gw-server accept silently, and keeps the order of keys so a file can be put in the
// order of the catalog. No dependencies.

/** Where a document is not acceptable; the message starts with the line. */
export class JsonError extends Error {}

const TOKEN = /[ \t\r\n]*(?:([{}[\],:])|("(?:[^"\\\u0000-\u001f]|\\.)*")|(-?(?:0|[1-9]\d*)(?:\.\d+)?(?:[eE][+-]?\d+)?|true|false|null))/y;
const MAX_DEPTH = 100;

/** A value: `{ entries: [[key, node]] }`, `{ items: [node] }` or `{ text }` for everything else. */
export class StrictJson {
	#text;
	#at = 0;

	constructor(text) {
		this.#text = text;
	}

	/** Reads one document. */
	static parse(text) {
		const reader = new StrictJson(text);
		const node = reader.#value(reader.#next(), 0);
		if (text.slice(reader.#at).trim() !== "") {
			reader.#fail("text after the document");
		}
		return node;
	}

	/** The document as this repository writes it: two spaces, one entry per line, a final newline. */
	static render(node) {
		return `${StrictJson.#render(node, "")}\n`;
	}

	/**
	 * Puts the keys of every object in the order `orders` names by path, for example `game` or
	 * `definition.launch[].options[]`. Keys it does not name follow in their present order.
	 */
	static order(node, orders, path = "") {
		if (node.items) {
			return { items: node.items.map((item) => StrictJson.order(item, orders, `${path}[]`)) };
		}
		if (!node.entries) {
			return node;
		}
		const wanted = orders[path] ?? [];
		const rank = (key) => (wanted.includes(key) ? wanted.indexOf(key) : wanted.length);
		const entries = node.entries.map(([key, value]) => [key, StrictJson.order(value, orders, path ? `${path}.${key}` : key)]);
		return { entries: entries.sort(([a], [b]) => rank(a) - rank(b)) };
	}

	static #render(node, indent) {
		const inner = `${indent}  `;
		if (node.entries) {
			const rows = node.entries.map(([key, value]) => `${inner}${JSON.stringify(key)}: ${StrictJson.#render(value, inner)}`);
			return rows.length > 0 ? `{\n${rows.join(",\n")}\n${indent}}` : "{}";
		}
		if (node.items) {
			const rows = node.items.map((item) => `${inner}${StrictJson.#render(item, inner)}`);
			return rows.length > 0 ? `[\n${rows.join(",\n")}\n${indent}]` : "[]";
		}
		return node.text;
	}

	#fail(message) {
		const line = this.#text.slice(0, this.#at).split("\n").length;
		throw new JsonError(`line ${line}: ${message}`);
	}

	#next() {
		TOKEN.lastIndex = this.#at;
		const match = TOKEN.exec(this.#text);
		if (!match) {
			this.#fail("not JSON");
		}
		this.#at = TOKEN.lastIndex;
		return { mark: match[1], string: match[2], other: match[3] };
	}

	#string(raw) {
		try {
			return JSON.parse(raw);
		} catch {
			return this.#fail("a string with an unknown escape");
		}
	}

	#value(token, depth) {
		if (depth > MAX_DEPTH) {
			this.#fail("nested too deeply");
		}
		if (token.string !== undefined) {
			return { text: JSON.stringify(this.#string(token.string)) };
		}
		if (token.other !== undefined) {
			return { text: token.other };
		}
		if (token.mark === "[") {
			return { items: this.#list("]", (next) => this.#value(next, depth + 1)) };
		}
		if (token.mark !== "{") {
			this.#fail(`unexpected ${token.mark}`);
		}
		const seen = new Set();
		const entries = this.#list("}", (next) => {
			if (next.string === undefined) {
				this.#fail("a key must be a string");
			}
			const key = this.#string(next.string);
			if (seen.has(key)) {
				this.#fail(`the key ${JSON.stringify(key)} appears twice in one object`);
			}
			seen.add(key);
			if (this.#next().mark !== ":") {
				this.#fail("a colon is missing");
			}
			return [key, this.#value(this.#next(), depth + 1)];
		});
		return { entries };
	}

	#list(end, read) {
		const found = [];
		let token = this.#next();
		if (token.mark === end) {
			return found;
		}
		for (;;) {
			found.push(read(token));
			token = this.#next();
			if (token.mark === end) {
				return found;
			}
			if (token.mark !== ",") {
				this.#fail("a comma is missing");
			}
			token = this.#next();
		}
	}
}
