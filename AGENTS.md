# AGENTS.md

This is the deployment of UPolníček, Palacký University's ReCodEx instance: the compose file, the
image builds under `services/`, and `repos.lock`, which pins every component to a commit. The
maintainers write Czech in chat; everything in the tree is English.

## Where to read first

- `README.md` -- how the stack is built, run, updated and backed up. Read the section for the
  service you are about to change.
- `COMPATIBILITY.md` -- what has been verified on this stack and what broke on the way. Read it
  before changing the sandbox, the worker or a pin; add to it when you verify something new.
- `repos/<component>/` -- the components, fetched by `pull-repos.sh`, each its own git repository
  with its own remote. Run git for a component inside its directory. `repos/web-next` runs on a
  written contract: read its `AGENTS.md` before touching it.

## Changelog

`CHANGELOG.md` is written for the person who deploys. A change they would notice -- a capability,
a changed behaviour, a new `.env` key, a service to rebuild, a moved pin in `repos.lock` -- gets
an entry under `## [Unreleased]` **in the same commit as the change**, under one of `Added`,
`Changed`, `Fixed`, `Removed`, `Security`. An entry says what is different and what the deployer
has to do about it. A moved pin says what the component gained, not that the pin moved.

Changes nobody running the stack can observe (a comment, a CI refactor) get no entry. Merged
Dependabot pull requests are summed up in one `Security` or `Changed` entry when a release is cut.

## Releases

A release is an annotated tag `vMAJOR.MINOR.PATCH` on `main` and covers the whole stack.

- **major** -- upgrading needs a step beyond `pull`, `build`, `up` (a manual migration, a
  required new `.env` key, a moved volume);
- **minor** -- a new capability;
- **patch** -- fixes and dependency updates.

Cut one when a maintainer asks for it:

1. In `CHANGELOG.md`, rename `## [Unreleased]` to `## [X.Y.Z] - YYYY-MM-DD` and open an empty
   `## [Unreleased]` above it. Commit as `Release vX.Y.Z`.
2. `git tag -a vX.Y.Z -m "UPolníček vX.Y.Z"` on that commit.
3. Push `main` and the tag. The Release workflow re-runs CI on the tag and publishes a GitHub
   Release from the changelog section.

Done when the Release workflow is green and the GitHub Release exists. `tools/changelog-section.sh
X.Y.Z` prints what it will publish.

## Dependency gate

CI's `audit` job fails on any known advisory in the packages the pinned stack ships, and the
images are not built until it passes. Make it green by upgrading: in this repository for
`services/worker/requirements.txt` and the Dockerfiles, in the component's own repository for a
component (then move its pin).

**Exception, approved in advance: the audit agent.** The daily audit agent (the maintainer's
Server-updates) may make a red audit green without asking, as long as it only updates
dependencies:

- In a component, it upgrades the vulnerable package in the manifest or lock (the smallest fixed
  version within the same major) on a branch, opens a pull request into the component's working
  branch (`upcode` on api, worker and isolate; `main` on web-next) and merges it once the
  component's CI is green. broker, monitor and cleaner have no `upcode` branch yet: the agent first
  creates it from the commit pinned here.
- Here, it moves the component's pin in `repos.lock` to that merge commit and adds a `Security`
  entry under `## [Unreleased]` in the same commit. It does the same for
  `services/worker/requirements.txt` and image tags in the Dockerfiles and the compose file, staying
  within the same major. It opens a pull request into `main` and merges it once CI is green.
- It then cuts a patch release as described under Releases, without being asked, if
  `## [Unreleased]` holds nothing but its own `Security` entries. If anything else is unreleased, it
  leaves the release to the maintainer.

It skips the "build it and show it running" step of the working rules below, because CI builds
every image. A major version, an advisory without a fix, or anything beyond dependencies still goes
to the maintainer.

When no fixed version exists, the maintainer decides whether to accept the advisory. An accepted
one is recorded in the auditing tool's own ignore list with the advisory id, the reason and a date
to review it, and in the changelog under `Security`.

## Working rules

- Build the change and show it running before committing; commit once the maintainer confirms it
  works for them.
- The local `.env` may point at a real SMTP server. On the local stack, act as the seeded demo
  accounts (`*@demo.recodex.local`) and leave anything that sends mail -- creating assignments,
  inviting users -- to the maintainer.
- A commit holds one piece of work. Unrelated edits already in the working tree stay out of it.
