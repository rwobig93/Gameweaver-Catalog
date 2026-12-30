#!/usr/bin/env bash
# Fails when a GitLab security report holds findings at or above a severity.
#
# From Gameweaver v0.2.0 (9440d00), scripts/ci/gate-report.sh, unchanged but for this header.
#
# Usage: scripts/ci/gate-report.sh <report.json> <min-severity>
#   min-severity: Info | Unknown | Low | Medium | High | Critical (case-insensitive)
#
# Reads the `vulnerabilities` array of a GitLab secret detection report
# (gl-secret-detection-report.json). GitLab Free has no merge
# request security widget, so this gate is what makes findings visible and blocking.
# Uses node (shipped in the pipeline image) because the image has no jq.
#
# Output: one line per gating finding with severity, rule, file and line. Never prints
# the matched source text, so a detected secret does not reach the job log.
# Exit: 0 no findings at or above the severity; 1 findings, a missing or unreadable
#   report (fail closed), or bad arguments.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

[[ $# -eq 2 ]] || die "usage: gate-report.sh <report.json> <min-severity>"
readonly REPORT="$1" MIN_SEVERITY="$2"

[[ -f "$REPORT" ]] || die "report not found: $REPORT (the analyzer job did not produce it)"
require_cmd node

GW_REPORT="$REPORT" GW_MIN="$MIN_SEVERITY" node - <<'NODE'
const fs = require("fs");
const order = ["info", "unknown", "low", "medium", "high", "critical"];
const min = order.indexOf(String(process.env.GW_MIN).toLowerCase());
if (min < 0) {
  console.error(`gate-report: unknown severity: ${process.env.GW_MIN}`);
  process.exit(1);
}
let report;
try {
  report = JSON.parse(fs.readFileSync(process.env.GW_REPORT, "utf8"));
} catch (err) {
  console.error(`gate-report: cannot parse ${process.env.GW_REPORT}: ${err.message}`);
  process.exit(1);
}
if (!Array.isArray(report.vulnerabilities)) {
  console.error("gate-report: report has no vulnerabilities array");
  process.exit(1);
}
const rank = (v) => {
  const i = order.indexOf(String(v.severity || "unknown").toLowerCase());
  return i < 0 ? order.indexOf("unknown") : i;
};
const hits = report.vulnerabilities.filter((v) => rank(v) >= min);
for (const v of hits) {
  const loc = v.location || {};
  const rule = (v.identifiers && v.identifiers[0] && v.identifiers[0].value) || v.name || "unknown-rule";
  console.log(`${v.severity || "Unknown"}\t${rule}\t${loc.file || "?"}:${loc.start_line || "?"}`);
}
console.log(`gate-report: ${hits.length} of ${report.vulnerabilities.length} findings at or above ${process.env.GW_MIN}`);
process.exit(hits.length > 0 ? 1 : 0);
NODE
