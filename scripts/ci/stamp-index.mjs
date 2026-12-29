// Checks an index against the files it describes and gives it the next sequence. Used by
// publish-stable.sh; reads files only and prints nothing secret.
//
// Usage: node scripts/ci/stamp-index.mjs stamp <index> <tree> <commit> <published index or -> <output>
//        node scripts/ci/stamp-index.mjs verify <index> <tree> <commit>
//   stamp    prints the new sequence, or "published <sequence>" when the published index already
//            holds this commit from this index or a later one; <output> is written only for a new one
//   verify   checks only
// Exit: 0 ok; 1 the index is refused.
import { writeFileSync } from "node:fs";
import { CatalogIndex, IndexError } from "../lib/catalog-index.mjs";

function main([command, file, tree, commit, publishedFile, output]) {
	const index = CatalogIndex.read(file);
	index.check(tree, commit);
	if (command === "verify") {
		return `sequence ${index.data.sequence}`;
	}
	const published = publishedFile === "-" ? null : CatalogIndex.read(publishedFile);
	if (published !== null && index.isIn(published)) {
		return `published ${published.data.sequence}`;
	}
	index.follow(published);
	writeFileSync(output, index.render(), { flag: "wx" });
	return String(index.data.sequence);
}

const args = process.argv.slice(2);
if (!(args[0] === "stamp" && args.length === 6) && !(args[0] === "verify" && args.length === 4)) {
	process.stderr.write("usage: stamp-index.mjs stamp <index> <tree> <commit> <published|-> <output> | verify <index> <tree> <commit>\n");
	process.exit(1);
}
try {
	process.stdout.write(`${main(args)}\n`);
} catch (error) {
	process.stderr.write(`${error instanceof IndexError ? error.message : (error.stack ?? error)}\n`);
	process.exitCode = 1;
}
