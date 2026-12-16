# Epics and stacked PRs

1. Cut `epic/<id>` from the repo's integration branch. Track the story list in an issue or the epic PR.
2. Cut each `story/<id>-<slug>` from its epic and target the epic. When a story depends on an unmerged story, stack it on that branch. Retarget it to the epic after the predecessor merges.
3. Sync the integration branch into the epic through a PR. Keep checks enabled for epic targets and preserve ancestry on the shared branch.
4. Open one epic PR into the integration branch when its stories are ready. Review the combined diff. Leave temporary epic branches deletable after merge.
