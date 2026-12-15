# Planning documents

## Where the method comes from
Michael Kocher's reel "6 Documents to Have Before Vibe Coding a Website". Write six documents before any code, so workers build from a fixed spec. Keep that method. Adapt the headings to the project.

Each document opens with Overview and ends with two lists:
- **Decided**: calls made, each with a one-line reason, so the user can overturn them.
- **For the user**: only money, irreversible steps, scope, first account access and forks with no basis to choose. Each item has full options and a recommendation.

## The six documents
Write in this order. Later documents cite earlier ones. One worker per document. A second worker reads each for gaps and conflicts with the others.

### 01 PRD (product requirements)
Overview. Product goal. Who it is for. What competitors teach us. Features (table: Feature, Description, Expected behaviour). Not doing. Product rules (decided). Success measures. Legal constraints that shape the product.

### 02 TRD (technical requirements)
Overview. Technical goals. Stack (table: Area, Tool, Purpose). Route chosen: adopt, assemble or build, with reasons. Architecture. Client state: a table of each kind of state (server data, UI state, URL state, session), who owns it (server cache, global store, URL, component), what survives a page change, and why. Name the libraries (for example a server-data cache and a small global store). Hosting and environments. Versions pinned. Testing and the local gate. Security. Open questions.
Rules: use existing templates and services before building. Permissive licences only unless the user approves one. Pin dependency versions exactly, and check the week's security advisories before pinning.

### 03 App flow
Overview. Ground rules for every flow. Each screen or page, with its states (empty, loading, error). Staff or admin workflows. Actions no single role may do alone. User journeys. Gaps against the schema, resolved.

### 04 Design brief
Overview. Direction. Brand identity. Palette with hex values, light and dark. Type (check the font rules in `templates/values.md`). Screens and components. Reference boards. Show the user real reference screenshots and get their pick before any UI is built.
UI mock gate (any project with a UI): after `04 Design brief` passes cross-review, delegate a self-contained interactive light and dark HTML mock of the primary screen and core states (no external CDNs, exact palette and font rules), plus rendered light and dark PNGs. Scan the PNGs once and cut words a visual already says, then show the user on an Artifact page. No UI PR starts until they approve the mock.

### 05 Backend schema
Overview. Data model. Status state machines. Access control as a grid (role by entity, with "own data only"). Data storage. Retention and deletion. Open questions.
Rule: the access grid also exists as a test fixture in the repo. Change the fixture first, then the document.

### 06 Implementation plan
Overview. Goals. How every PR is built (cite the `pr-style` skill). Phases table (Phase, What gets built, Key deliverables). Sequence table of PRs (branch, size, gate checks, dependencies, parallel marker, suggested worker). What the user does or buys before each phase. Launch gate. Risks and what handles them. Milestones.

## Document 07 for a large rework
Any change to how pages connect (multi-page to single-page, panels over lists, intercepting routes) reopens the client state table in 02 before slicing: what state there is, who owns it, what survives a page change. The spec lists one end-to-end test that crosses pages and comes back.

When one area needs a rebuild (a redesign, a new search, a new auth flow), write a 07 spec before slicing it: the asks in the user's words, your calls with reasons, a slice table (slice, issue, worker, depends on), and the order of work. Keep the user's words and the dates. Update it in place as they answer.

## Diagrams
Draw system diagrams as hand-made SVG, one light file and one dark file, in the style of the GottZ/ctx README. Mermaid or ASCII are secondary. Show them to the user on an Artifact page, because they may read from another device.

## Linear
After the user approves the documents:
1. You create the skeleton: project, milestones (one per phase plus Launch gate), labels (one per area, plus "User step", Feature, Improvement).
2. Workers move each document into Linear and write the issues. The orchestrator does no content work once it is delegated. Before the upload, search all documents for machine-local paths (`/Users/`, `/Volumes/`, `file://`) and personal names, and replace them with repo-relative paths and role names. Upload diagram and mock PNGs to Linear's file storage and embed them inline, instead of relative links to local files.
3. After the move the documents live only in Linear. The repo holds no docs folder. Fixtures in the repo stay the source for anything tests read.
4. One issue per PR. Every issue is assigned to the user. Built means Done with the PR attached. To build means Todo.
5. Steps only the user can do go in Backlog. An input they may give but the build can go on without is a High-priority step, not a blocker.
6. Branch names start with the issue ID. PR titles and bodies do not.
7. Set the issue In Progress before any plan, branch or code. Merging sets it Done.
8. The user's approvals stay in chat. Only work they do themselves becomes an issue.
