---
name: breakage-scan
description: "Read-only audit of any project's codebase for the ways it breaks its own business, not only security: value given away free, state that contradicts itself, data that can be corrupted or invented, things a stranger can call cheaply that cost the owner, missing operations basics, and tests that pass while the product is broken. Works for web apps, APIs, static sites, mobile apps, scrapers and pipelines, bots, AI features, CLIs and libraries, in any language. Use when the user asks for a \"breakage scan\", \"business breakages\", \"audit this repo like that report\", \"is this production ready\", \"launch readiness\", or a re-scan after fixes. Produces one ranked report with file:line evidence and a fix order. For a deep security-only review, use a dedicated security review instead."
---

# Breakage scan

Find what makes the product fail at its own job, prove each finding from the
source, rank by damage to the business, and give a fix order. Read-only: the
scan changes no code, data or settings. Fixes are a separate round, after
the owner picks which ones.

The strongest findings are rarely classic security bugs. They are
contradictions: an endpoint that renews access without payment, a verify
step that calls every valid token invalid, "publish" that publishes
nothing, a seed script that invents history, a close path that forgets to
hide what the other close paths hide. Look for those first.

## 0. Size the scan

1. **Project type.** Pick every type that applies; the table says which
   lenses (section 3) matter most. Run the others briefly; skip a lens only
   when it cannot apply, and say so in the report.

   | Type | Focus lenses | Extra questions |
   |---|---|---|
   | Web app or API with accounts | all | - |
   | Static or marketing site | D, H, I, K | Forms and contact endpoints that spam or relay mail; third-party scripts and what they collect; broken links, redirects, SEO tags; build reproducible |
   | Mobile or desktop app | A, B, D, I, J | Secrets or keys in the bundle; trust in client-side checks; offline state that conflicts with the server; forced-update path; store policy items (account delete, privacy labels) |
   | Scraper, pipeline, sync or cron | C, E, F, H | Source changes silently produce empty or wrong data; reruns duplicate or invent rows; partial runs leave mixed state; site terms and rate rules respected; alerts when output stops |
   | Bot or messaging integration | A, D, F, H | Commands any user can call; replay of webhooks; per-user and per-chat limits; platform quota and ban risk |
   | AI or LLM feature | A, D, F, I | Prompt injection from user or fetched content reaching tools or data; model output stored as fact; cost per call a stranger can trigger; personal data sent to the model vendor; no fallback when the model is down |
   | CLI or library | C, D, G, J | Destructive defaults; unsafe input paths; breaking changes without version bumps; supply chain (publish rights, lockfile) |
   | Payments live | A first | Webhook is the source of truth, not the redirect; refunds and disputes reach access; amounts in integer minor units |

2. **Stack.** Note the language, framework, database, host and edge (CDN,
   proxy, WAF), so "missing" claims check the right places (section 4).

3. **Dependency audit command** for the stack: `npm audit --omit=dev`,
   `pnpm audit --prod`, `yarn npm audit`, `pip-audit`, `cargo audit`,
   `govulncheck ./...`, `bundle audit`, `composer audit`, `dotnet list
   package --vulnerable`, or the project's own gate step. Run it once.

4. **Mode.** Solo (one session runs all lenses in order), or split across
   workers (section 7). A repo under about 300 source files is fine solo.

5. **Where the report goes:** the project's doc home (Linear, GitHub issue or
   wiki, a `docs/` folder, Notion). If it has none, a private Artifact page.

## 1. Learn what the product sells

Before reading code, write three lines:

- What the user pays for or trusts (access, a listing, a record, privacy,
  correct data, a working tool).
- What the operator must control (who gets in, what is public, what is
  true, what it costs to run).
- What would end the product if it broke (free access, faked history,
  leaked personal data, a bill that grows with strangers' traffic, lost
  data with no backup, a ban by a platform it depends on).

Every finding ties back to one of these lines. A finding that touches none
of them is P3 at most. When no money moves, P0 is about personal data,
trust and the bill.

## 2. Map the surface

List, with paths:

- every entry point (route, handler, command, screen action, job, webhook)
  and who can reach it: anyone, signed in, which role;
- every state field (status, outcome, flags, timestamps that mean a state)
  and every place that writes it;
- every import, seed, sync, cron or job that writes data;
- every external service, and its quota or bill;
- the deploy model the code assumes (serverless, container, local disk,
  in-memory caches) and the one the repo really deploys to;
- a coverage table: one row per group of entry points (for example sign-in,
  listings, search, uploads, webhooks, jobs, admin), one column per lens.
  Fill each cell during the scan with covered, not covered or out of
  scope. One run never covers everything; the table says what is left;
- the owner's standing decisions (what is public on purpose, switches off
  by default, free-tier trade-offs). These are not findings. An open
  decision is mentioned once, not ranked. Read the project's memory,
  README, decision log or handoff file to find them.

## 3. Scan by lens

The questions are the start, not the end. Translate them to the project
type: "route" may be a screen, a command or a job; "database" may be a file,
a sheet or a store.

**A. Value, access and entitlement**
- Can a user get, extend or keep the paid or gated thing without the
  payment or approval step? Try each entry point as the lowest role that
  can reach it.
- Do two entry points disagree on what "valid" means (create vs verify vs
  redeem)?
- Can an optional or null field turn a bounded value into "forever"?

**B. State machines**
- Is one fact stored in two places (a status on the row and on a child
  table; a timestamp and an enum)? Find every writer of each; do they stay
  in sync?
- Does each action do what its name says (publish shows it, unpublish
  hides it, cancel ends as cancelled)?
- When several paths reach the same end state (close, ban, suspend, failed
  check, delete, vendor webhook), put each path's side effects in one
  table (hide content, decline open items, revoke sessions, remove files).
  A path that skips one is a finding. Side paths added later, such as
  webhooks, are where this breaks.
- Does every read path check the same thing? A list may hide an item that a
  direct link, a saved item or an action still accepts.
- Can a generic update or bulk endpoint write the same field and skip the
  guarded transition?
- Is the transition atomic (conditional update, lock, unique key) or
  read-check-write with last write wins?
- Is idempotency in memory only (lost on restart, not shared across
  instances)?

**C. Data integrity**
- Does any seed, import or repair script invent values (default outcomes,
  backfilled dates) that look like real history?
- Is a "single transaction" really one, or is follow-up work outside it?
- Do IDs made by imports pass the entry-point validators? Do tests use the
  same ID shape as production?
- Can admins hard-delete records that are the audit history?
- In a multi-step delete or scrub, does every step that cannot be undone
  (vendor copy, files) come after the last hold check?
- Can a seed or demo script run against production? Is its data marked so
  a launch check can find it?

**D. Exposure and abuse**
- "Active" confused with "visible": lists that return everything active
  when only public items should show.
- Limits on sign-in (per address and per account), sign-up, verify, search,
  contact forms, expensive reads. CORS is not protection.
- Security headers, the dependency audit, uploads (type by bytes,
  re-encode, strip metadata, size and dimension caps), Host-header trust,
  raw IDs as the only boundary, secrets in client bundles.
- Account lifecycle: verification, reset, session revoke on password
  change, suspended users at the sign-in step, admin step-up.
- Validation drift: the same field checked differently on two write paths.
- Bulk harvest: for every entry point that returns contact or personal data
  (phone, email, exact address), how many can one account, and a farm of
  new accounts, get per day? Is the count durable?
- In-memory limits and caches (owned by this lens only): do they hold with
  two instances, after a restart, and when the client address is unknown?

**E. Data model**
- Times or money stored as strings or floats; JSON doing the work of rows.
- Indexes against the real filters and sort orders.
- Duplicated mutable state; nullable fields the main flow requires.
- Hard-coded tiers, slugs, time zones and markets repeated across files;
  "today" computed in the wrong zone.

**F. Cost and performance**
- Public entry points that load whole tables or recompute all-time totals
  per call; no cache where the answer is the same for every visitor.
- Reads that cause writes (per-request analytics); N+1 loops; sort after
  paginate; offset paging on hot lists.
- Anything whose bill grows with strangers' traffic on a free or metered
  plan.
- Shared quotas a stranger can spend (geocoder, error reporting, mail, AI
  tokens, free database compute) so real users lose the feature.
- Stores that only grow (rate-limit rows, expired sessions, logs, audit
  rows written when nothing changed).

**G. Architecture and contract**
- God files, dead or duplicate code paths, two validation libraries.
- Inconsistent response and error shapes; no typed or versioned contract
  between parts.
- Roles that exist in the schema but not in the checks; no separation of
  duties for money or history.

**H. Operations**
- Health check that never touches its dependencies; no readiness check a
  load balancer can call.
- Request IDs, structured logs, error reporting, alerting, audit log with
  actor, before, after, reason.
- Reproducible builds (lockfile used), a migrations step the deploy cannot
  skip, backup and a tested restore, rollback.
- A backup or job that ends green when a secret is missing; a failure
  nobody is told about.
- Scheduled jobs (owned by this lens only): do they run when the host
  sleeps, and do they keep a metered service awake?

**I. Privacy and compliance**
- Personal data stored, sent to vendors, kept how long; export and delete;
  consent records; age, region or store-policy rules the product needs.
- Privacy page claims that depend on a dashboard setting nobody recorded.

**J. Tests that give false confidence**
- What actually runs the full suite and the audit, and on which machine?
  A hook that can be skipped, or a fast mode that drops end-to-end and
  audit, is not a gate. Report today's audit result.
- Mocked storage vs real; no end-to-end; no concurrency tests; no
  seed-then-read test. For each P0 and P1, name the missing test that
  would have caught it.

**K. Small but real**
- Config fallbacks that differ from the docs (ports, origins), "today" that
  returns yesterday, mixed units in one number, partial updates that
  require every field, exported helpers that can change roles, comments
  that say the opposite of the code.

## 4. Prove every finding

- Read the cited lines yourself. Cite `path:line` (or a range) for each
  claim. No citation, no finding.
- Write the failure as a scenario: who does what, and what goes wrong.
- Mark each item CONFIRMED (traced end to end in source, or reproduced
  with a local test) or NEEDS CHECK (one fact is not in reach). A NEEDS
  CHECK item names the exact missing fact and how the owner can check it
  ("Netlify: which header carries the visitor address?"). It gets no P
  rank until the fact is known.
- Before claiming something is missing (limit, header, audit, backup),
  search the code, middleware and every layer from section 0 step 2: host
  config, edge or CDN rules, proxies, workflows. Present at the edge is not
  missing. If the deciding setting lives only in a dashboard or a host
  that the repo does not show, do not guess either way: it is NEEDS CHECK.
- List what is already done well, so the fixes do not undo it.
- Live systems: at most a few read-only requests a visitor could make. No
  sign-in attempts, no load, no writes, no scanners.
- No secrets, tokens, connection strings or personal data in the report.

## 5. Rank

- **P0 business-critical**: free money or access, faked or corruptible
  records the product sells, personal data exposed, a cost or outage a
  stranger can trigger.
- **P1 trust or integrity**: a real trust boundary or state rule broken,
  not yet business-ending.
- **P2 model, performance, architecture, operations**: will hurt at scale
  or during an incident.
- **P3 small**: wrong but cheap.

Only CONFIRMED items get a rank. The rank follows the damage you can state
from the evidence, not the damage that could follow. To choose between two
ranks, ask: does the evidence show the rule fully defeated, with a named
person or business harmed, or only weakened? If you cannot say who is
harmed and how, take the lower rank.

## 6. Report

One document, in this order:

1. Scope line: commit scanned, types, mode. Then the coverage table from
   step 2, so the reader sees what was not covered.
2. The three lines from step 1.
3. Findings, P0 to P3, numbered across the whole report. Each: a title that
   states the consequence ("Customers can renew access without paying"),
   evidence with `path:line`, the scenario, the
   smallest fix. P2 and P3 may be table rows.
4. NEEDS CHECK items: each with the missing fact and how to check it.
5. Tests that would have caught the P0 and P1 items.
6. Already good (short).
7. Fix order: before real users, with the next infrastructure move,
   structural, small.
8. Final assessment in three sentences.

Plain words. Short sentences. No praise or filler.

## 7. Split across workers

- **Two workers:** one takes A, B, C, E, F; the other D, G, H, I, J, K.
  **Three:** A, B, C / D, E, F / G to K. Everyone does steps 0 to 2.
- The brief names the commit, the read-only rule, the live-request limit,
  the owner's standing decisions, and the round folder. Each worker writes
  `report-<name>.md` there.
- Each worker then checks another's P0 and P1 items, and the P2 items the
  writer is least sure of, against the cited lines, once: AGREE, DOWNGRADE
  (with reason) or WRONG (with the line that disproves it).
- Rank disputes are normal. The orchestrator decides each one against the
  three lines from step 1, keeps both views in the item, and says which it
  chose.
- Merge duplicates by root cause, not by lens.
- The orchestrator relays each worker report as it arrives (one table per
  report), then merges into one numbered report, drops WRONG items,
  publishes it in the doc home, and relays every P0 and P1 in full.

## 8. Re-scan

On a later run of the same project, start from the last report: mark each
old item FIXED (cite the change), STILL OPEN or CHANGED, then add new items.
Re-read the current code for every old item before you mark it; an old
finding is not carried forward on the old evidence. Old NEEDS CHECK items
and not-covered cells in the coverage table are this run's work first.
Keep the numbering of old items so links and issues still point right.

## 9. Anti-patterns

1. A best-practice gap reported as a breakage, with no person or business
   harmed in the scenario.
2. Guessing what a host, edge, dashboard or vendor does when the repo does
   not show it. Use NEEDS CHECK.
3. A P rank on a NEEDS CHECK item, or a rank above the damage the evidence
   shows.
4. A standing decision of the owner reported as a finding.
5. A report written before the cross-check, or a merged report where the
   chat summary and the document disagree.
6. In a re-scan, an old finding kept or closed without re-reading its
   current code.
7. "Everything else is fine." The coverage table says what was not looked
   at.
8. Live probing beyond a few visitor-level reads, or any change to code,
   data or settings during the scan.
