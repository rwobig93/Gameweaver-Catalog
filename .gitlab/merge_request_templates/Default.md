## Summary

<!-- What changes and why. One game per merge request -->

## Sources

<!-- Where each new or changed value comes from -->

## Checklist

- [ ] The README of the game lists its sources and known limits
- [ ] The table of games is current: `node scripts/update-games-table.mjs`
- [ ] `tested` names only what somebody ran with exactly this entry
- [ ] Renamed or removed keys are recorded under `changes`, and changed save paths raise `paths_revision`
- [ ] No program, download address or argument that the sources do not explain
- [ ] `bash scripts/check.sh` passes
