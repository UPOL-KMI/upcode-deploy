# Changelog

What changed in the UPolníček deployment, for the person who runs it: each entry says what is
different and, where it matters, what to do about it.

The format is [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow
[Semantic Versioning](https://semver.org/spec/v2.0.0.html), read for a deployment rather than a
library: **major** means an upgrade needs a step beyond `pull`, `build`, `up`; **minor** is a new
capability; **patch** is fixes and dependency updates. A version is a tag on `main`, and it covers
the whole stack, because `repos.lock` pins every component to a commit.

1.0.0 is the first tagged version. It lists what changed on the day it was cut; everything
before that is in `git log` and `COMPATIBILITY.md`.

## [Unreleased]

## [1.3.2] - 2026-12-22

### Security

- The frontend (`web-next`) ships parse5 8.1.1 instead of 7.3.0 (GHSA-wp8c-jm64-5g84: crafted
  text could stall the HTML parser). Rebuild and recreate `web-next`.
- The API (`api`) ships league/commonmark 2.12.0 instead of 2.10.13 (GHSA-3jp3-hwvj-8g9p: a small
  Markdown document could exhaust the memory limit, and GHSA-5gh6-chcf-gvwv: unlimited fetching
  in the Embed extension). Rebuild and recreate `api` and `api-worker`.
- The API (`api`) also ships latte/latte 3.1.13 instead of 3.1.9 (GHSA-9hh3-mgwh-gpj4, critical,
  and GHSA-7395-733q-q47j: template sandbox bypasses, GHSA-cgqg-446r-j2mv: the automatic check
  of links skipped an address composed of several parts, and GHSA-xx23-cf5r-g3pv: a value
  printed in `<textarea>`, `<title>`, `<noscript>` or `<iframe>` could end the element),
  nette/mail 4.2.4 instead of 4.2.3
  (GHSA-7h6c-w5pr-rqg9: a valid From address could inject sendmail command-line options) and
  tracy/tracy 2.12.3 instead of 2.12.2 (GHSA-r7v7-8r9m-ggc9: sensitive HTTP headers shown in
  Markdown error reports). Rebuild and recreate `api` and `api-worker`.
- The API (`api`) also ships nette/php-generator 4.2.7 instead of 4.2.5 (GHSA-gf66-crvh-w4mc:
  untrusted input could be printed as code) and nette/utils 4.1.7 instead of 4.1.6
  (GHSA-hccp-p4jh-xqp3: slow conversion of long strings to ASCII). Rebuild and recreate `api` and
  `api-worker`.

## [1.3.1] - 2026-12-18

### Security

- The API (`api`) ships guzzlehttp/guzzle 8.8.1 instead of 8.8.0 (GHSA-jxpx-53gf-mvvw: a
  `Proxy` request header could be used as the HTTP proxy on CLI application servers), nette/http
  3.4.3 instead of 3.4.2 (GHSA-p2hj-m785-hrx9) and nette/php-generator 4.2.5 instead of 4.2.4
  (GHSA-mp5c-9gfw-hcpj). Rebuild and recreate `api` and `api-worker`.
- Images built from now on run PHP 8.4.29, the security release of 2026-12-17 (CVE-2026-128988,
  CVE-2026-150185, CVE-2026-150690 and others): the API's base `php:8.4-fpm-bookworm` moved to
  it. Build with `docker compose build --pull api`.

## [1.3.0] - 2026-12-16

### Changed

- The API runs ReCodEx core-api 2.24 (was 2.22 plus our changes; ours are kept) and the worker
  runs ReCodEx worker 2.0. From upstream: the API no longer runs into PHP 8.4 deprecations
  (`fputcsv`, null array keys, `getRemoteHost`), a reference solution's files are typed correctly
  (ReCodEx/api#535), an archive with no files downloads as a valid empty ZIP (ReCodEx/api#536),
  renaming an exercise's tests no longer goes wrong, and frontends can send their errors to a new
  logging endpoint. Jobs no longer name their sandbox: the worker picks it from its own
  configuration, which now says `sandbox: "isolate"`. The two only work together, so rebuild and
  recreate `api`, `api-worker` and `worker` together. No migration and no new `.env` key.

### Fixed

- An empty `SMTP_SECURE` means an unencrypted connection to the SMTP server, as core-api's own
  configuration documents. Until now the API refused to start with one (`'mail › secure' expects to
  be null|'ssl'|'tls'`).

### Security

- The API ships guzzlehttp/guzzle 8.8.0, league/commonmark 2.10.13 and symfony/cache 8.1.15. The
  versions core-api 2.24 pins have open advisories (guzzle's header, proxy and URI advisories,
  commonmark's denial of service, and CVE-2026-149635 and CVE-2026-149637 in symfony/cache).

## [1.2.2] - 2026-12-16

### Security

- The frontend (`web-next`) ships semver 6.3.2 instead of 6.3.1 (through Next.js's
  `styled-jsx` and `@babel/core`), which fixes GHSA-rfgr-cjwv-66j6 (a crafted version range
  could make parsing take very long). Rebuild and recreate `web-next`.

## [1.2.1] - 2026-12-14

### Added

- `GET /api/v1` answers the release the api image was built from (`"version": "1.2.1"` rather
  than `"UNKNOWN"`), and the Server page shows it. The Release workflow passes it in as
  `UPOLNICEK_VERSION`; an image built without it says `local`.

### Changed

- Below 1024 px wide the sidebar is a menu that slides in over the page from the Menu button
  (it was a fixed column from 768 px, which squeezed pages with tables and several buttons). Page
  headers put the buttons under the title when the page itself is narrow.

### Fixed

- Typed-in points may have three decimal places (9,625 or 18,125), so grading in eighths of a
  point can be written exactly; two were refused. The API widens the three columns to
  `DECIMAL(9,3)` when it starts; existing values are kept. Run `backup.sh` first, then rebuild
  and recreate `api`, `api-worker` and `web-next`.
- The points matrix and its CSV export list assignments by deadline, as the Assignments tab does,
  rather than by name ("Seminář 10" before "Seminář 2").

## [1.2.0] - 2026-12-13

### Added

- A teacher can type points with up to two decimal places (18,75 or 18.75): the overridden and
  bonus points of a solution and a shadow assignment's points. The maximum, the threshold and the
  points the tests compute stay whole, and a whole number is still answered and shown as before,
  so nothing changes for a teacher who types only whole numbers. The API migrates three columns to
  `DECIMAL(8,2)` when it starts; existing values convert without loss. Run `backup.sh` first, then
  rebuild and recreate `api`, `api-worker` and `web-next`.

### Changed

- Students are listed by surname, then first name, in Czech alphabetical order (Č after C, Ch
  after H): the Students tab, the points matrix and its CSV export, an assignment's class table and
  grading queue, the exam roster and a shadow assignment's points. Names are still displayed first
  name first.
- The proxy runs nginx 1.29 (was 1.27). `docker compose up -d proxy` pulls and recreates it.

### Fixed

- The e-mail verification, password reset, invitation and new shadow assignment e-mails name the
  site again. They read "Vítejte v aplikaci " with the name missing since the e-mails were
  restyled; they now use `RECODEX_TITLE`, like the subject.

## [1.1.1] - 2026-12-12

### Fixed

- After a deployment recreated `web-next`, `api` or `monitor`, the proxy kept sending requests to
  the container's old address and the site answered 502 until the proxy was restarted. nginx now
  looks the services up again while it runs. The configuration is a mounted file, so `up -d` does
  not pick it up: restart the proxy once after upgrading (`docker compose restart proxy`).
- v1.1.0 published only the `web-next` image: GHCR refused the others, which were pushed all at
  once. A release now pushes its images one at a time, so from this version on all five are in
  GHCR. To run images, deploy this version or later; for 1.1.0, build from source.

## [1.1.0] - 2026-12-12

### Added

- Every release publishes the stack's images to GHCR as `ghcr.io/upol-kmi/upolnicek-<service>:X.Y.Z`
  (api, broker, worker, monitor, web-next). To run a release without building it, check out its
  tag, set the new `.env` key `UPOLNICEK_VERSION` to its version and run `docker compose pull`
  and `docker compose up -d` (README, "Updating"). Left empty, the key changes nothing: the images
  are built from `repos/` as before, now tagged `local`.

## [1.0.1] - 2026-12-11

### Security

- The API ships guzzlehttp/guzzle 7.17.4 instead of 7.15.2, which fixes GHSA-q8xj-qg45-4pvq,
  GHSA-fhrc-5gm6-wm85, GHSA-q8h8-pjjq-cq2h, GHSA-hpvq-6rrx-pc47 and GHSA-gqx6-m769-3x35 (a
  bypassed proxy, proxy credentials and URI fragments disclosed, misread response headers and
  hosts). Rebuild and recreate the API.

## [1.0.0] - 2026-11-30

### Added

- Python submissions can import `numpy`, `pandas` and `matplotlib`. Rebuild and recreate the
  worker. An exercise that plots needs a memory limit above 64 MB: a single figure was measured at
  about 77 MB.
- `services/worker/requirements.txt` lists, with exact versions, every Python package the worker
  offers to submissions. To offer another, add it there and rebuild the worker.
- CI (`.github/workflows/ci.yml`): every push and pull request, and once a night, the pinned stack
  is audited for known vulnerabilities in its Python, npm and Composer packages; the images are
  built only when the audit passes.
- Releases (`.github/workflows/release.yml`): pushing a tag `vX.Y.Z` re-runs CI and publishes a
  GitHub Release from this file.
- Dependabot (`.github/dependabot.yml`): weekly pull requests for the worker's Python packages,
  base images, compose images and GitHub Actions.
- `AGENTS.md`: the working rules for agents in this repository, including the changelog and
  release procedure.

### Changed

- The sandbox pins OpenBLAS to one thread (`OPENBLAS_NUM_THREADS=1`). Without it numpy starts a
  thread per host core and a submission is charged CPU time for all of them -- 1.4 s for three
  imports on a 15-core machine, against 0.27 s with the pin.
- The sandbox points `XDG_CACHE_HOME` and `XDG_CONFIG_HOME` into its own `/tmp` and binds
  `/etc/fonts` read-only, so plotting leaves no cache files beside a submission's outputs and no
  fontconfig error on its stderr.

### Security

- The frontend (`web-next`) moves to Next.js 16.4.5, from 16.3.1, which had five critical
  advisories open against it (unauthenticated remote code execution among them), and to patched
  `sharp`, `zod` and `source-map-js`. `pnpm audit` reports nothing for the pinned commit. Rebuild
  and recreate `web-next`.
- The API (`api`, `api-worker`) moves to `league/commonmark` 2.10.10, `symfony/yaml` 8.1.13 and
  `guzzlehttp/guzzle` 7.15.2, clearing sixteen advisories, most of them denial of service through
  crafted Markdown or YAML. `composer audit` reports nothing for the pinned commit. Rebuild and
  recreate both.
- The worker's Python is 3.13.18 (was 3.13.1, from December 2024), its pip is upgraded at build
  time, and the image applies pending Debian security updates when built. Build with
  `docker compose build --pull worker`.
