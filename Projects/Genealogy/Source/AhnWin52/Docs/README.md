# AhnWin52 Delivery Plan

This folder is the working, repository-local DevOps plan for incrementally
modernizing the Lazarus application. It describes intended work; it does not
assert that planned behavior, provider compatibility or historical test
results have been freshly verified.

## Scope

- Target Lazarus/Free Pascal on Windows and Linux.
- Keep the installation directory usable without write permission.
- Open or switch tenant directories through the application; one tenant is
  active at a time; create a new empty 5.1a-compatible tenant.
- Start with safe tenant opening, person search and family navigation, then
  establish preservation, backup/restore, editing and GEDCOM 5.5.1 workflows.
- Use the user's Paradox SQL driver where its capabilities are proven. Keep a
  provider boundary for possible future SQL backends; do not imply that another
  backend is already implemented or interchangeable.
- Restore only into an existing tenant, after an explicit warning. GEDCOM
  import is intended to support both a new tenant and a confirmed merge into
  the active tenant.

The first final release targets as complete a 5.1a feature match as possible,
including native tenant-file round trips, and a closely matching appearance.
Read-only and other incomplete milestones are explicitly intermediate. GEDCOM
7 remains a separate future assessment.

Migrate incrementally to full MVVM and interface-based dependency injection.
Reuse or port the Delphi reference tests wherever feasible, recording equivalent
coverage and exceptions. Follow the QuickReport-free Delphi reporting design
with fpPDF; LazReport is not a target dependency.

## Start here

1. Read [Roadmap](Roadmap.md) for milestones and dependency gates.
2. Read [Architecture](Architecture.md) for proposed boundaries and known
   constraints.
3. Use [Backlog](Backlog.md) to find ticket IDs and dependencies.
4. Follow [Testing](Testing.md) before making or claiming completion.
5. Claim one ticket using [Tickets](Tickets/README.md) and
   [Agent Protocol](Agent-Protocol.md).
6. Check [Evidence Matrix](Evidence-Matrix.md) for the latest bounded code,
   dependency and Windows build/test inventory.
7. Follow [AW52-0045](Tickets/AW52-0045.md) for porting the Delphi behavioral
   tests and recording cases that remain platform- or feature-specific.
8. See [Personenreferenzen](Personenreferenzen.md) for the witness and
   godparent reference format and its current limitations.

## Reference precedence

1. `..\..\Delphi_Ahnenwin\docs\Referenz-Testmatrix.md` and the reconstructed
   Delphi code are the primary behavioral reference. Its evidence distinguishes
   tested behavior from assumptions and open comparisons.
2. `..\..\Projects_AhnenWin\AHNWIN51.dpr` and associated IDR reconstruction
   artifacts are secondary evidence. Decompiled control flow is not by itself
   a verified user-facing contract.
3. Existing Lazarus code and tests show the current implementation, not
   necessarily feature parity or production-safe provider behavior.
4. `..\..\..\DevOps\AhnWin-Next-Reconstruction-Slices.md` and linked
   reverse-engineering records contain provider and writer gates. Consult the
   latest source before relying on a historic result.

When sources conflict or evidence is missing, record the discrepancy and
resolve it with a named test/evidence ticket; do not silently select a
success-shaped interpretation.

## Status vocabulary

- **Ready** — prerequisites are complete and work can be claimed.
- **In Progress** — one explicitly coordinated owner has claimed the work.
- **Blocked** — a prerequisite, decision or evidence gate is unresolved.
- **Review** — implementation and required evidence are available for review.
- **Done** — acceptance criteria are met and current test/evidence results are
  recorded.

Ticket files in `Tickets\` are the local source of truth. No GitHub remote,
external tracker or automatic synchronization is configured in this workspace.
