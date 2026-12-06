# External Agent Handoff Protocol

This workspace has no configured Git remote or hosted issue tracker. The
Markdown tickets in `Tickets\` are the initial shared work queue. They support
auditable handoffs, not transactional locking or automatic conflict detection.

## Claiming work

1. Read `README.md`, `Roadmap.md`, `Architecture.md`, `Testing.md` and the
   complete ticket. Follow every dependency link and verify its current status.
2. Confirm that acceptance criteria are actionable and no decision or safety
   prerequisite is unresolved. If not, report the exact blocker in the ticket;
   do not infer authorization.
3. Coordinate with the user/session owner before claiming if another agent may
   be editing the same ticket or overlapping files. Record owner/agent,
   start-of-work context and intended files under the ticket's claim section.
4. Change status to **In Progress** only after coordination. One ticket per
   independently owned change; do not concurrently claim overlapping files.

## Implementation and safety

- Work only within ticket scope. Do not weaken existing read-only behavior,
  enable provider writes, overwrite tenant data or change fixture state outside
  explicit ticket acceptance and authorization.
- Use synthetic disposable data by default. Never expose personal genealogy
  data, credentials, private paths or unreviewed logs in a ticket or shared
  context.
- Preserve existing user changes. Do not rewrite unrelated evidence or claim
  that a historic pass is a fresh validation.
- If an acceptance criterion is unsafe, impossible, contradictory or
  dependent on unverified behavior, stop that slice and document the blocker.
  Do not substitute success-shaped fallbacks.

## Evidence and handoff

Before handing off, update the ticket with:

- files/areas changed and any intentional scope adjustment;
- exact build/test commands, versions and platform;
- pass/fail/blocked/skipped counts and concise outcomes;
- fixture type and safety/integrity evidence without sensitive records;
- known limitations, unresolved questions and downstream consequences;
- status **Review** when complete and awaiting review, or **Blocked** with a
  concrete dependency and evidence.

The reviewer checks the diff and acceptance evidence. Only the reviewer or
coordinating owner marks **Done** after current tests and criteria are
verified. Update `Backlog.md` when status/dependencies change. Do not erase the
handoff history.

## Coordination limits

Editing a Markdown claim is not a lock. For parallel execution, the user or
session owner must explicitly assign disjoint tickets/files and resolve
integration order. Agents must not relaunch/nest other agents or assume that a
ticket is theirs because it appears Ready.

## Ticket claim template

```text
Owner/agent:
Claimed at:
Current branch/worktree:
Planned files:
Dependency check:
```
