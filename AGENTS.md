# AGENTS.md - working on the MeeTube fork

Notes for agents keeping this fork in sync with upstream (`yashoncode/meetube`).
Read `CLAUDE.md` first for the project layout and hard-won rules.

## Golden rule: merge, never re-commit upstream

Keep the fork's history connected to upstream:

```
git fetch upstream
git switch -c merge-upstream-<date> main
git merge upstream/main
```

Do NOT copy upstream commits into the fork as new commits. Re-committed upstream
work gives every merge a fake 200+ commit divergence (git cannot match the
duplicates) and hides the real fork delta.

Never reset, rebase, or force-push `main` onto an upstream tree to "sync" it.
That is how the v3.7.8 rebase silently dropped fork features that predated the
fork's own tags (restored in `b057d599`). Sync by merging only.

## What the fork actually changes

As of the v3.7.8 merge, `main` differs from upstream v3.7.5 in only ~18 files.
Keep it that way:

- Mark fork edits with `MEETUBE(...)` / `NEWTUBE(...)` comments.
- Never rewrite whole upstream files; make the smallest edit that does the job.
- `CHANGELOG.md` and the version fields in `mobile/build.gradle` are fork-owned.

## Merge routine (small steps, always verified)

1. Merge one upstream release at a time (`v3.7.x` tag), not several.
2. Resolve conflicts by keeping upstream's structure and re-applying the fork's
   small change on top - not by taking "ours" wholesale (that drops new upstream
   APIs the rest of the tree now calls).
   After resolving, review the fork delta before pushing:
   `git diff upstream/main...HEAD --stat` should stay small (~20 files plus
   submodules). If it shrank unexpectedly, a feature was lost - run
   `tools/check_fork_features.sh` and restore it.
3. `versionCode` must never go down (it must install over the previous build);
   `versionCode` of the last release stays or goes up. The version name is free.
4. Submodules come last and one at a time:
   - Submodule order: commit inside the submodule, push `origin master`
     (or a branch), then bump the pointer in the main repo.
   - Prefer upstream's pin when in doubt: the fork pin `dd9aae5` was an
     ancestor of upstream's `a018c29`, so upstream already contained it.
   - Only pin a submodule commit that has built in CI.
5. Push the branch, trigger the build:
   `gh workflow run build.yml --ref <branch> -R pranay-shah-live/meetube-fork`
6. Only fast-forward `main` to the merge branch after a green build.

## Fork features are guarded by CI

`tools/check_fork_features.sh` asserts the fork features listed under
"Current state" still exist (Speed/Cast swaps, Comments button, shuffle
toast, Spotify import, own-repo updates, no Games, ...). `build.yml` runs it
on every build and fails otherwise - a merge that drops a feature cannot go
green. Before pushing a merge branch, run it locally too.

The checks are any-of *presence signals* (resource ids, method names), not
exact code snippets: updating or refactoring a feature keeps passing as long
as one signal survives; only removing the feature entirely trips the guard.
If an update removes every old signal, add the new signal in the same commit.
If a feature is intentionally removed, delete its check and its "Current
state" bullet in the same commit; never just delete the check to make CI pass.

## Never commit unresolved conflict markers

CI fails the build if any `<<<<<<<` / `>>>>>>>` line exists in the main repo or
in `MediaServiceCore` / `SharedModules`. If the guard fires, the merge (usually
in a submodule) is not finished - resolve it instead of deleting the marker
lines.

## Submodule gotchas

- A submodule commit is only fetchable by CI if it is reachable from a pushed
  branch. Pin pushed commits only.
- Submodule branches have carried half-finished merges before (duplicated file
  bodies, missing constants). Before pinning, scan the whole submodule tree for
  markers and build it.
- `MediaServiceCore` and `SharedModules` have `core.autocrlf=false` - keep it.

## Current state (2026-12-15)

- `main` is connected to upstream's history: it was reset to the upstream v3.7.8
  merge on 2026-12-15. The pre-sync history is kept as the tag `pre-sync-main`;
  never delete that tag unless the history is truly unwanted.
- CI (`build.yml`) builds the **signed release APK, arm64-v8a only** - release
  only, 64-bit ARM only, no universal APK. `-PbuildAbi=<abi>` builds one ABI;
  without it the build is a single universal APK.
- `MediaServiceCore` pins `fork-clean` on the fork (upstream pin + ported phone
  changes); `SharedModules` pins the fork's merged `master`.
- Fork features restored 2026-12-16 (`b057d599`) after the v3.7.8 rebase dropped
  them - keep these in every future merge: Speed-in-trio / Cast-in-gear-menu,
  MeeTune below-volume Speed button / Cast-in-song-menu, You-panel Comments
  button, shuffle-mode toast, Spotify Recently Played + Top Tracks import,
  own-repo `update_urls`, no Games (games code deleted; `meetune_games_*`
  strings remain unused).

