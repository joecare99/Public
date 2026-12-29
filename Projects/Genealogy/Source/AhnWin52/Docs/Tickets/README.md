# Ticket Queue

Use the [Agent Protocol](..\Agent-Protocol.md). The ticket Markdown is the
local source of truth; there is no configured remote tracker or synchronization.
Stable IDs are permanent. Do not reuse IDs when tickets are deferred or closed.

## How to work a ticket

1. Verify parent epic/feature, dependency status and acceptance criteria.
2. Coordinate ownership; a file-based claim is not a lock.
3. Change `Ready` to `In Progress` and fill the claim fields before edits.
4. Implement only the bounded scope, then record fresh evidence and test
   results. Mark `Review` or `Blocked`; only mark `Done` after acceptance.
5. Update [Backlog](..\Backlog.md) if a ticket status changes.

## Status definitions

- `Ready`: prerequisites are complete; work may be coordinated and claimed.
- `In Progress`: an owner is actively implementing.
- `Blocked`: a dependency, decision or evidence gate prevents safe progress.
- `Review`: implementation is ready for independent review.
- `Done`: acceptance criteria and required current tests/evidence are satisfied.

## Ticket fields

Every ticket records stable ID, epic/feature, type, priority, status,
dependencies, goal/scope, non-goals, file areas, task breakdown, acceptance
criteria, test/evidence plan, risks, claim and handoff. Do not put credentials
or genealogy records in tickets.

## Queue

| ID | Title | Priority | Status |
|---|---|---:|---|
| [AW52-0001](AW52-0001.md) | Create DevOps plan and ticket foundation | P0 | Review |
| [AW52-0002](AW52-0002.md) | Baseline and traceability inventory | P0 | Review |
| [AW52-0003](AW52-0003.md) | Reproducible Windows/Linux gates | P0 | Blocked |
| [AW52-0004](AW52-0004.md) | Portability and writable path audit | P0 | Blocked |
| [AW52-0005](AW52-0005.md) | Open and switch tenant | P1 | Blocked |
| [AW52-0006](AW52-0006.md) | Tenant storage boundary | P1 | Blocked |
| [AW52-0007](AW52-0007.md) | Read-only capability and write gating | P1 | Blocked |
| [AW52-0008](AW52-0008.md) | Person search and family navigation | P1 | Blocked |
| [AW52-0009](AW52-0009.md) | Gated person and relationship editing | P2 | Blocked |
| [AW52-0010](AW52-0010.md) | Paradox provider conformance gates | P0 | Blocked |
| [AW52-0011](AW52-0011.md) | Tenant backup and verification | P1 | Blocked |
| [AW52-0012](AW52-0012.md) | Recoverable restore into existing tenant | P1 | Blocked |
| [AW52-0013](AW52-0013.md) | GEDCOM 5.5.1 export | P2 | Blocked |
| [AW52-0014](AW52-0014.md) | GEDCOM import and merge | P2 | Blocked |
| [AW52-0015](AW52-0015.md) | GEDCOM 7 feasibility assessment | P3 | Blocked |
| [AW52-0016](AW52-0016.md) | Usability, diagnostics and feature mapping | P2 | Blocked |
| [AW52-0017](AW52-0017.md) | Windows/Linux release validation | P1 | Blocked |
| [AW52-0018](AW52-0018.md) | Connect GenealogyDataModule to DBParadox | P1 | Blocked |
| [AW52-0019](AW52-0019.md) | Safe protected-tenant reads | P0 | Blocked |
| [AW52-0020](AW52-0020.md) | Verify protected tenant reads | P0 | Blocked |
| [AW52-0021](AW52-0021.md) | Verify isolated preview tenant switches | P1 | Review |
| [AW52-0022](AW52-0022.md) | Verify preview startup from a read-only installation | P0 | Blocked |
| [AW52-0023](AW52-0023.md) | Evaluate portable fpPDF report export | P0 | Review |
| [AW52-0024](AW52-0024.md) | Correct FOKO report content and layout | P1 | Done |
| [AW52-0025](AW52-0025.md) | Implement portable PDF export without losing contracts | P0 | Done |
| [AW52-0026](AW52-0026.md) | Establish read-only FOKO DBF access | P2 | Review |
| [AW52-0027](AW52-0027.md) | Characterize source-title matching | P1 | Review |
| [AW52-0028](AW52-0028.md) | Verify DBParadox alpha-text decoding | P0 | Review |
| [AW52-0029](AW52-0029.md) | Characterize disposable DBParadox writes | P0 | Review |
| [AW52-0030](AW52-0030.md) | Resolve LOC character encoding | P0 | Review |
| [AW52-0031](AW52-0031.md) | Render prepared Unit15 pages on Linux | P1 | Review |
| [AW52-0032](AW52-0032.md) | Read-only tabs in the tenant preview | P1 | Review |
| [AW52-0033](AW52-0033.md) | Reuse the siblings frame in the read-only preview | P1 | Review |
| [AW52-0034](AW52-0034.md) | Safe read-only details frame | P1 | Blocked |
| [AW52-0035](AW52-0035.md) | Delphi-compatible relationship frame | P1 | In progress |
| [AW52-0036](AW52-0036.md) | Read-only person text tab | P2 | Blocked |
| [AW52-0037](AW52-0037.md) | Read-only address tab | P2 | Blocked |
| [AW52-0038](AW52-0038.md) | Read-only image tab | P2 | Blocked |
| [AW52-0039](AW52-0039.md) | Guard direct preview reads against pending recovery | P0 | Review |
| [AW52-0040](AW52-0040.md) | Route tenant lifecycle and tab data through the data module | P0 | In Progress |
| [AW52-0041](AW52-0041.md) | Map the marriage-edit write capability | P2 | In Progress |
| [AW52-0042](AW52-0042.md) | Define DataModule-owned global-list rename and merge | P2 | Blocked |
| [AW52-0044](AW52-0044.md) | Provide DataModule-owned place suggestion snapshots | P1 | Blocked |
| [AW52-0045](AW52-0045.md) | Port Delphi behavioral tests to FPCUnit | P0 | In Progress |
| [AW52-0046](AW52-0046.md) | Create a compatible empty tenant | P1 | Blocked |

Tickets 0001/0002 remain in Review pending independent acceptance. Tickets
0020–0023 are bounded evidence slices that do not alter parent safety gates;
0024–0026 track separate follow-up implementation and compatibility work.
