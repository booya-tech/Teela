# Contributing to Teela

## Branch model

`dev` is the trunk — everything lands here. `main` is the release line — it only
moves when something is about to ship, and every release is a tag on it. There
are no `release/*` branches: `main` *is* the release branch, it just never gets
deleted.

```
                apple/v1.0.0      apple/v1.0.1     android/v1.0.0
main  ──────────────●─────────────────●────────────────●────────
                   ╱                 ╱                ╱
dev   ──●───●───●─●───●───●───●───●─●───●───●───●───●─●─────────
        ↑       ↑           ↑
     feat/x  fix/y     refactor/z
```

Each `╱` is a **release pull request** from `dev` into `main`. `main`'s history
is therefore one merge commit per release and nothing else — it reads as a
changelog.

## Branches

| Branch | Cut from | Merges into | Lifetime |
| --- | --- | --- | --- |
| `main` | — | — | permanent, protected |
| `dev` | — | `main`, by pull request | permanent, default branch |
| `feat/<slug>` | `dev` | `dev`, locally | hours to days |
| `fix/<slug>` | `dev` | `dev`, locally | hours to days |
| `chore/<slug>` | `dev` | `dev`, locally | hours to days |
| `refactor/<slug>` | `dev` | `dev`, locally | hours to days |
| `hotfix/<platform>/<version>` | the **tag** | `main` by pull request, then `dev` | hours |

Branch types are the same words as the [Conventional Commits](https://www.conventionalcommits.org)
types used in commit subjects, so a branch and the commits on it agree: work on
`feat/dark-mode` produces `feat:` commits.

Slugs are kebab-case and describe the change, not the ticket: `feat/recurring-tasks`,
not `feat/TEE-42`.

**Never put a version in a branch name.** Branches are short-lived and deleted;
the release a change targets can slip. Track that with a GitHub milestone, which
is reassignable. In this monorepo a version in a branch name is also ambiguous —
`1.0.0` of which platform? A `shared/` change can serve apple 1.0.0 and android
1.2.0 at once.

## Daily work

1. Branch from `dev`.
2. Commit in small, single-purpose commits with conventional-commit subjects.
3. Merge back into `dev` locally. Squash if the branch has noisy work-in-progress
   commits; keep them if each one stands on its own.
4. Delete the branch.

`dev` is not protected, so this needs no pull request — push to it directly when
a change is too small to deserve a branch.

## Releasing

Feature freeze is not a branch. It is simply *not opening the release PR*: `dev`
keeps moving, `main` stays put until you choose the commit to ship.

1. On `dev`, bump `CFBundleShortVersionString` for the platform being released.
2. Open a pull request `dev` → `main`, titled `release: apple 1.0.0`.
3. Merge it with **Create a merge commit**. Never squash or rebase a release PR —
   both rewrite every commit's SHA, permanently severing `main` from `dev`.
4. Tag the merge commit `apple/v1.0.0` and push the tag.
5. Build and submit from `main`.

**While a build is in review, `main` is frozen.** Do not open another release PR;
that would drag along everything that has landed on `dev` since. Fixes required
by App Review follow the hotfix flow below, and are merged back into `dev`
afterward.

## Hotfixes

Branch from the **tag**, never from `dev` — `dev` contains work that has not
shipped.

```
hotfix/apple/1.0.1  ←  tag apple/v1.0.0
```

Fix it, open a pull request into `main`, merge, then tag `apple/v1.0.1`.

Then merge `main` back into `dev` so the fix exists on the trunk. Skipping this
is how a shipped fix gets silently reverted by the next release.

## Tags and versions

Tags are **always platform-scoped**: `apple/v1.0.0`, `android/v1.0.0`. A bare
`v1.0.0` becomes ambiguous the day the second platform ships.

Tags are the release truth. `main` HEAD tells you what shipped *most recently* on
*some* platform; only a tag tells you what a given app version contains.

- `CFBundleShortVersionString` — the marketing version. Bumped by hand on `dev`
  as part of the release commit.
- `CFBundleVersion` — the build number. Derive it (`git rev-list --count HEAD`,
  or the CI run number). Never hand-edit it; a hand-maintained build number
  conflicts on every branch.

## What is enforced

On `main`: pull request required, no direct pushes, no force-pushes, no deletion.

On `dev`: no force-pushes, no deletion. Everything else is open.

Squash-merge and rebase-merge are disabled repo-wide, because the only pull
requests here target `main` and both would rewrite history that must stay shared
with `dev`.

Everything else in this document is convention.

## When this model stops working

This model has one release line, so the platforms contend for it: apple sitting
in review while android needs to ship is a jam with no clean answer.

That is the trigger to add per-platform `release/<platform>/<minor>` branches cut
from `dev`. `main` keeps its role as the tagged line, so the migration is
additive — no history rewrite, no renames. Do it when android is real, not before.
