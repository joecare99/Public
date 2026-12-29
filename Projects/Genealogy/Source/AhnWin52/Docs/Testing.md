# Testing and Evidence Policy

AW52-0042 injects a handled fault after the first synthetic live replacement,
following refusal of a competing SQLDB commit. At the checkpoint the test
compares the mixed live/staged images, observes the prepared journal and held
lock; compensation restores the original family bytes and cleans journal and
stage. Both transactions remain active; retry and rollback, both index
modes, reopened rows and indexes, four family images, locks and full
inventories are checked. Windows/Linux FPC 3.2.2 `-B -Cr`: 27 focused
publisher cases, two optional BDE crash-matrix skips each. The external test
is outside the project commit. No crash-recovery or production-write guarantee
is implied.

AW52-0042 injects a handled fault at `dpeJournalPrepared` after a competing
SQLDB commit is refused. The synthetic journal state and manifest metadata,
unchanged live bytes and held lock are observed at the checkpoint; cleanup
removes journal and stage. Both transactions remain active; retry and rollback,
both index modes, reopened rows and indexes, four family images, locks and full
inventories are checked. Windows/Linux FPC 3.2.2 `-B -Cr`: 27 focused
publisher cases, two optional BDE crash-matrix skips each. The external test
is outside the project commit. No crash-recovery or production-write guarantee
is implied.

AW52-0042 uses the existing publisher fault-injector through a test-only
SQLDB connection override. After a competing commit is refused, a handled
failure at `dpeSnapshotRechecked` occurs after stage validation and the
locked live-family recheck, before journal preparation or replacement. The
test observes lock contention at the checkpoint, then verifies stage cleanup,
unchanged live bytes, lock release, active transactions, retry and rollback,
both index modes, reopened rows and indexes, four family images and complete
inventories. Windows/Linux FPC 3.2.2 `-B -Cr`: 27 focused publisher cases,
two optional BDE crash-matrix skips each. The external test is outside the
project commit. No crash-recovery or production-write guarantee is implied.

AW52-0042's test-only validator wrapper raises a handled exception after the
real validator accepts a complete synthetic stage, following refusal of a
competing SQLDB commit under the family lock. Cleanup removes the stage,
leaves live family bytes unchanged and releases the lock. Both transactions
remain active; retry and rollback, both index modes, reopened rows and
indexes, four family images, locks and full inventories are checked.
Windows/Linux FPC 3.2.2 `-B -Cr`: 27 focused publisher cases, two optional
BDE crash-matrix skips each. The external test is outside the project commit.
No crash-recovery or production-write guarantee is implied.

AW52-0042's test-only wrapper refuses a competing SQLDB commit under the
family lock, then injects a handled failure after all four synthetic stage
members have been written, before `EndBuild` and validation. All four files
are nonempty at the failure point; cleanup removes the stage, leaves live
family bytes unchanged and releases the lock. Both transactions stay active;
retry and rollback, both index modes, reopened rows and indexes, four family
images, locks and full inventories are checked. Windows/Linux FPC 3.2.2
`-B -Cr`: 27 focused publisher cases, two optional BDE crash-matrix skips
each. The external test is outside the project commit. No crash-recovery or
production-write guarantee is implied.

AW52-0042's test-only wrapper refuses a competing SQLDB commit while the
publisher holds its family lock, then injects a handled failure after the
first staged `.DB` is written. The staged file and directory are removed;
live family bytes remain unchanged and both transactions stay active. Retry
and rollback are checked after the second transaction commits or rolls back,
with both index modes, reopened rows and indexes, four family images, locks
and full inventories. Windows/Linux FPC 3.2.2 `-B -Cr`: 27 focused publisher
cases, two optional BDE crash-matrix skips each. The external test is outside
the project commit. No crash-recovery or production-write guarantee is implied.

AW52-0042's test-only wrapper refuses a competing SQLDB commit under the family
lock, then injects a handled failure before stage building. The lock is
released, both transactions remain active and the family is unchanged. The
second transaction can commit or roll back; the first can retry only while its
snapshot remains unchanged, or roll back. Both index modes, reopened rows and
indexes, four family images, locks and full inventories are checked.
Windows/Linux FPC 3.2.2 `-B -Cr`: 27 focused publisher cases, two optional
BDE crash-matrix skips each. The external test is outside the project commit.
No concurrent-process, crash-recovery or production-write guarantee is implied.

Before this publisher-test extension, a staged-counter type mismatch and stale
rollback index comparison were corrected in the external component tree. Its
full FPC 3.2.2 `-B -Cr` suite then passed on Windows/Linux: 178 cases, five
optional fixture skips each. Those external changes are not in the project
commit. No application build or real tenant was tested.

AW52-0042's test-only stage-builder wrapper attempts a second, already staged
SQLDB commit while the first publisher holds the family lock. It is refused;
the first publication succeeds, and the second retry conflicts until rollback.
Both index modes, reopened rows and indexes, complete family bytes, locks and
inventories are checked. Windows/Linux FPC 3.2.2 `-B -Cr`: 27 focused
publisher cases, two optional BDE crash-matrix skips each. The external test
revision is outside the project commit. The no-memo, same-process experiment
does not establish recovery or production-write safety.

AW52-0042's test-only publisher override commits a second SQLDB update after
the first snapshot precheck but before the family lock. The publisher rejects
the stale family under lock; retry and read conflict until explicit rollback,
which preserves the other commit. Both index modes, reopened rows and indexes,
family bytes, locks and complete inventories are checked. Windows/Linux FPC
3.2.2 `-B -Cr`: 27 focused publisher cases, two optional BDE crash-matrix
skips each. The external test revision is outside the project commit. No
concurrent-process, recovery or production-write guarantee is implied.

AW52-0042's disposable two-connection SQLDB test starts a new transaction on
the same family after a snapshot conflict and rollback. It reads the other
writer's committed value and reapplies the previous update; commit preserves
both values, while rollback preserves the other writer's family bytes.
Both index modes, reopened rows and indexes, bytes, locks and complete
inventories are checked. Windows/Linux FPC 3.2.2 `-B -Cr`: 27 focused
publisher cases, two optional BDE crash-matrix skips each. The external test
revision is outside the project commit. No automatic merge, concurrent-process,
recovery or production-write guarantee is implied.

AW52-0042 uses two sequential SQLDB connections on one disposable family.
After the second commits, the first connection refuses commit, retry, read
and update of its changed snapshot; its transaction stays active and
rollback preserves the second commit. A new transaction can update another
family. Both index modes, reopened rows and indexes, bytes, locks and complete
inventories are checked. Windows/Linux FPC 3.2.2 `-B -Cr`: 27 focused
publisher cases, two optional BDE crash-matrix skips each. The external test
revision is outside the project commit. No concurrent-process, recovery or
production-write guarantee is implied.

AW52-0042's disposable SQLDB test holds the staged family's cooperative lock
in the same process. Commit raises `EDBParadoxFamilyLockError` and retains
the active transaction, staged value and single-family guard. After lock
release, retry or rollback succeeds and another supported family can be
updated in a new transaction. Both index modes, reopened rows and indexes,
bytes, locks and complete inventories are checked. Windows/Linux FPC 3.2.2
`-B -Cr`: 27 focused publisher cases, two optional BDE crash-matrix skips
each. The external test revision is outside the project commit. No
concurrent-process, crash-recovery or production-write guarantee is implied.

AW52-0042 uses two supported disposable families to test the single-family
boundary across transaction completion. After refusal of the second family,
it can be updated in a new transaction on the same connection after either
commit or rollback; all four commit/rollback combinations are checked in
both index modes. Reopened values, rows, index entries, family bytes and the
complete inventory are checked. Windows/Linux FPC 3.2.2 `-B -Cr`: 27 focused
publisher cases, two optional BDE crash-matrix skips each. The external test
revision is outside the project commit. No multi-table atomicity or
production-write guarantee is implied.

AW52-0042's disposable two-family SQLDB test stages an update, catches the
single-family refusal, then inserts into the staged family with generated
ID 4. Rollback preserves prior family bytes and counter 3; commit publishes
both changes and counter 4. Both index modes, committed rows and index entries,
reopened values, family bytes and inventories are checked. Windows/Linux FPC
3.2.2 `-B -Cr`: 27 focused publisher cases, two optional BDE crash-matrix
skips each. The external test revision is outside the project commit. No
multi-table atomicity or production-write guarantee is implied.

AW52-0042's disposable two-family SQLDB test stages an update, catches the
single-family refusal, then deletes another row in the staged family.
Rollback retains both prior values and family bytes; commit publishes the
update and deletion. Both index modes, committed rows and index entries,
reopened values, family bytes and full inventories are checked. Windows/Linux
FPC 3.2.2 `-B -Cr`: 27 focused publisher cases, two optional BDE crash-matrix
skips each. The external test revision is outside the project commit. No
multi-table atomicity or production-write guarantee is implied.

AW52-0042's disposable two-family SQLDB test now performs another valid
update on the staged family after the single-family refusal. Explicit commit
publishes both updates; rollback discards both. Both index modes, committed
rows and index entries, reopened values, family bytes and full inventories
are checked. Windows/Linux FPC 3.2.2 `-B -Cr`: 27 focused publisher cases,
two optional BDE crash-matrix skips each. The external test revision is
outside the project commit. No multi-table atomicity or production-write
guarantee is implied.

AW52-0042's disposable two-family SQLDB test confirms that after a CP850
pre-staging refusal and a successful write to the other family, another
write to the first is rejected by the single-family guard. The transaction
remains active and staged work survives commit or is discarded by rollback.
Both index modes, rows, index entries, bytes and inventories are checked.
Windows/Linux FPC 3.2.2 `-B -Cr`: 27 focused publisher cases, two optional
BDE crash-matrix skips each. The external test revision is outside the
project commit. No multi-table atomicity or production-write guarantee.

AW52-0042's disposable indexed SQLDB families allow a valid second write
after a caught parameter refusal; explicit commit publishes the valid writes
and rollback discards them. After CP850 pre-staging refusal, a write to a
separate supported synthetic family also succeeds in the same transaction;
only that family is staged. Rows, index entries, bytes and complete inventories
are checked. Windows/Linux FPC 3.2.2 `-B -Cr`: 27 focused publisher cases,
two optional BDE crash-matrix skips per platform. The external test revision
is outside the project commit. This is not a multi-table transaction or
production recovery guarantee. See [AW52-0042](Tickets/AW52-0042.md).

AW52-0042's disposable indexed SQLDB families characterize caught errors:
after a non-ASCII parameter refusal, explicitly committing publishes earlier
staged ASCII work; rollback discards it. A CP850 lossless-rebuild refusal
before staging permits a read and preserves family bytes on commit/rollback.
Both `DBWINUS0` modes pass on Windows/Linux: 27 focused publisher cases,
two optional BDE crash-matrix skips per platform, direct-source FPC 3.2.2
`-B -Cr`. The external test revision is outside the project commit; this is
not a general transaction or production recovery guarantee. See
[AW52-0042](Tickets/AW52-0042.md).

AW52-0042's disposable families place U+00E4 outside an ASCII secondary
key. In both `DBWINUS0` case modes, an ASCII update commits with CP1252;
CP850 is refused by the table-wide lossless-rebuild check before index
folding. Complete rows, index entries, rollback, file bytes and inventories
are checked. Windows/Linux direct-source FPC 3.2.2 `-B -Cr` publisher suite:
27 cases, two optional BDE crash-matrix skips per platform. The external test
revision is outside the project commit; this is not general collation or
production write/recovery evidence. See [AW52-0042](Tickets/AW52-0042.md).

AW52-0042's disposable 200-row mixed-key families contain existing U+00E4
near the end of the second table block. An ASCII SQLDB update commits with
CP1252 and is refused as not losslessly rebuildable with CP850. Both
case-sensitive index fixtures check every table row and XG key, synthetic
block hints, primary and YG boundaries, rollback and complete inventories.
FPC 3.2.2 `-B -Cr` focused publisher suites passed 27 cases on each of
Windows/Linux with two optional BDE crash-matrix skips. The external test
revision is outside the project commit; numeric references are unique, so
these tests do not establish non-ASCII collation. No real tenant, indexed
lookup or production write/recovery guarantee is involved. See
[AW52-0042](Tickets/AW52-0042.md).

AW52-0042's disposable single-block, case-sensitive index fixtures retain
U+00E4 as CP1252 `$E4` or CP850 `$84`. An ASCII SQLDB update commits and
reopens for CP1252; CP850 is refused as not losslessly rebuildable.
Explicit table/index bytes, rollback and complete inventories are checked.
Windows/Linux direct-source FPC 3.2.2 `-B -Cr`: 27 focused publisher cases,
two optional BDE crash-matrix skips per platform. The external test revision
is outside the project commit. No general encoding, indexed-lookup or
production write/recovery guarantee follows. See
[AW52-0042](Tickets/AW52-0042.md).

AW52-0042's disposable `ANSIINTL`/CP1252 table with a `DBWINUS0` index
rejects U+00E4 SQLDB update and insert parameters before index folding in
both case modes. An ASCII control commits; rollback of earlier staged ASCII
work preserves all four files, rows and full inventory. Windows/Linux
direct-source FPC 3.2.2 `-B -Cr`: 27 focused publisher cases, two optional
BDE crash-matrix skips per platform. The external test revision is outside
the project commit; this is not non-ASCII write support, a real-format
oracle, indexed lookup or a production recovery guarantee. See
[AW52-0042](Tickets/AW52-0042.md).

AW52-0042's shared-prefix synthetic SQLDB test checks all 200 full XG keys
and synthetic block hints after update/delete/insert and commit/reopen, in
both `DBWINUS0` case modes. It checks all table records, `.PX` entries and
three YG boundaries; rollback preserves the four files and full inventory.
Direct-source FPC 3.2.2 `-B -Cr` focused publisher suites passed 27 cases
per platform with two optional BDE crash-matrix skips. The external test
revision is outside the project commit. This ASCII-only round trip is not a
real-format oracle, indexed-lookup test or production write/recovery
guarantee. See [AW52-0042](Tickets/AW52-0042.md).

AW52-0042's synthetic SQLDB multiblock test preserves the provider's
lossless-rebuild refusal for a trailing-space family and checks unchanged
bytes. A separate family without trailing spaces passes SQLDB update/delete/
insert, generated ID 201, commit/reopen and rollback of ID 202 on both
platforms. Explicit checks cover all 200 records, two primary entries,
three XG boundaries and YG references/counts, and full inventories. The
FPC 3.2.2 `-B -Cr` focused publisher suite passed 27 cases per platform
with two optional BDE crash-matrix skips. The external test revision is
outside the project commit. No real tenant, indexed lookup, product build,
full suite or production write/recovery guarantee is involved. See
[AW52-0042](Tickets/AW52-0042.md).

AW52-0042's synthetic mixed-key publisher test injects handled failures
after replacing the first and last members in both `DBWINUS0` case modes.
The four original files, old reopened row and full inventory match after
compensation; a subsequent publication and reopen succeeds. Direct-source
FPC 3.2.2 `-B -Cr` focused publisher suites passed 27 cases per platform,
with two optional BDE crash-matrix skips. The external test revision is
outside the project commit. No real tenant, SQLDB DML, product build or full
suite was involved in that replacement-failure slice; these are not crash-durability or
production write/recovery guarantees. See [AW52-0042](Tickets/AW52-0042.md).

AW52-0042's external publisher test now publishes a disposable 200-row
mixed-key, four-member family in both `DBWINUS0` case modes. A test-only
corruption of its staged YG reference is refused by the actual validator;
all four original files and the complete inventory are verified before a
successful retry. The reopened published files match the checked stage and
all table rows match explicit bytes; the empty lock is checked and cleaned.
Direct-source FPC 3.2.2 `-B -Cr` focused publisher suites passed 27 cases
per platform with two optional BDE crash-matrix skips. The external test
revision is outside the project commit. No real tenant, SQLDB DML, product
build or full suite was involved; this is not an independent real-format,
crash-durability or production write/recovery guarantee. See
[AW52-0042](Tickets/AW52-0042.md).

In the preceding AW52-0042 slice, the external family-stage test built and validated all four
synthetic `.DB`/`.PX`/`.XG0`/`.YG0` members in both `DBWINUS0` case modes.
All 200 table records, their 144/56 block assignment and both complete
primary-index entries are checked against explicit bytes. Four separately
corrupted members are refused with expected diagnostics, remain unmodified
by validation and pass after restoration; the staging directory is emptied
and removed. Direct-source FPC 3.2.2 `-B -Cr` focused publisher suites
passed 27 cases per platform with two optional BDE crash-matrix skips.
Other cases published synthetic families; that slice did not. The external test
revision is outside the project commit. No real tenant, SQLDB DML, product
build or full suite was involved; this is not an independent real-format
oracle or production write/recovery guarantee. See
[AW52-0042](Tickets/AW52-0042.md).

In the preceding AW52-0042 slice, the external family-stage builder staged mixed-key XG/YG
output for 200 synthetic rows in both `DBWINUS0` case modes. Explicit full
boundary keys and three references/counts match 82/82/36-entry blocks;
case-insensitive non-ASCII input is refused before staging. The disposable
directory is emptied and removed. Direct-source FPC 3.2.2 `-B -Cr` focused
publisher suites passed 27 tests per platform with two optional BDE crash
matrix skips. Other suite cases exercise synthetic publication; this new case
does not. The changed external test file is outside the project commit and
its component directory has no visible Git repository. No real tenant, SQLDB
DML, product build or full suite was involved; this is not a real-format
oracle or a write/recovery guarantee. See [AW52-0042](Tickets/AW52-0042.md).

AW52-0042's external secondary-builder suite now checks a synthetic mixed-key
tree with 114 XG blocks, two YG leaves and a two-entry root in both `DBWINUS0`
case modes. Independent explicit byte expectations cover each XG boundary,
each leaf entry and both parent entries; 14 malformed trees are refused with
the expected diagnosis. Direct-source FPC 3.2.2 `-B -Cr` focused suites passed
25 tests without skips per platform. The user reports a manual commit of
three DBParadox files; its contents were not independently verified, and the
external test file is not included in this project's commit. No real tenant,
production code change, SQLDB DML, publication, product build or full suite
was involved. Actual multilevel behavior, `intl`, lookup and write safety
remain unproven. See [AW52-0042](Tickets/AW52-0042.md).

AW52-0042's external secondary-builder suite now checks independently specified
full mixed numeric/Alpha/autoincrement key boundaries for 200 synthetic
records across three XG blocks and three YG leaf entries in one YG block.
Both `DBWINUS0` case modes pass; six independently damaged YG variants are
rejected for the expected reasons. Direct-source FPC 3.2.2 `-B -Cr` focused
suites passed 23 tests with no skips per platform. The changed external test
file is not in a Git repository and cannot be committed with the project.
No real tenant, production code change, SQLDB DML, publication, product build
or full suite was involved. Real multiblock and multilevel behavior, `intl`,
lookup and write safety remain unproven. See [AW52-0042](Tickets/AW52-0042.md).

AW52-0042's bounded marriage probe found one XG block and one single-level
YG entry in each of 15 pairs on three authorized copies. Each YG reference,
declared count and complete first key matched its XG block on Windows and
Linux; none matched the last key. Three focused synthetic cases passed on
each platform with `-B -Cr`, covering mismatches, unsupported/truncated
layouts and encrypted synthetic blocks. The authoritative test project built
on both platforms; its registered cases ran on Windows, while Linux used the
direct console runner after private-Xvfb setup failed. Inventories and all
120 hashes were unchanged. Windows deny-write/delete read handles were held,
but provider leases and exclusion of uncooperative WSL writers were not
established; a running legacy process's open files were not checked. No
product build or full application suite was run. Real multiblock behavior,
collation, lookup and write safety remain unproven. See
[AW52-0042](Tickets/AW52-0042.md).

AW52-0042's external DBParadox tests now exercise synthetic mixed numeric,
Alpha and autoincrement keys through the low-level builder and family-stage
builder. Explicit whole-key XG/YG byte expectations cover empty, padded,
lowercase and non-ASCII values; case-insensitive non-ASCII and `intl` are
refused. These are single-record `DBWINUS0` controls, not `intl` evidence,
SQLDB DML or publication. Direct-source FPC `-B -Cr` full suites passed
173 cases with five optional fixture skips per platform. The tests are in
the authoritative external component, which is not part of this project's
Git commit. No real tenant, product build or application suite was used.
See [AW52-0042](Tickets/AW52-0042.md).

AW52-0042's extended marriage probe compared `MRG.XG1`, `XG2` and `XG4`
on the three authorized copies. Each of 120 entries uniquely matched a
row by `Numr`; all 520 numeric and Alpha components matched the complete
table bytes. The 400 Alpha comparisons were ASCII-eligible; none exercised
non-ASCII. Windows/Linux direct-source `-B -Cr` probes agreed, and all 120
copy hashes and full inventories were unchanged. Synthetic tests cover mixed
widths, refusal without partial output, ambiguous/missing/repeated keys and
invalid XG headers. The test project built using registered provider packages;
the DataModule suite passed 26 Windows cases without skips and 28 Linux cases
with one unprivileged-permission skip under private root-mapped Xvfb. No
product build, full suite or tenant write was used. This does not establish
`intl` collation, role provenance, ordering, YG fidelity or write safety.
See [AW52-0042](Tickets/AW52-0042.md).

AW52-0042's read-only `MarriageIndexRoleProbe` matched all 80 `MRG.XG0` and
`XG3` entries in three authorized copies uniquely to rows by the `Numr`
primary bytes. Each numeric first component matched its corresponding complete
four-byte table field. Direct-source range-checked Windows/Linux runs agreed;
truncated and invalid-descriptor synthetic headers were refused on both.
All 120 copy hashes and complete inventories were unchanged. The existing
comparison helper tests were not rerun. No product build, application suite
or tenant write was used. The probe holds no provider lease and is limited
to verified copies without concurrent writers; it proves neither role
provenance nor ordering, YG fidelity or write safety. See
[AW52-0042](Tickets/AW52-0042.md).

AW52-0042's read-only `SourceIndexRoleProbe` matched all 28 entries in three
authorized `sour2.XG0` copies uniquely to table rows by the four `N` primary
bytes, without using block hints. The 25 ASCII-eligible title components
match the corresponding full 80-byte table fields after ASCII uppercasing;
three non-ASCII cases are excluded. It checks a specific `ANSIINTL` layout,
not general collation, logical role, index order or YG fidelity. All 120
copy hashes and three complete inventories were unchanged.

The direct-source, range-checked probe produced identical aggregates on
Windows and WSL/Linux. The AhnWin52 test project rebuilt with registered
provider packages; the DataModule suite passed 26 Windows cases without
skips and 28 Linux cases with one unprivileged-permission skip in the
private root-mapped Xvfb namespace. Synthetic cases exercise ambiguity,
duplicate hits, missing keys, ASCII/non-ASCII and bad widths. No real tenant
write, product build or application full suite was used. The probe must run
only against verified copies without concurrent writers because it does not
hold a provider lease. See [AW52-0042](Tickets/AW52-0042.md).

AW52-0042's DataModule test suite includes an in-memory, test-only role
prototype with explicit ordered field, width and logical/primary role.
Independently specified synthetic byte arrays cover empty, padded,
space-suffixed and case-variant values, reversed order and multiple logical
fields. Missing, duplicate, inconsistent and unsupported role information,
types, widths, collation and non-ASCII bytes are refused with no partial key.
Its evidence flag is asserted, not validated, and the synthetic fold mode
does not establish Paradox semantics or enable publication.

The authoritative AhnWin52 test project rebuilt on Windows and WSL/Linux
using isolated outputs and registered provider packages. The DataModule
suite passed 25 cases without skips on Windows and 27 on Linux with one
unprivileged-permission skip in the private root-mapped Xvfb namespace.
No provider-source rebuild, real tenant, product build or application full
suite was used. See [AW52-0042](Tickets/AW52-0042.md).

AW52-0042's synthetic repeated-alpha-component fixture compares all 40 key
bytes for empty, `Bonn` and `Bonn ` values. The `DBWINUS0` case-insensitive
low-level builder folds both components; a separately specified hypothetical
folded-index/original-primary key differs for the latter two. A
case-sensitive control preserves both; repeated mappings and ambiguous
case-insensitive table-field names are refused. This synthetic contract is
not a real-format oracle. A truncated-XG-descriptor test reproduced an
`ERangeError` on Windows with `-Cr` before the external family-validator fix;
the fix checks buffer and declared-header bounds before indexing.

Direct-source provider full suites passed 171 cases with five optional
fixture skips on each platform: Windows with `-Cr`, WSL/Linux without it.
Linux range-checked publisher and secondary-builder suites additionally
passed 26 and 20 cases, with two publisher fixture skips. No real tenant,
product build or application full suite was used. Provider changes and tests
are external to the project commit; see [AW52-0042](Tickets/AW52-0042.md).

AW52-0042's external DBParadox secondary-family guard rejects case-insensitive
type-8 indexes containing an alpha primary field before building family
content. A synthetic regression covers first and last key positions and a
case-sensitive control; it failed on Windows before the guard. Existing
numeric-primary cases remain green. Direct authoritative-source FPC builds
and provider full suites passed on Windows and WSL/Linux: 169 cases, zero
errors/failures and five optional fixture skips per platform (three reader
fixtures and two BDE publisher/recovery fixtures). The publisher may already
create a lock/stage, copy before-images or perform pending recovery; direct
low-level index-builder calls are not guarded. No real tenant, product build
or application full suite was used. External provider changes are not in the
project commit. See [AW52-0042](Tickets/AW52-0042.md).

AW52-0042's three authorized disposable LOC families have an `ascii`
`Ort_` index whose case-insensitive option contrasts with the tested
case-sensitive SQL comparison. Only headers were inspected; all 120 files
and complete inventories matched their manifest before and after. The
actual DataModule adapter now explicitly refuses place rename and merge
while this key comparison is unverified. Synthetic indexless LOC tests
confirm the refusal preserves the open cursor, active transaction, all four
fixture files and inventory. Windows/WSL Linux product and test projects
built with isolated outputs; initialization passed 23/25 cases and adapter
tests 12 on each platform, without skips. No indexed lookup, full suite,
production write or complete index semantics are established. See
[AW52-0042](Tickets/AW52-0042.md).

The follow-up synthetic XG/YG test checks that the provider rejects the
`ascii` label and, with a `DBWINUS0` control, rejects repeated mapped `Ort`
fields and non-ASCII case folding. It also checks empty, case-distinct and
space-suffixed control keys. Windows/Linux test builds and DataModule suites
passed 24/26 cases without skips; a separate probe compiled directly against
the authoritative DBParadox sources passed on both platforms. The control
does not establish `ascii` lookup semantics. No real tenant, product build or
full suite was used; see [AW52-0042](Tickets/AW52-0042.md).

The physical-key follow-up compared 42 entries on three hash-verified
disposable copies on Windows/Linux: each second XG0 component exactly matched
one table primary field, and each first component matched an ASCII-folded
version of the second. The block hint agreed with the reader's row block in
only 7/20, 5/11 and 5/11 cases when decoded as the current writer's Paradox
short; its semantics are unresolved. Inventories and all 120 hashes were
unchanged. The synthetic `DBWINUS0` control folds both components, unlike
the observed sample. DataModule suites passed 24/26 cases and a source-built
provider probe passed on both platforms. No product build, full suite,
complete collation oracle or write enablement; see
[AW52-0042](Tickets/AW52-0042.md).

## Place-key lookup characterization

The DataModule's DBParadox connection queried synthetic indexless `LOC.db`
fixtures with a separate SQLDB query while `Table13` and its transaction
remained active. Exact ASCII duplicate/case counts passed, and the query
refused a non-ASCII parameter or a non-ASCII value in the compared column.
The test verifies a later ASCII query after parameter refusal, the existing
dataset position/transaction, all four file bytes and the full inventory.
Windows/WSL Linux test projects built; the DataModule suite passed 23/25
cases respectively with no skips. This does not establish `ort_` index
equivalence, production rename/merge, or a DBParadox write contract.

## Current DBParadox autoincrement DML evidence

The bounded SQLDB DML path supports one four-byte autoincrement primary key:
inserts omit the generated field, predicates may use it, and updates cannot
change it. The table-header counter seeds the staged value and remains
monotonic across deletion. Synthetic tests cover insert/update/delete,
commit/reopen, explicit-key rejection and unchanged database/index bytes after
rejected writes. This does not enable application writes, support
multiple/non-primary autoincrement fields, or prove multi-table transactions
or tenant recovery.

The full DBParadox suite reports **168 tests, 0 errors, 0 failures, 5 ignored**
on Windows and WSL/Linux. The Linux rerun explicitly configured the conformance
file because the isolated test executable is outside the source-tree search
path:

```sh
DBPARADOX_CONFORMANCE_VECTOR_FILE=/mnt/c/Projekte/Delphi/Components/Source/DBParadox/Tests/Conformance/vectors.txt \
  /tmp/dbparadox-lazbuild/bin/DBParadoxTests --all --format=plain --progress
```

The five ignored cases require optional BDE reader fixtures, a secondary-index
fixture, or BDE publisher crash templates. The tested Linux run used synthetic
component fixtures and did not touch tenant data.

AW52-0040's one-shot synthetic callback directly moves the selection cursor
while a guarded search is scanning. `First` can cause unique number 10 to
be reported ambiguous; `Next` to EOF can cause existing number 20 or name
Anton to be missed. Other tested hits/misses, injected exceptions, restored
selection and subsequent searches behaved as documented in the ticket.
The two fixture files and full inventory stayed unchanged. Authoritative
Windows and WSL/Linux GTK2 test projects rebuilt; one extended test passed
on each without skips, Linux on authenticated private Xvfb. This is an
injected synchronous callback, not evidence of an actual product callback.
No product build, full suite, real tenant or image, asynchronous dispatch or
configured switch was involved; no new product protection is implied.

AW52-0040's test-only scan prototype opens a second read-only `TSQLQuery` on
the configured selection's connection and transaction. Cross-cursor callbacks
directly moved either cursor while the other continued independently; number
and given-name hits/misses, injected scan failure, duplicate numbers and two
modules were covered. All four synthetic table files and both full tenant
inventories stayed unchanged. Windows selection suite: 53 tests, zero errors
or failures, three skips (two absent optional BDE fixtures and the
Unix-specific C-locale case). Linux GTK2 test project rebuilt, but runtime
execution was blocked because no private Xvfb was available; it is not
counted as a pass. No product build or change was made; no search result was
applied as a UI selection, shared snapshot or concurrency guarantee was tested,
and no real tenant was used.

AW52-0040 now uses a shared per-module guard for configured name and number
searches. A Windows red test reproduced a unique number falsely reported
ambiguous when an injected inner name search moved the shared cursor. After
the fix, synthetic mixed and nested name calls are refused on the same
module, while a second module remains usable. Callback errors unwind the
guard; ordinary invalid, missing and successful name searches remain covered.
The two fixture files and complete inventory stayed unchanged. Authoritative
Windows and WSL/Linux GTK2 product and test projects built; the selection
suite passed 52 cases per platform with three skips (two absent optional BDE
fixtures, plus the Unix-only C-locale case on Windows or non-C locale on
Linux). Linux used authenticated private Xvfb. No full suite, real tenant or
image, asynchronous callback or configured switch was involved. Direct
dataset access, module destruction, other callbacks and threads are not
protected by this guard.

AW52-0040 now rejects reentrant configured number searches per data module,
returning `cpnUnavailable` before touching the query. A Windows red test
reproduced the previous false ambiguity; after the fix the nested search is
refused, the outer unique hit succeeds, errors release the guard, and a
second module using the same synthetic directory remains usable. The two
fixture files and complete inventory stayed unchanged. The authoritative
Windows and WSL/Linux GTK2 product and test projects built; the selection
suite passed 52 cases per platform with three skips (two absent optional BDE
fixtures, plus the Unix-only C-locale case on Windows or non-C locale on
Linux). Linux used authenticated private Xvfb. This is not a general
reentrancy, lifetime or thread-safety guarantee; at that stage name search
was outside the guard, as was other direct dataset access.
No real tenant or image, asynchronous callback or full suite was involved.

AW52-0040's one-shot synthetic `AfterScroll` invokes a real nested configured
number search on the outer search's query. A normal search finds the unique
synthetic 10, but outer 10 / inner 10 reports ambiguous on both platforms
because the inner scan moves the cursor back over the already counted row.
Outer 20 / inner 10 finds 20; nested misses return not-found and preserve 10;
an exception after the inner hit restores 10. The test-only depth gate remains
held during the nested call and unwinds, without preventing this cursor
interference. Both fixture files and the complete inventory stay unchanged.
Windows/Linux GTK2 test projects built; the one extended test passed on each
without skips, Linux on authenticated private Xvfb. The callback was
injected, not an observed production callback; no real tenant or image,
asynchronous dispatch, product build or full suite was involved.

AW52-0040's injected scan callback invokes an inner test-wrapped search with
zero while an outer search holds its test gate. On both platforms the inner
call returns unavailable but clears the boolean gate early, allowing a new B
request. A test-only depth counter retains the outer block until completion;
it also unwinds when an exception is injected before the inner call and when
the outer callback later throws. The outer miss/error restores A, a fresh
post-operation request succeeds, and both files and the complete synthetic
inventory stay unchanged. Windows/Linux GTK2 test projects built; the one
extended test passed on each with no skips, Linux on authenticated private
Xvfb. The inner number is invalid and does not scan; no general nested-query,
queue, concurrency or product-gate guarantee follows. No real tenant or
image, product build or full suite was involved.

AW52-0040's synthetic callback captures and dispatches a new B image request
during the actual configured number scan after test-only pre-invalidation.
Without an acquisition gate the result is accepted during hit, miss and
injected exception scans, including a direct unwrapped miss; redispatch after
the scan is rejected. A test-only boolean gate refuses these captures and
allows a fresh request after every outcome. The miss and exception restore A;
the hit selects B. The two-file fixture and complete inventory stayed
unchanged. The authoritative Windows/Linux GTK2 test projects built; the one
extended test passed on each without skips, Linux on authenticated private
Xvfb. The injected synchronous callback and test helper are not a product
queue, cancellation or nested/concurrent gating contract. No real tenant or
image, product build or full suite was involved.

AW52-0040's test wrapper invalidates its synthetic result generation before
the actual configured number search. During an injected `AfterScroll`,
the old result is rejected for a hit, miss and callback exception; direct
searches still accept it at that point. A zero-number call also invalidates
without changing the selected person. Fixture bytes and complete two-file
inventory remained unchanged. The authoritative Windows and Linux GTK2 test
projects built; the extended test passed once per platform without skips,
Linux on authenticated private Xvfb. No actual asynchronous dispatch, real
tenant or image, product build or full suite was involved. The test wrapper
does not govern other calls or new requests and is not a product gate.

AW52-0040's test-only `AfterScroll` callback delivers an old synthetic image
result while the actual configured number search scans person B under
`DisableControls`. The observer's generation has not changed and accepts
the result for a hit, a miss and an injected callback exception on both
platforms; after the scan it rejects the old result. The hit selects B while
the other paths restore A. The complete two-file fixture and inventory
remained unchanged. The authoritative Windows/Linux GTK2 test projects
built and the extended single test passed on each without skips; Linux used
private authenticated Xvfb. The reentrant callback is injected, not evidence
of an actual asynchronous event or queue pump. No real tenant or image,
product build or full suite was involved; product image loading stays blocked.

AW52-0040's synthetic delayed-result test now dispatches during
`DisableControls`: after A-to-B or A-to-B-to-A, neither transition changes
the test observer's generation before `EnableControls`, so the old result
is accepted. After enabling controls the generation rejects it. A temporary
nil dataset followed by restoring the same query is detected by that
observer but not by source identity alone after restoration. The synthetic
fixture's two files and complete inventory remained unchanged. The
authoritative Windows and WSL/Linux GTK2 test projects built; the one
extended test passed without skips on each, Linux on private authenticated
Xvfb. Dispatch was synchronous and injected; no actual asynchronous
operation, real tenant or image, product build or full suite was involved.
These observations do not make a product cancellation or session gate.

AW52-0040's deterministic delayed-result test uses the actual configured
synthetic data-module selection and a test-only data-link observer. Identity
alone accepts the old A result after A-to-B, A-to-B-to-A and query close/reopen;
an observed-event generation rejects it. Both reject after query closure,
data-access closure or module destruction; the unchanged control accepts.
Fixture bytes and the complete two-file inventory remained unchanged. This is
not an asynchronous callback, complete notification contract or product
generation gate. The authoritative test projects built on Windows and
WSL/Linux GTK2; the selection suite passed 52 cases with three skips per
platform (two optional fixtures and the platform/locale-specific C-locale
case). Linux used authenticated private Xvfb. No real tenant or image,
product build or full suite was involved; image loading remains blocked.

AW52-0040's artificial JPEG end-marker probe truncates a generated 32x32
image at three scan boundaries, appends `FF D9` and compares all pixels with
the intact same-decoder reference. On both platforms the three variants
passed a last-two-byte marker check and decoded, but differed in 1,024,
1,024 and 288 of 1,024 pixels; the matching truncated controls without the
marker had the same counts, and the intact control had none. This is
synthetic evidence against that naive marker check, not a JPEG validator or
independent fidelity oracle. The test project built on both systems; the
picture suite ran nine cases with one Linux-only skip on Windows, none on
Linux. Three new isolated children reported the test-only 512 MiB Windows
job-commit or Linux `RLIMIT_AS` limit after initialization; the parent
watchdog remained active. Linux used private Xvfb/tmpfs with DAC override
capabilities dropped. No real image or tenant, product build or full suite
was involved; product image loading stays blocked.

AW52-0040's isolated synthetic JPEG comparison decodes a 32x32 reference and
compares all 1,024 RGBA pixels with a fresh decode of each candidate. On both
Windows and Linux, the intact stream matched; truncation immediately after
the scan header or after one scan byte changed all 1,024 pixels, and a
mid-scan cut changed 288. Removing one or both final EOI bytes changed none
in this one fixture. Every candidate was reported decoded. This is a
same-decoder comparison, not an independent image-fidelity oracle or proof
that other truncations are safe. The test project built on both systems;
picture suite: nine cases including six comparison children, one Linux-only
skip on Windows and none on Linux. Linux used private Xvfb/tmpfs with DAC
override capabilities dropped; children reported their existing test-only
512 MiB job-commit/`RLIMIT_AS` limits and the parent watchdog remained active.
No real image or tenant, product build or full suite was used; product image
loading remains blocked.

AW52-0040's isolated synthetic JPEG children decoded both an intact 4x3
image and a stream truncated after its valid scan header on Windows/Linux;
pixel fidelity was not tested. A 512x512 header was rejected before decoding
by arbitrary test limits. An owned-child watchdog was exercised. Windows
configured and queried a 512 MiB per-process job commit limit (about 7.4 MB
observed peak, no allocation-denial probe); Linux used a 512 MiB `RLIMIT_AS`
and verified `ENOMEM` for a 512 MiB `PROT_NONE` mapping, with peak RSS around
32,272–32,568 kB. Limits start after test-application initialization; these
different memory metrics do not prove a parser bound or hostile-input safety.
The test project built on both systems: picture suite nine cases, one
Linux-only skip on Windows, none on Linux. Linux used private Xvfb/tmpfs
with DAC override capabilities dropped. No real tenant, product build or
full suite was used; product image loading remains disabled.

AW52-0040's synthetic alias tests show that the test-only prototype opens a
hardlink to a file outside the disposable tenant and follows a symbolic
link in a root's parent path, while refusing a final-component symlink and
missing components. Windows and Linux test projects built; the picture suite
ran eight cases with one Linux-only permission skip on Windows and no skips
on Linux. On private Linux tmpfs/Xvfb, the test process dropped DAC override
and read-search capabilities; mode 000 on its own disposable directory
produced `EACCES`. Windows ACL denial was not tested. Fixture bytes and
inventories were verified after restoration. No real tenant, product build
or full suite was involved; this is not a general containment or alias policy.
The suite used `--suite=TTestAHW52PicturesFrame --format=plainnotiming`.

AW52-0040's test-only image-boundary prototype uses relative handles and
rejects tested final-component links, missing and multipart names. File
replacement yielded different old/new handle contents on Windows and Linux;
directory replacement was refused on Windows (error 5) and succeeded on
private Linux tmpfs, retaining the old directory handle. Synthetic file
bytes and complete inventories were verified after restoration. A generated
4x3 JPEG decodes; a 512x512 header, truncated data and an over-4096-byte
stream are refused before decode by arbitrary test limits. Header parsing is
itself unbounded by those dimension checks and no memory use was measured.
The authoritative test project built on both systems; the picture suite passed
five cases on each with no skips, using private Xvfb on Linux. No real tenant,
real-world JPEG, product build or full suite was involved. That slice did not
cover hardlinks, parent-path links, permissions, other reparse points,
aliasing or session lifetime; it does not enable product image loading.
The test binary was run with
`--suite=TTestAHW52PicturesFrame --format=plainnotiming`; builds used the
authoritative `FPC\AhnWin52Tests.lpi`, isolated outputs and the existing Linux
Lazarus profile described below.

AW52-0040's configured image placeholder clears and hides all 25 legacy
slots and reports that images are unavailable; it does not open image files.
Windows/Linux product and test builds passed. Picture, address and text
frame suites passed 2/2/3 tests on each platform; resize passed 11/12,
without skips. Synthetic in-memory first/last bitmaps exercise clearing,
idempotence and the existing inert tab/click handlers. Private GTK2/Openbox
96/144-DPI screenshots show the status; XTest selected the tab, and the
synthetic tenant fixture without picture files retained its inventory and
hashes. No actual JPEG decoding, real tenant, Windows-native input or full
suite was tested; builds used locally untracked legacy form resources.

AW52-0040's configured address host reads eight address fields from the
validated selection and hides the legacy panel. Synthetic tests exercise
selection changes, CP850 city text, empty/missing fields, an unsupported
field type, empty selection, invalid binding, source/module loss and six
unchanged fixture files with their three directory inventories. They do not
inject an active field-read exception or a non-UTF-8 field. Windows/Linux
product and test builds passed; selection: 51 cases with three fixture/locale
skips per platform; address frame: two; text frame: three; resize: 11/12;
data module: 22/24 with one Linux root-namespace permission skip. Private
GTK2/Openbox screenshots at 96/144 DPI show the eight synthetic values.
Screenshot cleanup hung after capture and was stopped, so its separate
temporary fixture was not compared after the run. No real tenant,
Windows-native input or full suite was tested; locally untracked legacy form
resources were used for the builds.

AW52-0040's configured Text tab reads `Kommentar` through the existing
data-module selection and suppresses the legacy memo/save path. Synthetic
inline and sidecar memos cover CP850 characters, selection changes, missing,
empty and unsupported field types, independent modules, source rebinding,
module destruction and explicit close. A deliberately damaged synthetic
sidecar causes selection opening to fail after the previous view was cleared;
it does not inject a field-access error into an active view. All 13 synthetic
files and their five directory inventories are compared after restoration.
The legacy and read-only callback paths and focused-control transition are
tested separately. CP850 remains a transitional assumption; real memo
fidelity, exact line endings, in-place rebinding, arbitrary callbacks and
cross-query snapshots are not established.

Windows and WSL/Linux product and test builds passed. Focused selection:
50 cases, three skips each (two optional BDE fixtures and a platform/locale
case); Text frame: three; Edit frame: 20; resize: 11/12; data-module
initialization: 22/24 with one Linux root-namespace permission skip. Private
GTK2/Openbox 96/144-DPI screenshots show the status and 120-line synthetic
text, with XTest Ctrl+End reaching the last line; fixture inventories and
hashes were unchanged. No Windows-native input, real tenant or full suite
was tested. Builds used locally untracked legacy form resources.

AW52-0040's configured Bearbeiten read-only host hides and disables the
other legacy controls and guards the identified save, refresh, search-reset,
grid and tab callbacks and frame show methods. Tests enter this mode with a
legacy checkbox active and check the controls, direct callback invocations,
active/inactive-tab focus and unchanged legacy behavior. Existing synthetic
selection tests cover navigation, empty data, independent modules,
source/module loss and unchanged ten-file inventories. Windows/Linux
product/test builds passed; selection had 49 cases with three skips each
(two unset optional BDE fixtures and the Unix-only/non-C locale case);
edit frame 20 each; resize 11/12; Details three each; relationships and
siblings one each; data-module initialization 22/24 with one Linux
root-namespace permission skip. Other Linux frame suites passed. Locally
untracked legacy form resources were used. Private GTK2/Openbox screenshots
at 96/144 DPI show the context and children; XTest double-click and Enter at
96 DPI navigated both ways using an intentionally cyclic synthetic fixture.
Fixture hashes were unchanged. Direct external control changes, arbitrary
queued/already-running callbacks and other tabs are not comprehensively
gated. No physical or Windows-native input, real tenant or full suite was
tested; this is not a general write or switch guarantee.

AW52-0040's read-only Bearbeiten person context uses the existing configured
selection, with a data-module source/dataset identity check. Synthetic
tests cover number/name search and child navigation, CP850 text, empty data,
missing/empty/unsupported field types and encodings, independent modules,
source rebinding and module destruction. Ten synthetic table files and
directory inventories remained unchanged. Windows and WSL/Linux GTK2
product/test builds passed; selection had 49 cases with three skips each
(two unset optional BDE fixtures and the Unix-only/non-C locale case);
edit frame 19 each; resize 11/12; Details three each; relationships and
siblings one each; data-module initialization 22/24 with one Linux
root-namespace permission skip. Other Linux frame suites passed. Locally
untracked legacy form resources were used. GTK2/Openbox screenshots at
96/144 DPI show the context; at 96 DPI XTest double-click and Enter updated
it in both directions using an intentionally cyclic synthetic fixture.
Fixture inventories and hashes were unchanged. No physical input, Windows
native input, real tenant or full suite was tested; remaining legacy controls
do not establish a safe editing workflow.

AW52-0040's child-navigation integration test exercises double-click and
Enter handlers, header/empty and refresh-stale clicks, changed grid text,
modified Enter, empty selection, filtered and duplicate targets, a scroll
failure, source/module loss, independent modules and synchronized views.
All ten synthetic table files and inventories were checked after restoring a
temporary replacement. Windows and WSL/Linux GTK2 product/test builds passed.
Selection passed 48 cases with three skips each (two optional BDE fixtures
and the Unix-only/non-C locale case); edit frame 19 each; resize 11/12;
Details three each; relationships and siblings one each; data-module
initialization 22/24 with one Linux root-namespace permission skip. Other
Linux frame suites passed. Locally untracked legacy resources were used.
Private GTK2/Openbox screenshots at 96/144 DPI show the children grid; at
96 DPI XTest double-click and Enter changed its rows in both directions
using a deliberately cyclic synthetic fixture. Fixture hashes and inventory
were unchanged. This is not physical or Windows native input. The separate
queries are not a common filesystem snapshot. No real tenant or full suite
was tested.

AW52-0040's configured children grid uses a separate read-only data-module
query and preserves the person selection. Five synthetic families exercise
both parent fields, CP850 names, missing/invalid field types, self and
negative references, duplicate child/current numbers, empty data, selection
changes, query failure, source/module loss, separate modules and unchanged
ten table files and inventories. The existing popup and legacy double-click
were disabled in that list-only slice; other legacy edit controls are unchanged.

Windows and WSL/Linux GTK2 product/test builds passed. Selection passed
48 cases with three skips each (two unset optional BDE fixtures and the
Unix-only/non-C locale case); edit frame 19 each; resize 11/12; relationships
and siblings frames one each; data-module initialization 22/24 with one
Linux root-namespace permission skip. Other Linux frame suites passed.
Private GTK2/Openbox screenshots at 96/144 DPI show three synthetic children;
fixture inventory and hashes were unchanged. No real tenant, Windows product
screenshot, child activation or full suite was tested; locally untracked
legacy form resources were used. The query runs on the UI thread and is not
a common filesystem snapshot with the selected person.

AW52-0040's partner-navigation integration test exercises mouse and keyboard
handlers with synthetic families, including header/empty and refresh-stale
clicks, changed grid text, invalid and ambiguous rows, missing or duplicate
lookup targets, an injected scroll failure, source/module loss, empty data,
independent modules and Details/sibling/list synchronization. Eight table
files and their inventories were checked after restoring the temporary
replacement. Private GTK2/Openbox screenshots at 96/144 DPI show the list;
at 96 DPI XTest double-click and Enter selected a partner and returned to the
original person. Fixture hashes and inventory were unchanged. This is not
physical input, Windows native input, a real tenant or a full suite; the
queries remain synchronous and do not form a common filesystem snapshot.

The Windows and WSL/Linux GTK2 product/test projects built. Selection
passed 47 cases with three skips each (two unset optional BDE fixtures and
the Unix-only/non-C locale case), resize 11/12, Details frame three,
relationships/siblings frames one each, and data-module initialization
22/24 with one Linux root-namespace permission skip. Other Linux frame suites
passed. Locally untracked legacy form resources were used.

AW52-0040's configured partnership list uses separate read-only person and
MRG queries while preserving the selection cursor. Synthetic tests cover
multiple relationships, CP850 partner names, missing fields, invalid, missing
and duplicate references, duplicate current persons, empty data, selection
changes, source/module loss, query failure, independent modules and eight
unchanged table files and inventories. The viewport-column regression and
private GTK2/Openbox screenshots at 96/144 DPI cover the readable layout;
both screenshots show two resolved partners and one ambiguous partner.
The screenshot fixture's inventory and hashes were unchanged. There was no
native partner-navigation, Windows product screenshot, real tenant or full
suite test. Query scans run on the UI thread and do not form a common
filesystem snapshot.

Windows and WSL/Linux GTK2 product/test builds passed. The selection suite
reported 47 cases and three skips per platform: two unset optional BDE
fixtures and the Unix-only/non-C locale case. Resize passed 11/12,
selection/details frames three each, relationships/siblings frames one each,
and data-module initialization 22/24 with one Linux root-namespace permission
skip. Other Linux frame suites passed. Locally untracked legacy form resources
were used.

AW52-0040's configured sibling-navigation test invokes mouse and keyboard
handlers against five synthetic tenants. It checks valid activation,
header/empty space, refresh-invalidated clicks, modified grid text, an empty
list, a filtered-out target, a duplicate target across two disposable file
views, source and module loss, an injected scroll exception, Details/list
synchronization and an independent module. It checks the original ten table
files and their directory inventories after restoration. Product and test
projects built on Windows and WSL/Linux GTK2. Selection: 46 cases, three
skips per platform (two unset optional BDE fixtures and a locale-specific
case); resize: 10/11; selection/details frames: 3 each; sibling frame: 1;
data-module initialization: 22/24 with one Linux root-namespace permission
skip. Other Linux frame suites passed. Private GTK2/Openbox screenshots at
96/144 DPI show readable sibling rows; at 96 DPI XTest double-click and
Enter changed the displayed rows as expected. The screenshot fixture's
inventory and hashes remained unchanged. This is not physical input, a
Windows native-input test, a real tenant or a full suite; locally untracked
legacy form resources were used. The lookup and list scan run on the UI
thread and do not form a common snapshot.

AW52-0040's configured sibling list uses a separate read-only data-module
query, preserving the selection cursor. Five synthetic tenants test shared
father, mother and both, CP850 names, missing/invalid fields, negative/self
and missing/duplicate parents, duplicate sibling and current numbers, empty
data, source rebinding, module destruction, query failure, query cleanup and
unchanged bytes and inventories. The Windows and WSL/Linux GTK2 product/test
builds passed. Selection reported 46 cases and three skips per platform:
two unset optional BDE fixtures and a locale-specific case. Resize passed
10/11, selection/details frames 3 each, sibling frame 1 each and data-module
initialization 22/24 with one Linux root-namespace permission skip. The
other Linux frame suites passed. Private GTK2/Openbox screenshots at 96/144
DPI show three synthetic rows and the now-visible title/status; window
geometry and fixture hashes/inventory remained unchanged. A pre-fix GTK
regression showed zero-height labels, and one 144-DPI display startup needed
a fresh retry. Screenshots do not test physical input or row activation. No
real tenant, Windows product screenshot or full suite was tested; locally
untracked legacy form resources were used. The query and number-count map
run on the UI thread and do not establish a cross-query snapshot.

AW52-0040's parent-identity display uses a separate read-only data-module
query without moving the selection cursor. The five-fixture integration test
checks both parents, a CP850-accented name, null/zero, absent and invalid
fields, negative/self and missing/duplicate references, source rebinding,
module destruction, query-open failure, temporary-query cleanup and unchanged
file bytes and inventories. Both parent values are cleared on query failure.
Windows and WSL/Linux GTK2 product/test builds passed. The selection suite
reported 45 cases with three skips per platform (two unset optional BDE
fixtures and a locale-specific case); resize passed 10/11, selection and
details frames 3 each and data-module initialization 22/24 with one Linux
root-namespace permission skip. The other Linux frame suites passed.
Private GTK2/Openbox screenshots at 96/144 DPI show readable parent lines
and stable geometry with unchanged synthetic-fixture hashes and inventory;
the screenshot fixture has no parent fields, so it does not demonstrate
resolved names. No real tenant, native navigation, Windows product screenshot
or full suite was tested; locally untracked legacy form resources were used.
The separate query is linear on the UI thread and may see a different file
view after external changes; it is not a cross-query snapshot.

AW52-0040's read-only parent-navigation integration test uses five synthetic
tenant fixtures and exercises father/mother navigation, null/zero, missing
field, invalid field type, negative and self references, missing and duplicate
target numbers, an empty table, source rebinding/loss, independent modules,
injected scan failure, Details synchronization and the visible layout. It
compares the ten fixture files and directory inventories after use. Parent
navigation uses the existing unique-number scan and is not an edit or switch.
Windows and WSL/Linux product/test builds passed. The selection suite reported
45 cases with three skips per platform (two unset optional fixtures and a
locale-specific case). Resize passed 10 Windows/11 Linux, selection and
details frames 3 each, and data-module initialization 22 Windows/24 Linux
with one Linux root-namespace permission skip. Other Linux frame suites also
passed. Private GTK2/Openbox product screenshots at 96/144 DPI show the
parent buttons and Details; geometry was stable and the synthetic fixture's
inventory and hashes unchanged. The screenshots do not exercise native
parent navigation. No real tenant, Windows product screenshot or full suite
was tested; builds used locally untracked legacy form resources.

AW52-0040's configured selection supports read-only surname/given-name
prefixes and cyclic next-match navigation. The synthetic selection test covers
empty initial edits, combined and individual prefixes, UTF-8 lowercase and a
decoded CP850 umlaut, multiple matches, wrap, invalid input, empty datasets,
no match, source loss/rebinding, a scroll exception and Details synchronization.
It compares all six fixture files and their directory inventories after use.
Search is a linear UI-thread scan in query order, not a collation guarantee.
Windows and WSL/Linux product/test builds passed. The selection suite reported
44 cases with three skips per platform (two unset optional fixtures and a
locale-specific case). Resize passed 10 Windows/11 Linux, selection and
details frames 3 each, and data-module initialization 22 Windows/24 Linux
with one Linux root-namespace permission skip. Other Linux frame suites also
passed. Private GTK2/Openbox screenshots at 96/144 DPI show readable, initially
empty inputs and the synthetic selection; four-second geometry samples were
stable and fixture hashes/inventory unchanged. This was not a native input
search, Windows product screenshot, real tenant or full-suite run. Locally
untracked legacy form resources were used in the builds.

AW52-0040's GTK2 menu-realization fix passed Windows and WSL/Linux product
and test builds. Focused resize tests passed 10 on Windows and 11 on GTK2,
including invalid work areas and the GTK2/Openbox run. Nine frame suites,
44 selection cases (three skips per platform), and 22 Windows / 24 Linux data-module cases
(one Linux permission skip) passed. Private GTK2/Openbox product captures
with synthetic data at 96/144 DPI on 1600×1200 and 2400×1600 displays
showed an open menu, selection and Details; scrolling was checked on the
small 144-DPI display. Fixture hashes and inventory were unchanged.

To check idle native geometry on an already started, settled test window on
a **private** X11 display, run
`bash AhnWin52Tests/gtk2-main-geometry-smoke.sh <window-id>` with `xev` and
`timeout` available. The four-second event check
failed against the previous product (1510 configure events) and passed for
all four tested display/DPI combinations (zero events); the small-display
check was repeated after opening and dismissing the menu. Do not interact with
the window during the measurement. Other window managers, mixed-DPI moves,
the full suite and a Windows product screenshot were not tested.

AW52-0040's startup screen fit was built for Windows and WSL/Linux with
isolated outputs. Eight resize cases passed on Windows and GTK2 with private
Openbox; the prior focused run also covered nine frame suites, 44 selection
cases (three skips per platform) and 22 Windows / 24 Linux data-module cases
(one Linux permission skip in a root-mapped namespace). Windows exercised a
simulated work area, not a product screenshot or actual small display.

Private GTK2/Openbox screenshots at 96/144 DPI used a synthetic tenant and
1600×1200 and 2400×1600 displays. At 144 DPI and 1600×1200, the decorated
outer bounds were exactly 1600×1200; XTest scrolled horizontally and
vertically, returned to the tabs and opened the selected person's Details.
Fixture inventories and hashes were unchanged. Other window managers,
mixed-DPI moves, real tenants and the full suite remain untested. At larger
display sizes native client height repeatedly alternated at both DPI values;
an isolated build of previous commit `379f518f` reproduced this pre-existing
GTK/Openbox behavior. The subsequent bounded correction is described above.

The AW52-0040 read-only selection grid now follows its visible frame on
shrink and regrow without changing the selected person or grid font in a
synthetic integration test. Windows and WSL/Linux product/test builds and
the 44-case selection suite passed; three cases were skipped per platform.
Five resize and three selection/details frame cases passed on each platform;
Linux also ran the other frame suites and 24 data-module cases with one
root-namespace permission skip. Product screenshots used synthetic data on
Windows at 144 DPI and private GTK2 at 96/144 DPI, with unchanged fixture
inventories and hashes. At that earlier checkpoint the GTK2 144-DPI product
window exceeded the 1600×1200 display. The frame test did not cover
main-window resizing; see the later startup-fit evidence above.

AW52-0040's DPI correction was built with the authoritative Windows and
WSL/Linux product and test projects. Focused suites pass: five resize cases,
all nine frame suites, 44 selection cases (three skips per platform), and
22 Windows / 24 Linux data-module cases (one Linux permission skip). Linux
used authenticated private Xvfb and a root-mapped namespace. Windows at
144 DPI and isolated Linux GTK2 at 96/144 DPI were visually checked with
synthetic data; fixture inventories and hashes were unchanged. The captures
show Auswahl, Bearbeiten and Details only; the remaining frames were not
visually inspected. At that checkpoint, a 1600×1200 GTK2 display at 144 DPI
was smaller than the uncapped window. See the later startup-fit evidence above
and AW52-0040 for the discarded cap experiment and remaining limitations.

AW52-0040's configured Auswahl now searches exact positive decimal person
numbers through its existing read-only data-module query. Synthetic tests
cover unique and current matches, miss, duplicate, invalid/oversized input,
empty data, injected scroll failure and restored selection, independent
modules, rebound/lost sources, destruction order and Details synchronization.
The six fixture files and their directory inventories remain unchanged.
Search scans the query linearly on the UI thread; restoration is conditional
on the original dataset and bookmark remaining usable.

The authoritative Windows and WSL/Linux GTK2 product/test projects built
with isolated outputs. Selection: 44 cases, three skips per platform;
selection and details frame suites: three cases each; data-module
initialization: 22 Windows and 24 Linux cases, one Linux skip. Two selection
fixtures were unset, the C-locale case is Unix-only on Windows and Linux used
a non-C locale. Linux's permission case needs an unprivileged user; its
authenticated private Xvfb namespace was root-mapped. A Windows GUI smoke
sent text and an Enter key message to the configured search edit and observed
the second synthetic person in Details; both fixture files and inventory were
unchanged. It did not exercise physical keyboard or mouse input. No Linux
product GUI smoke, real tenant or full suite was tested. Builds used locally
present untracked legacy form resources, not a verified clean checkout.

AW52-0040's configured Details tab now follows the current Auswahl data
source in a read-only memo. The original editable detail controls are hidden
in this path; the religion exit handler in the original frame writes to
`Table1`, so this does not certify the other legacy commands or tabs. Synthetic
tests cover record navigation, two separate modules, empty/missing fields,
supported and unsupported text codepages, refused editable inputs, source loss
and reattachment, and both destruction orders. File bytes and inventories
were unchanged; source rebinding in a test is not a configured switch.

The authoritative Windows and WSL/Linux GTK2 product/test projects built with
isolated outputs. Selection: 43 cases, three skips on each platform; selection
and details frame suites: three cases each; data-module initialization:
22 Windows cases and 24 Linux cases, one Linux skip. Two selection fixtures
were unset, the C-locale case is Unix-only on Windows and Linux used a non-C
locale. Linux's permission case needs an unprivileged user; the authenticated
private Xvfb namespace was root-mapped. A Windows GUI smoke sent a key message
to the configured application's tab control and inspected the initial
synthetic person in its Details memo. The two fixture files and inventory were
unchanged; the owned process was terminated after inspection. It did not
exercise person selection through the native grid. No real tenant, Linux
product GUI smoke or full suite was tested.

In the preceding AW52-0040 slice, the configured main-window Auswahl grid
was connected to a read-only person query owned by the configured data module.
The authoritative product and test
projects built on Windows and WSL/Linux GTK2 with isolated outputs. The
focused selection suite passed 43 cases with three skips on each platform;
the frame suite passed three cases each; data-module initialization passed
22 Windows cases and 24 Linux cases with one skip. The selection skips are
two unset optional BDE fixtures and the Unix-only C-locale case on Windows /
non-C locale on Linux. Linux's permission case needs an unprivileged user and
was skipped in the authenticated root-mapped private Xvfb namespace.

Tests use synthetic SQLDB data and streamed main forms: two distinct
tenants, navigation, an `intl850` name, empty and missing-field fixtures,
source lifetime, read-only properties, hidden fields, unchanged file bytes
and inventories. A Windows configured-start smoke used isolated paths and a
synthetic tenant; the main window appeared without warning and fixture hashes
and inventory remained unchanged. It did not inspect painted grid cells or
exercise mouse/keyboard navigation; Linux product GUI startup, real tenants
and the full suite were not tested. At that checkpoint, no other-tab
synchronization, configured switch or writing was established.

AW52-0040's separate configured candidate now tests required AWD/MRG query
opens before return, rejecting malformed synthetic candidates while retaining
the previous module. The authoritative Windows/Linux product and test
projects built; the focused data-module suite passed 22 Windows cases without
skips and 24 Linux cases with one skip. Linux used authenticated private
Xvfb in a root-mapped namespace; the unprivileged permission test was skipped.
No configured GUI switch, real tenant or full suite was tested.

The configured-startup candidate slice in AW52-0040 built on Windows using the
authoritative test and product projects with isolated outputs. The data-module
suite passed 21 tests, 0 errors/failures/skips. It checks candidate cleanup,
old-module retention and distinct synthetic tenant reads, not configured GUI
switching. Linux, product GUI startup and full suites were not run.

## Storage baseline and test scope

The user's initial functional reference is ordinary BDE/Paradox capability,
with modest improvements where useful. BDE itself and BDE comparisons are not
required test dependencies. Do not impose tenant-wide transactions, custom
operation journals, exhaustive crash matrices or power-loss recovery as
generic DBParadox acceptance gates. Existing experiments remain historical
evidence, not a product protocol.

For each enabled workflow test the provider capabilities it actually uses,
normal successful commit/reopen, supported indexes and memos, cancellation
and handled errors on disposable fixtures. Record any possible partial state;
do not report a failed operation as successful or claim untested recovery.
Retain the requested explicit restore confirmation and verified pre-restore
backup. None of this decision enables a currently unsupported write.

## Product and test entry points

- Product project: `..\..\..\FPC\AHNWIN52.lpi`; program entry:
  `..\..\..\FPC\AHNWIN52.lpr`.
- FPCUnit project and existing guidance:
  `..\..\AhnWin52Tests\README.md`.
- The existing external UI automation is Windows-specific and tightly guarded;
  it is not a cross-platform product test framework.
- Confirm actual executable paths, Lazarus/FPC versions, packages, DBParadox
  component path and required widgetsets before recording reproducible commands.
  Do not copy stale machine-specific paths from unrelated README files into
  portable build instructions.
- The inspected Windows baseline and dependency caveats are recorded in
  [Evidence-Matrix](Evidence-Matrix.md); treat it as a bounded run, not a
  guarantee that the current environment or output artifacts remain unchanged.

## Platform matrix

| Platform | Required outcome | Environment status |
|---|---|---|
| Windows | Fresh product build, FPCUnit, disposable Paradox integration where available, installation write-denial and tenant workflows | Lazarus 4.8 / FPC 3.2.2 x86_64-win64. The latest full suite before the tenant-session contract changes passed 928 tests, 0 errors/failures, 1 ignored (optional synthetic Paradox fixture). After the latest configured-session teardown change, product and test projects rebuilt and the full `TTestAHW52ReadOnlyPersonSearch` suite passed 66 tests, 0 errors/failures, 4 fixture/locale skips. That run includes same-form A→B→A read-only view rebinding and session-reference release on source removal. The empty-start preview and its native picker were exercised with a synthetic tenant. Complete provider and installation/tenant workflows remain separate gates. |
| Linux | Fresh product build, FPCUnit, compatible driver integration and representative tenant workflows | WSL Ubuntu 26.04, Lazarus 4.8 / FPC 3.2.2, GTK2. The latest full suite before the tenant-session contract changes passed 934 tests, 0 errors/failures, 4 ignored (optional synthetic Paradox fixture and three private test-only Secret Service/D-Bus cases). After the latest configured-session teardown change, product and test projects rebuilt and the full `TTestAHW52ReadOnlyPersonSearch` suite passed 66 tests, 0 errors/failures, 4 fixture/locale skips. That run includes same-form A→B→A read-only view rebinding and session-reference release on source removal. The former five PDF-export skips are now exercised by the portable fpPDF routes. The isolated Lazarus profile includes DBParadox, CmpSQLTable and HtmlViewer links. Tests ran in authenticated Xvfb with private user, mount, network and PID namespaces and private `/tmp`; complete provider conformance remains unverified. |

For AW52-0032, the focused read-only preview suite ran 30 cases with no
errors or failures and three ignored cases on each platform. The Windows
product and test projects and a Linux product build also passed. Linux used
hash-matching copies of the product project files, the current source tree
and native temporary output after a Windows-mount build stalled. These are
bounded synthetic checks, not a new complete-suite or release result; see
[AW52-0032](Tickets/AW52-0032.md) for the skipped cases and limitations.

For AW52-0033, the preview suite ran 31 cases with zero errors/failures and
three ignored on Windows and Linux GTK2; the legacy siblings-frame streaming
test also passed on each platform (Linux reused an earlier runner). Windows
product/test builds and a Linux product build passed. Only synthetic
snapshot behavior is covered, not full Delphi sibling semantics or a new
complete-suite result; see [AW52-0033](Tickets/AW52-0033.md).

For AW52-0039, the preview suite ran 33 cases with zero errors/failures and
three ignored on each platform; Windows product/test and Linux product builds
passed. Synthetic cases cover existing journals and coordinated writer
locks for the three direct table reads and preserve a prior tenant on rejected
switches. The provider-style checks are per-table and can miss a lock or
journal created and removed entirely during a read; they do not prove an
atomic snapshot or replace the blocked provider/recovery gates. See
[AW52-0039](Tickets/AW52-0039.md) for precise coverage and skips.

The current AW52-0040 slice routes the separate preview's tenant candidate
preparation and tab snapshot through `TGenealogyDataModule`; the legacy direct
reader helpers remain in source but are no longer called by the form. The
focused selection suite passed 35 Windows and Linux GTK2 tests, with 0 errors,
0 failures and 3 ignored on each platform. The DataModule initialization suite
passed 13 Windows and 15 Linux tests. A synthetic `intl850` person name
verifies CP850 mapping through the actual SQLDB-to-snapshot path. The current
full FPCUnit runs passed 767 Windows tests (14 ignored) and 772 Linux GTK2
tests (26 ignored), with zero errors and failures. The authoritative Windows
and Linux product and test projects rebuilt from the current source. These
tests are synthetic and do not close the configured legacy application
lifecycle, protected-row, path or write/recovery gates.

The current DBParadox component suite passed on Windows and Linux with 151
tests, 0 errors, 0 failures and 5 ignored on each. A fresh focused run of
the actual data-module integration suite passed 13 tests on Windows and 15 on
Linux. Its synthetic tables cover encrypted reads, an encrypted CP850 memo
sidecar read through the data module, persistent autoincrement fields,
CP437/CP850/CP1252 text decoding, and the complete LOC `Table13` path
with the distinguishing `ascii`/header-850 CP437 sentinel; the LOC regression
checks both Unicode and UTF-8 field values through persistent `Table13`
fields and a dynamic `Query1` projection. That synthetic query does not
reproduce the extra U+00C2 from an earlier Linux probe. Linux additionally
verifies ambiguous case-sensitive names and readable access to a non-writable tenant.
The provider and product must not depend on pxlib. BDE fixtures are not a
project gate.

The focused marriage data-module adapter and transaction-contract suites also
passed 6 and 8 tests on each platform. A data-module regression verifies
that a read-only table or provider rejects marriage transaction start or
reuse without changing an existing transaction. These SQLite and synthetic
tests do not establish DBParadox marriage-write or recovery support.

Separately, a session-local read-only probe opened persistent `Table38` and
loaded non-null `sour2.Publ`/`Bem` memo fields through `AsUnicodeString` on
the three authorized disposable copies on Windows and WSL/Linux. Only
aggregate row and string-length counts were emitted. All 120 family hashes
and 40-file inventories remained unchanged, with no new locks, journals or
sidecars. This confirms access and non-mutation, not memo-content correctness
or sidecar fidelity; independent expected values remain unavailable. The synthetic memo regression uses the
provider's writer and cipher and is not an independent protected-format
oracle.

The Linux `ReadOnlyTenantDirectoryCanBeReadWithoutSidecars` test runs as UID
1000 on WSL's Linux filesystem, denies writes to a synthetic tenant directory
and table, reads the table through the native read-only data module, and
verifies no lock sidecars or table changes.
`ReadOnlyInstallDirectoryDoesNotReceiveCaptionConfiguration` also passes in
the Linux close/configuration suite (9 tests), verifying the caption is
written to a separate writable directory while the current working directory
is non-writable. Both permission tests are skipped when run as root.
Windows arbitrary-CWD and spaced/Unicode path cases pass in the full suite;
a Windows installation-write-denial/full-application lifecycle run remains
outstanding.

The updated `TTestAHW52PasswordDialog` suite previously passed on Windows and in an
isolated Linux GTK2 runner: 10 tests, 0 errors, 0 failures, 0 ignored on each.
It uses only synthetic passwords. Product builds also passed on both platforms;
these results do not establish protected-table support or a full Linux suite.

The isolated `TTestAHW52MainFormClose` suite passed eight tests on Windows
and nine on Linux after the caption moved to user-owned `par2.cfg` and unowned CWD
cleanup was removed. It covers preservation of a synthetic `par.cfg`, an
unavailable configuration directory, and matching unowned CWD files after
confirmed and cancelled close. The file-preservation test fails when the
legacy deletion callbacks are restored in an isolated baseline.
Separate resolver probes verified Windows returns a user AppData directory
and Linux writes the expected 51-byte `par2.cfg` beneath an isolated
`XDG_CONFIG_HOME`. The isolated suite runner imported only
`consoletestrunner` and `tst_AHW52_MainFormCloseTests`, with FPC 3.2.2
searching `AhnWin52` and `AhnWin52Tests`; it ran with
`--suite=TTestAHW52MainFormClose --format=plainnotiming`.

The latest focused close-sequence run added injected save and backup failures:
Windows passed 10 tests and WSL/Linux passed 11, with zero errors, failures or
ignored cases, using the same isolated FPC 3.2.2 runner and selector. These
recording-action tests cover control flow only, not real form teardown or
tenant switching; the full project suites and product builds were not rerun
for this test/documentation slice. See [AW52-0040](Tickets/AW52-0040.md).

The selection suite was subsequently rebuilt against the current DBParadox
source and run on Windows and WSL/Linux GTK2: 36 tests, zero errors/failures,
three ignored per platform. Two ignored cases need optional BDE-created
fixtures; the third is the Unix C-locale case (not applicable on Windows,
non-C locale on Linux). The new synthetic test rejects reuse of the active
DataModule as its own candidate, checks it remains readable, and checks that
a later different candidate releases the old module. This is not a configured
UI switch test; product builds and full suites were not rerun for this guard.

`TTestAHW52Unit18ExportSourceLifetime` passed three tests on Windows and
WSL/Linux with FPC 3.2.2, zero errors/failures/skips, using an isolated
`consoletestrunner` and the `AhnWin52` and `AhnWin52Tests` source paths. It
checks adapter-first and dataset-first teardown and dataset destruction
between export steps. The suite is also registered in `AhnWin52Tests.lpr`.
It does not test concurrent destruction, staged-file publication or the
configured UI; full suites and product builds were not rerun for this slice.

For the Unit21 binding guard, `FPC\AhnWin52Tests.lpi` was rebuilt with
Lazarus 4.8/FPC 3.2.2 and isolated `-FU`/`-FE` outputs on Windows and
WSL/Linux GTK2. Run the resulting `AhnWin52Tests` with
`--suite=TTestAHW52Unit21FokoPreview --format=plain` and
`--suite=TTestAHW52FokoRowDeletion --format=plain`: respectively five and
one tests passed on each platform, without errors, failures or skips. Linux
used a session-local `libsqlite3.so` link to the installed runtime.
The tests include the locally present streamed `Unit21.lfm`, which is
untracked, and synthetic module/source mismatches; they do not exercise the
confirmation dialog, real tenant writes, full lifecycle or switching.
The project test executable was rebuilt, but full suites and product builds
were not run for this slice. See [AW52-0040](Tickets/AW52-0040.md).

The subsequent Unit21 lifecycle slice rebuilt `FPC\AhnWin52Tests.lpi` and
`FPC\AHNWIN52.lpi` on Windows and WSL/Linux GTK2 using isolated outputs.
FPCUnit selectors `TTestAHW52Unit21FokoPreview`,
`TTestAHW52FokoDbfReportDataSet` and `TTestAHW52FokoRowDeletion` passed
8, 5 and 1 tests respectively on each platform, without errors, failures or
skips. Tests cover synthetic DBF snapshot ownership, nested previews,
failure/retry and destruction/recreation of the streamed form. The product
build did not compile `Unit21`; the test project compiled it. The tests use
the locally present, untracked `Unit21.lfm` and do not test concurrent
teardown, the modal confirmation dialog, actual switching or rollback. Full
suites were not run. See [AW52-0040](Tickets/AW52-0040.md).

The next Unit21 handler-gate slice rebuilt `FPC\AhnWin52Tests.lpi` with
isolated outputs on Windows and WSL/Linux GTK2. Selectors
`TTestAHW52Unit21FokoPreview`, `TTestAHW52FokoDbfReportDataSet` and
`TTestAHW52FokoRowDeletion` passed 11, 5 and 1 tests respectively per
platform, without errors, failures or skips. Confirmation is simulated via
an override; no real modal dialog, grid edit, threaded teardown, real tenant
mutation or configured switch was tested. The tests use the locally present,
untracked `Unit21.lfm`. No full suite or product build was run for this slice.
See [AW52-0040](Tickets/AW52-0040.md).

The Unit21 grid-observation slice rebuilt `FPC\AhnWin52Tests.lpi` with
isolated outputs on Windows and WSL/Linux GTK2. Selectors
`TTestAHW52Unit21FokoPreview`, `TTestAHW52FokoDbfReportDataSet` and
`TTestAHW52FokoRowDeletion` passed 14, 5 and 1 tests respectively per
platform, without errors, failures or skips. An in-memory SQLite table and
off-screen grid test browse/edit/insert, cached changes and pending editor
text, with counters checking that observation does not post or cancel.
Test setup itself posts/cancels only synthetic in-memory data. The locally
present `Unit21.lfm` is untracked. No full suite, product build, actual
tenant switch, grid freeze or rollback was tested. The observation cannot
prove that teardown is safe. See [AW52-0040](Tickets/AW52-0040.md).

The subsequent Unit21 focus slice rebuilt `FPC\AhnWin52Tests.lpi` with
isolated outputs on Windows and WSL/Linux GTK2. Selectors
`TTestAHW52Unit21FokoPreview`, `TTestAHW52FokoDbfReportDataSet` and
`TTestAHW52FokoRowDeletion` passed 16, 5 and 1 tests per platform, without
errors, failures or skips. Synthetic off-screen tests cover LCL
`ActiveControl` loss/restoration, an injected enabled-change exception and a
queued callback editing an in-memory dataset despite a disabled grid. This
does not test real keyboard messages, operating-system focus, a real tenant,
or a configured switch/rollback. The local `Unit21.lfm` is untracked; full
suites and product builds were not run. See [AW52-0040](Tickets/AW52-0040.md).

The subsequent synthetic posted-input/exit slice rebuilt
`FPC\AhnWin52Tests.lpi` with isolated outputs on Windows and WSL/Linux GTK2.
The same three selectors passed 18, 5 and 1 tests respectively on each
platform, without errors, failures or skips. The off-screen tests use an
in-memory SQLite dataset and verify widgetset-reported focus. A posted F2
reaches `KeyDown` on Windows while the grid is disabled; GTK2 receives the
LCL message but does not invoke `KeyDown` even in the enabled baseline.
`OnExit` on disabling differs between the two runs; a synthetic failing exit
callback leaves an edit after focus is restored. The test cancels that edit.
No native GTK key event, physical keyboard, real tenant, configured switch,
full suite or product build was tested. `Unit21.lfm` remains locally
untracked. See [AW52-0040](Tickets/AW52-0040.md).

The next Unit21 slice rebuilt the authoritative test project on Windows and
WSL/Linux GTK2. The Unit21 selector reported 21 cases, zero failures/errors
and one platform-specific skip on each platform; the DBF and deletion-service
selectors passed 5 and 1 tests. On Linux the opt-in GTK test used XTest in an
authenticated, TCP-disabled Xvfb inside private user/mount/network namespaces;
the temporary X server and tools were not installed system-wide. Without opt-in,
the native GTK case and Windows-only case are both skipped. Run the native
probe **only on an isolated test display**, for example with `xvfb-run -a` and
`AHW52_NATIVE_GTK_TEST=1`; it changes X focus and injects keyboard events.
It requires XTest and `libXtst.so.6`, loaded only when the test is enabled.

Windows' posted Insert starts a synthetic insert even after disabling the
grid; GTK2's native XTest Down/Insert navigate and insert on an enabled grid.
Pending editor text is transferred to the field on Windows but remains in the
GTK2 editor during disable/restoration, with and without an injected exception.
The dataset stays in edit mode and the test explicitly cancels synthetic
changes. Native queued GTK input across disable, actual tenants, full suites
and product builds were not tested. See [AW52-0040](Tickets/AW52-0040.md).

The following Unit21 slice rebuilt the test project on Windows and WSL/Linux:
23 cases per platform, no failures or errors, two opposite-platform skips;
the DBF and deletion-service selectors passed 5 and 1 cases without skips.
The GTK2 suite ran twice on authenticated private Xvfb with opt-in XTest. It
confirms a native key is pending for the grid by removing and reinserting the
Xlib event; after focus changes the key reaches another synthetic edit
control, bypassing a test-only grid gate. Disabling instead caused neither
control to receive that key in this run. The same test-only gate blocks a
grid key on Windows and GTK2 but does not stop an independent queued
in-memory dataset callback. Reinserted events can have changed queue order;
no claim is made for all native events or production callbacks. Full suites,
product builds and real tenant operations were not run; `Unit21.lfm` remains
untracked. See [AW52-0040](Tickets/AW52-0040.md).

The current report-lifetime slice rebuilt `FPC\AhnWin52Tests.lpi` with
isolated outputs on Windows and WSL/Linux GTK2 using Lazarus 4.8/FPC 3.2.2.
`--suite=TTestAHW52Unit23FokoReport --format=plain` ran 19 cases on each
platform, zero errors/failures; Linux skipped two Windows-only form/factory
tests. The new synthetic dataset-first regression failed before the fix and
now checks a clear exception on later preparation and preservation of the
already prepared page count; the report-first case checks the borrowed
dataset remains usable. Unit21 ran 23 cases with two GTK-only skips on
Windows and four skips on Linux (two Windows-only and two native GTK probes
not opted in on an isolated display). DBF and deletion-service selectors
passed five and one cases without skips on both. The local `Unit21.lfm` is
untracked. No real tenants, full suites or product builds were used; the
test project compiles the changed builder. Active/reentrant/concurrent
dataset destruction is not protected. See [AW52-0040](Tickets/AW52-0040.md).

The configured-form inventory identified a borrowed-module lifetime issue in
the genealogy interface adapter. Before the fix a synthetic call through a
retained adapter after module destruction reached the wrong transaction
error; afterward all 23 interface operations reject the destroyed module
explicitly. Tests also release adapters first and retain an old adapter while
replacing the global interface with a second synthetic module. This is not a
tenant-switch test and does not protect already returned pointers or active,
reentrant or concurrent calls. On Windows and WSL/Linux GTK2 the authoritative
test project rebuilt: `TTestAHW52PersonEditFrame` passed 19 cases per
platform, `TTestAHW52DataAccessInitialization` 13/15 and
`TTestAHW52MarriagePairDataModuleAdapter` 6/6, with no errors, failures or
skips. Both authoritative product builds passed with compiler warnings.
No full suite or real tenant was used. See [AW52-0040](Tickets/AW52-0040.md).

The Unit20 lookup slice rebuilt `FPC\AhnWin52Tests.lpi` on Windows and
WSL/Linux GTK2. `TTestAHW52FokoDialog` passed 12 cases and
`TTestAHW52Unit20Focus` passed two, without skips. The synthetic cases cover
unavailable input, rejected retargeting, restoration of the original global,
external rebinding, failed initial binding and both destruction orders;
one also streams the locally present untracked `Unit20.lfm`. Before the fix,
the Windows run produced an access violation and two retargeting failures.
The Unit21 suite passed 23 cases with two GTK-only skips on Windows and four
skips on Linux (two Windows-only, two native GTK without opt-in). An initial
shared-display Linux run failed its widget-focus assertion; the isolated,
authenticated private-Xvfb rerun passed. `Unit21.lfm` also remains untracked.
No native XTest, real tenant, full suite or product build was run for this
slice. This tests activation, not quiescence or an actual switch.
See [AW52-0040](Tickets/AW52-0040.md).

The Unit20 global-form slice rebuilt `FPC\AhnWin52Tests.lpi` on Windows and
WSL/Linux GTK2. `TTestAHW52Unit20Focus` passed six cases and
`TTestAHW52FokoDialog` passed 12, without errors, failures or skips. Before the
fix, three Windows cases failed: stale global after destruction, cancel of a
different global form, and a queued callback captured on the old form.
Synthetic callbacks show the new guard rejects that captured old form while
preserving an in-memory edit, but a callback looking up the global only at
dispatch still cancels the new form. No such product callback is claimed.
The test calls a streamed button programmatically using the locally present,
untracked `Unit20.lfm`; no native input, real tenant, full suite or product
build was used. This does not test destruction during an active callback or
prove queue quiescence. See [AW52-0040](Tickets/AW52-0040.md).

The Unit20 async-owner slice rebuilt `FPC\AhnWin52Tests.lpi` on Windows and
WSL/Linux GTK2. `TTestAHW52Unit20Focus` passed eight cases and
`TTestAHW52FokoDialog` passed 12, without errors, failures or skips. Synthetic
tests keep both forms and the old module alive: removing the old form's
queued methods leaves callbacks owned by other objects, while removal from
inside a running callback does not stop that callback. The old in-memory
edit remains pending until explicitly canceled by the test. No production
queue removal was added or real tenant used. The existing streamed tests use
untracked `Unit20.lfm`; native input, full suites and product builds were not
run. See [AW52-0040](Tickets/AW52-0040.md).

The Unit18 factory-identity slice rebuilt `FPC\AhnWin52Tests.lpi` on Windows
and WSL/Linux GTK2. Save-dialog, source-lifetime, export-workflow and
save-button suites passed 18, 3, 8 and 3 cases respectively, without skips
or errors on either platform. Synthetic dialog changes of the module or
dataset now fail before fake-writer creation; cancellation with no initial
module still works. A live in-memory SQLite `Table16` produces a synthetic
row through the unchanged path, and releasing the factory leaves it active.
Before the fix, Windows reached an inactive replacement after writer creation
and hit an access violation for a destroyed module. Existing staging tests
used temporary test files; no real tenant or native save dialog was used.
`Unit18.lfm` is locally present but untracked. No full suite or product build
was run. The guard does not detect in-place dataset rebinding or protect an
active/concurrent export. See [AW52-0040](Tickets/AW52-0040.md).

The subsequent same-instance characterization rebuilt the test project on
Windows and WSL/Linux GTK2; the 19 save-dialog cases passed without errors,
failures or skips per platform. Two independent synthetic in-memory SQLite
databases demonstrated before the SQL-binding guard that rebinding the same
`Table16` to B allowed B to be exported; A→B→A is still not detected when the
original connection remains alive. Canceling after A→B creates no writer
but leaves the externally rebound dataset on B. These are limitation tests,
not proof that real tenant switching is safe. Fake dialog/writer and
temporary test files were used; no real tenant, native dialog, full suite or
product build was used. `Unit18.lfm` remains untracked. The proposed
generation boundary and remaining uncontrolled paths are documented in
[AW52-0040](Tickets/AW52-0040.md).

The subsequent data-module reinitialization characterization rebuilt the
authoritative test project on Windows and WSL/Linux GTK2. The initialization
suite passed 15 Windows and 17 Linux cases without errors, failures or skips.
With synthetic Paradox directories and a `CreateNew` module, missing-table
preflight preserves the original open table; A→B→A and explicit close retain
the table object. Before the later activity guard, the Unit18 factory also
returned a source after it was unbound. An injected close exception after an
earlier table was unbound leaves the later table active; the test removes the
callback and closes it.
The A/B synthetic `ndh.db` bytes and lock-file absence were checked, not the
complete directory inventories. No real tenant, configured switch, full suite
or product build was used. See [AW52-0040](Tickets/AW52-0040.md).

The Unit18 inactive-source guard rebuilt the authoritative test project on
Windows and WSL/Linux GTK2. The save-dialog suite passed 20 cases on each,
and data-module initialization passed 15/17 cases, with no errors, failures
or skips. Initially inactive and dialog-closed sources are rejected before
fake-writer creation; cancellation and an unchanged active export still work.
Before the fix, Windows reached an inactive dataset after writer creation and
accepted an unbound data-module source. Synthetic data, fake dialogs/writers
and temporary files were used; no real tenant, native dialog, full suite or
product build was used. `Unit18.lfm` is locally untracked. Change-and-return
and in-flight access remain unprotected. See
[AW52-0040](Tickets/AW52-0040.md).

The subsequent Unit18 binding guard rebuilt the test project on Windows and
WSL/Linux GTK2. The save-dialog suite passed 21 tests on each, and the
data-module suite passed 15/17 tests, without errors, failures or skips.
Changed or destroyed connection/transaction objects, changed table name and
initially unbound-to-bound transitions are rejected before fake-writer
creation; cancellation and an initially inactive but unchanged binding work.
Real data-module reinitialization destroys the original binding and is
rejected. Synthetic A→B→A with still-live original objects remains accepted.
No real tenant, native save dialog, product build or full suite was used;
`Unit18.lfm` is untracked. See [AW52-0040](Tickets/AW52-0040.md).

The same-connection target characterization rebuilt the test project on
Windows and WSL/Linux GTK2. The save-dialog suite passed 22 cases on each,
and data-module initialization passed 16/18 cases, without errors, failures
or skips. A fake dialog retargets one SQLite connection between disposable
database files; before the target guard, A→B exported B, A→B→A exported A,
and cancel created no writer. A separate synthetic DBParadox test reads both
directories using the same connection and previously confirmed acceptance of
both targets. It checks the
synthetic `ndh.db` bytes and absence of their locks, not whole inventories.
No real tenant, native dialog, product build or full suite was used;
`Unit18.lfm` remains untracked. See [AW52-0040](Tickets/AW52-0040.md).

The subsequent exact `DatabaseName` guard rebuilt the authoritative test
project on Windows and WSL/Linux GTK2. The save-dialog suite passed 22 cases
on each, and data-module initialization passed 16/18 cases, with no errors,
failures or skips. The changed-target assertions failed on Windows before the
fix and pass afterwards; cancellation and an unchanged target remain usable.
A→B→A is still accepted. Exact string comparison does not establish file
identity or protect in-flight operations. No real tenant, native dialog,
product build or full suite was used; `Unit18.lfm` remains untracked. See
[AW52-0040](Tickets/AW52-0040.md).

The same-path replacement characterization rebuilt the authoritative test
project on Windows and WSL/Linux GTK2. The save-dialog suite passed 23 tests
on each, without errors, failures or skips. After closing and disconnecting
the synthetic SQLite dataset, the fake dialog moves another database to the
same path and reconnects the original objects. The factory accepts and
exports the replacement row; cancellation creates no writer and leaves the
replacement active. Both database byte sequences match their pre-test
contents, and the temporary directory is removed without leftovers. This does
not test DBParadox replacement, native dialogs, active-connection replacement,
real tenants, the product build or the full suite. `Unit18.lfm` remains
untracked. See [AW52-0040](Tickets/AW52-0040.md).

The DBParadox same-path replacement characterization rebuilt the authoritative
test project on Windows and WSL/Linux GTK2. Data-module initialization passed
17 Windows and 19 Linux tests without errors, failures or skips. After closing
and disconnecting the actual provider, the fake dialog moves a standalone
synthetic table to the original path and reconnects the same objects. The
factory exports the replacement row; cancellation creates no writer and
leaves the replacement active. Both complete three-file directory inventories
and all six files' bytes match before and after each restored scenario; no
lock remains and both directories are removed. The synthetic table has no
index or memo sidecars and the other two files are empty preflight
placeholders. No active-connection replacement, native dialog, real tenant,
product build or full suite was tested. See [AW52-0040](Tickets/AW52-0040.md).

The open-DBParadox-table replacement characterization rebuilt the
authoritative test project on Windows and WSL/Linux GTK2. Data-module
initialization passed 18 Windows and 20 Linux cases without errors, failures
or skips. In both runs the two renames succeeded while the synthetic one-row
dataset stayed open; the existing dataset and Unit18 factory source read the
original row, and a fresh dataset on the same connection/transaction read
the replacement. The test accepts and reports filesystem refusal and
fresh-open database errors rather than forcing replacement. Both complete
three-file inventories and all six files' bytes match after restoration and
closure; both directories are removed. No index/memo sidecars, multiblock
iteration, real tenant, native dialog, product build or full suite were
tested. See [AW52-0040](Tickets/AW52-0040.md).

The multi-block DBParadox replacement characterization rebuilt the
authoritative test project on Windows and WSL/Linux GTK2. Data-module
initialization passed 19 Windows and 21 Linux cases without errors, failures
or skips. Both synthetic tables were independently read before the probe:
each had 12 rows in three linked blocks. On both platforms both renames
succeeded after the original dataset's first row; the original iteration and
the restarted Unit18 source each returned all 12 original rows, while a fresh
dataset returned all 12 replacement rows. OS refusal and database errors are
reported rather than bypassed. After restoration and closure, both complete
three-file inventories and all six files' bytes match; both directories are
removed. This standalone synthetic fixture has no indexes or memos, and two
files per directory are empty preflight placeholders. No real tenant, native
dialog, writer, product build or full suite was tested. This does not prove a
general snapshot guarantee. See [AW52-0040](Tickets/AW52-0040.md).

The synthetic cross-table replacement characterization rebuilt the
authoritative test project on Windows and WSL/Linux GTK2. Data-module
initialization passed 20 Windows and 22 Linux cases without errors, failures
or skips. Baseline opens independently read each directory's two synthetic
tables. Both platforms permitted replacement of A's second table with B's
after A's first table was opened; the same connection and transaction then
returned A's first and B's second values. OS refusal and database open errors
are recorded, not bypassed. After restoration and closure, both complete
four-file inventories and all eight files' bytes match; both directories are
removed. The tables have no indexes or memos, two files per directory are
empty preflight placeholders, and the actual preview was not exercised. No
real tenant, concurrent writer, native dialog, product build or full suite
was tested. See [AW52-0040](Tickets/AW52-0040.md).

The actual preview between-query replacement characterization rebuilt the
authoritative test project on Windows and WSL/Linux GTK2. The preview suite
reported 37 cases per platform, zero errors/failures and three skips each:
two optional BDE fixtures were unset; the C-locale case is Unix-only on
Windows and Linux used a non-C locale. Linux ran on authenticated private
Xvfb. A test-only owned-query `AfterOpen` handler synchronously replaces
synthetic `MRG.DB` after the person query opens. Both platforms allowed the
renames, and actual preview initialization/snapshot construction yielded A's
person with B's marriage year. An injected failure retained the prior
synthetic session; actual UI activation was not tested. After restoration and
closure, both complete three-file inventories and all six files' bytes match;
both directories are removed. No index/memo sidecars, concurrent writer,
real tenant, native dialog, product build or full suite was tested. See
[AW52-0040](Tickets/AW52-0040.md).

The preview between-query writer-lock probe rebuilt the authoritative test
project on Windows and WSL/Linux GTK2. The preview suite reported 38 cases
per platform, zero errors/failures and three skips each: two optional BDE
fixtures were unset; the C-locale case is Unix-only on Windows and Linux
used a non-C locale. Linux used authenticated private Xvfb. A test-only
handler acquires and holds a synthetic DBParadox marriage-family writer lock
after person open. Both platforms reject initialization, close/unbind the
candidate's person query and retain the prior session. After release, retry
succeeds even while the empty lock artifact remains; the test then removes
that artifact and verifies complete inventories and all six fixture files'
bytes. Both temporary directories are removed. No concurrent writer, real
tenant, UI activation, product build or full suite was tested. See
[AW52-0040](Tickets/AW52-0040.md).

The transient-lock preview probe rebuilt the authoritative test project on
Windows and WSL/Linux GTK2. The same 38-case preview suite passed on each
with zero errors/failures and three skips each: two optional BDE fixtures were
unset; the C-locale case is Unix-only on Windows and Linux used a non-C
locale. Linux used authenticated private Xvfb. In the actual initializer's
test-only seam a same-process writer-family lock was held while the synthetic
marriage file was replaced and released before the marriage query opened.
Both tested filesystems allowed the moves; the resulting snapshot combined A's
person with B's marriage year, while the old session remained usable without
candidate activation. The empty lock artifact and all six original file bytes
and complete inventories were checked after restoration, then the temporary
directories were removed. The test records OS refusal without forcing it.
There was no real concurrent writer, index/memo sidecar, tenant, UI activation,
product build or full suite. See [AW52-0040](Tickets/AW52-0040.md).

The existing-lock preview lease experiment rebuilt the authoritative test
project on Windows and WSL/Linux GTK2. The focused preview suite had 39 cases,
zero errors/failures and three skips per platform: two unset optional BDE
fixtures, plus the Unix-only C-locale test on Windows or non-C locale on
Linux. Linux used authenticated private Xvfb. A test-only helper required
pre-existing synthetic lock files for all three named paths and held shared
read locks across actual preview initialization and snapshot construction.
Same-process exclusive writer-lock attempts failed while held and succeeded
after release. A missing lock and a held writer caused refusal and released
earlier locks. The source-table-absent case used its still-present lock file;
it did not test creation of a table or concurrent processes. Three table files,
three empty lock files and the complete inventory were checked after restoring
the fixture. This did not test non-writable directories, real writers, tenants,
UI activation, product builds or full suites. No product lease was added. See
[AW52-0040](Tickets/AW52-0040.md).

The held-lock pathname experiment rebuilt the authoritative test project on
Windows and WSL/Linux GTK2. The 39-case preview suite had zero errors/failures
and three skips per platform: two unset optional BDE fixtures, plus the
Unix-only C-locale test on Windows or non-C locale on Linux. On the tested
Windows filesystem the held synthetic lock file could not be renamed
(sharing violation, error 32), and an exclusive lock was refused. On Linux
private tmpfs the rename succeeded and a new exclusive lock was acquired
on the original pathname while the old shared lock handle remained held.
The actual preview and the previous synthetic session still returned their
unchanged expected snapshots; no candidate activation or table replacement
occurred. The test restores the lock path and checks all three table bytes,
three empty lock files and the complete inventory. Linux used authenticated
private Xvfb. No concurrent process, non-cooperating real writer, real tenant,
product build or full suite was involved. See [AW52-0040](Tickets/AW52-0040.md).

The lock-path-and-table replacement experiment rebuilt the authoritative test
project on Windows and WSL/Linux GTK2. The 39-case preview suite had zero
errors/failures and three skips per platform: two unset optional BDE fixtures,
plus the Unix-only C-locale test on Windows or non-C locale on Linux. On the
tested Windows filesystem the lock-path rename was refused (sharing violation
32), so no table move occurred and the preview remained unchanged. On Linux
private tmpfs, test code moved the held lock path, acquired a new exclusive
lock, replaced the synthetic marriage table under it and released the new
lock before marriage open. Actual preview initialization produced A's person
with B's marriage year; the previous synthetic session still returned A.
After restoration the complete seven-file inventory, four table files and
three empty locks were checked. Linux used authenticated private Xvfb. The
lock-path move was deliberately non-cooperating test code, not behavior
observed in a real writer. No concurrent process, indexes/memos, real tenant,
candidate activation, product build or full suite was tested. See
[AW52-0040](Tickets/AW52-0040.md).

The cross-process family-lock probe rebuilt the authoritative test project
on Windows and WSL/Linux GTK2. The focused preview suite had 40 cases, zero
errors/failures and three skips per platform: two unset optional BDE fixtures,
plus the Unix-only C-locale test on Windows or non-C locale on Linux. A parent
holds a shared read lock on an existing synthetic lock file; a separate
instance of the test runner confirms that an exclusive writer lock is refused,
then a fresh child acquires it after release. The fixture file bytes, empty
lock file and complete two-file inventory were checked and removed. The
fixture is not a valid Paradox table: this tests the lock component, not a
SQLDB transaction or a real writer. Linux ran on authenticated private Xvfb.
No real tenant, product build or full suite was involved. See
[AW52-0040](Tickets/AW52-0040.md).

The sequential-family update characterization rebuilt the authoritative test
project on Windows and WSL/Linux GTK2. The focused preview suite had 41 cases,
zero errors/failures and three skips per platform: two unset optional BDE
fixtures, plus the Unix-only C-locale test on Windows or non-C locale on
Linux. A test-only writer replaced a synthetic person table under its family
lock, then a reader acquired all three existing shared family locks. Actual
preview initialization saw the new person and old marriage; an attempted
marriage writer was refused while the reader held its lock. After the reader
released its locks, the second family replacement succeeded and a fresh
preview saw both new values. The previous synthetic session retained both
old values. The complete eight-file inventory, five table files and three
empty locks matched after restoration. Both tested filesystems permitted the
moves; OS refusal is recorded without forcing them. This is a synchronous
same-process simulation, not an actual SQLDB multi-table transaction or
publisher. No real tenant, candidate activation, product build or full suite
was involved. Linux used authenticated private Xvfb. See
[AW52-0040](Tickets/AW52-0040.md).

The sequential-family test now also prototypes a tenant-operation anchor
entirely in test code. An absent anchor is refused without creating it; a
pre-created anchor uses a shared reader and exclusive writer. While a
synthetic writer holds the anchor over both family replacements, a reader
between them is refused and the previous session remains usable. After writer
release a shared reader opens the actual preview and sees both replacements;
the exclusive anchor is refused during that read. An injected preview-open
failure releases the reader anchor, after which an exclusive acquisition
succeeds. The restored inventory includes five original synthetic table files,
three empty family locks and one empty tenant lock; all table bytes are
checked. Both replacements succeeded on both tested filesystems.

The authoritative test project rebuilt on Windows and WSL/Linux GTK2; the
focused suite passed 41 cases, zero errors/failures and three skips each:
two optional BDE fixtures were unset; the C-locale test is Unix-only on
Windows and Linux used a non-C locale. Linux used authenticated private Xvfb
and private tmpfs. The new lease test is synchronous and same-process; it
does not implement a real SQLDB writer, crash recovery or a product lock.
No real tenant, candidate activation, product build or full suite was used.
See [AW52-0040](Tickets/AW52-0040.md).

The tenant-anchor characterization now also launches separate test-runner
processes against the disposable fixture. While the parent holds the
exclusive anchor between two synthetic family replacements, a child reader
is refused. After both replacements and release, another child obtains a
shared anchor, performs actual preview initialization and sees the new
person and marriage. A child writer is refused while the parent holds a
shared anchor and succeeds after its release. Another child handles an
injected preview-open failure under the shared lock; after it exits, the
parent can acquire the exclusive lock. This does not distinguish explicit
cleanup from OS release on child exit. The old parent session, complete
nine-file inventory, five table bytes and four empty locks were verified;
both replacements succeeded on both tested filesystems.

The authoritative test project rebuilt on Windows and WSL/Linux GTK2. The
focused suite passed 41 cases, zero errors/failures and three skips each:
two unset optional BDE fixtures, plus the Unix-only C-locale case on Windows
or non-C locale on Linux. Linux used authenticated private Xvfb and private
tmpfs. The writer is still a synchronous test simulation, not DBParadox
SQLDB publication, a product lease or crash-recovery evidence. No real
tenant, candidate activation, product build or full suite was involved.
See [AW52-0040](Tickets/AW52-0040.md).

The tenant-anchor interruption probe uses an authorized disposable fixture
and an owned child test process. Under an exclusive tenant anchor the child
replaces the synthetic person family, confirms another process cannot acquire
a shared anchor, then deliberately calls `Halt(73)` without explicitly
releasing the tenant lock or changing the marriage family. On Windows and
Linux, the parent observes the expected exit and can acquire a shared anchor;
actual preview initialization then returns the new person with the old
marriage. The old session remains unchanged. The parent restores the fixture,
checks five table files, four empty locks and the complete nine-file inventory,
and removes them. Both tested filesystems permitted the table replacement.

The authoritative test project rebuilt on Windows and WSL/Linux GTK2; the
focused suite passed 41 cases, zero errors/failures and three skips each:
two unset optional BDE fixtures, plus the Unix-only C-locale case on Windows
or non-C locale on Linux. Linux used authenticated private Xvfb and private
tmpfs. This deliberate process exit is not an OS crash or power-loss test;
the writer uses synthetic file renames, not SQLDB publication. The temporary
test outcome and authorization files are not durable recovery markers. No
real tenant, candidate activation, product build or full suite was involved.
See [AW52-0040](Tickets/AW52-0040.md).

The synthetic interruption test now also has a test-only marker: the child
creates it under the exclusive tenant anchor before its first family change
and deliberately exits after the change. On both platforms a cooperating test
reader acquires the released shared anchor but refuses the marker before
opening a preview, retaining the old session. An injected failure before
restoration leaves the marker in place and the reader remains refused. Test
code then takes exclusive tenant and family locks, restores the disposable
files and verifies all five table bytes and the complete ten-file inventory
before deleting the marker. After release a reader opens the actual preview
and sees the original values; the final nine-file inventory and four empty
locks are checked and removed. The synthetic replacement succeeded on both
tested filesystems.

The authoritative test project rebuilt on Windows and WSL/Linux GTK2; the
focused suite passed 41 cases, zero errors/failures and three skips each:
two unset optional BDE fixtures, plus the Unix-only C-locale case on Windows
or non-C locale on Linux. Linux used authenticated private Xvfb and private
tmpfs. The marker is a simple test file checked with `FileExists`, not a
production journal; errors detecting it, durable ordering, interruption
during restoration and power-loss behavior are not established. No real
tenant, actual SQLDB writer, product build or full suite was involved.
See [AW52-0040](Tickets/AW52-0040.md).

The synthetic marker test now injects a second failure during test
restoration: after moving the replacement person table aside and before
restoring its saved original. The marker remains, the cooperative test reader
is refused, and the previous session remains usable. A retry in the same
process uses the retained in-memory move flags, takes the tenant lock before
the family lock, restores the original and verifies all five table bytes
and the complete ten-file inventory before marker removal. The fresh preview
then sees the original values; the final nine-file inventory and empty locks
are checked. Both tested filesystems permitted the moves. Restore-move
refusals are logged with the OS error and are not forced.

The authoritative test project rebuilt on Windows and WSL/Linux GTK2; the
focused suite passed 41 cases, zero errors/failures and three skips each:
two unset optional BDE fixtures, plus the Unix-only C-locale test on Windows
or non-C locale on Linux. Linux used authenticated private Xvfb and private
tmpfs. This in-memory retry is not a restarted recovery process, production
journal, actual SQLDB writer, OS crash or power-loss test. No real tenant,
product build or full suite was involved. See
[AW52-0040](Tickets/AW52-0040.md).

A separate test-runner process now inspects the synthetic interrupted
restoration under exclusive tenant-then-family locks, without the parent's
move flags. It recognizes the ten-entry partial layout and, in a second
run, an eleven-entry layout with a separately generated alternative table.
The test policy refuses recovery for both because no verified operation
record establishes file roles. The parent checks the saved original, staged
replacement and extra synthetic table byte-for-byte before and after the
child reads them; it then removes the extra fixture under the same lock order
and completes the existing in-memory-flag retry. The old session, restored
files and final inventory remain verified.

The authoritative test project rebuilt on Windows and WSL/Linux GTK2; the
focused suite passed 41 cases, zero errors/failures and three skips each:
two unset optional BDE fixtures, plus the Unix-only C-locale case on Windows
or non-C locale on Linux. Linux used authenticated private Xvfb and private
tmpfs. This fixed-name inventory classifier and refusal are test-only;
neither they nor the empty marker establish provenance, generic crash
recovery or durable ordering. No real tenant, actual SQLDB writer, product
build or full suite was involved. See [AW52-0040](Tickets/AW52-0040.md).

A fixed-format synthetic operation record now captures an operation ID and
five named file roles, sizes and MD5 checksums from the fixture before the
synthetic writer starts. The parent writes that record only after the child
exits and a test restoration has partially failed. A separate child checks
the exact fixture inventory, ID, roles, sizes and contents under exclusive
tenant-then-family locks. It accepts the matching record and rejects an
absent record, a missing final entry, a duplicated role, a wrong operation ID,
an inconsistent checksum, a changed table byte and an unexpected extra file.
The byte is restored and validated before the existing test-only retry;
fixture bytes, old session and final inventory remain checked.

The authoritative test project rebuilt on Windows and WSL/Linux GTK2; the
focused suite passed 41 cases, zero errors/failures and three skips each:
two unset optional BDE fixtures, plus the Unix-only C-locale case on Windows
or non-C locale on Linux. Linux used authenticated private Xvfb and private
tmpfs. This record and its fixed-path validator are test-only. MD5 here is a
non-authenticating test comparison, not a secure integrity or provenance
mechanism; the record was not persisted before the writer operation. No child
recovery action, durable ordering, real tenant, actual SQLDB writer, product
build or full suite was involved. See [AW52-0040](Tickets/AW52-0040.md).

The follow-up synthetic test publishes the complete record in the parent
before the writer's first family change. The child checks the fixed record
and exact pre-change inventory under tenant-then-family locks: absent and
truncated records refuse the change and retain the pending marker. After a
valid record and deliberate writer exit, another process checks the
post-change layout; missing/truncated records and a bit changed in either
the original or replacement are refused. The bytes are restored, the record
is revalidated and the existing same-process fixture cleanup verifies all
tables and inventory. No child recovery action is performed.

The authoritative test project rebuilt on Windows and WSL/Linux GTK2; the
focused suite passed 41 cases with zero errors/failures and three skips on
each platform: two unset optional BDE fixtures and the Unix-only C-locale
case on Windows or non-C locale on Linux. Linux used authenticated private
Xvfb and private tmpfs. Parent-side publication and simulated partial records
do not establish writer-side interruption behavior, authenticity, flush or
directory-sync ordering, OS-crash or power-loss durability. No real tenant,
SQLDB writer, product build or full suite was involved.

A synthetic writer now creates the pending marker and writes its own fixed
record while holding the exclusive tenant and person-family locks. It
deliberately exits before the first table change either after writing half
the record with the stream still open or after writing and closing the
complete record. A separate process acquires both released locks, identifies
the partial record as incomplete and validates the complete one. Another
child reader is refused by the marker in both cases. The parent verifies the
old session, all five original table bytes and fixture inventory during
test-only cleanup; no recovery is attempted.

The authoritative test project rebuilt on Windows and WSL/Linux GTK2; the
focused suite passed 41 cases, zero errors/failures and three skips each:
two unset optional BDE fixtures, plus the Unix-only C-locale test on Windows
or non-C locale on Linux. Linux used authenticated private Xvfb and private
tmpfs. `Halt` is a deliberate process exit, not an OS crash or power failure;
no flush/directory-sync ordering, durable publication, record authenticity,
real tenant, actual SQLDB writer, product build or full suite was established.
The test uses MD5 only for bounded comparison, not trusted integrity.

A follow-up uses the synthetic writer's own complete record: under the tenant
anchor it writes, closes and validates the record, replaces the person family
under its family lock and deliberately exits before changing marriage. A
separate process validates the record and exact post-change inventory; another
reader is refused by the marker. The parent verifies the old session, saved
original and replacement bytes, then uses its in-memory move flags to restore
and check the five-file fixture under tenant-then-family locks. No separate
process restores it.

The authoritative test project rebuilt on Windows and WSL/Linux GTK2; the
focused suite passed 41 cases, zero errors/failures and three skips each:
two unset optional BDE fixtures, plus the Unix-only C-locale test on Windows
or non-C locale on Linux. Linux used authenticated private Xvfb and private
tmpfs. Both tested filesystems permitted the synthetic moves. The MD5 record
is not an authenticity guarantee, and deliberate exit is not OS-crash or
power-loss evidence. No durable flush/order, generic recovery, real tenant,
actual SQLDB writer, product build or full suite was established.

For the fixed synthetic post-change fixture, a separately authorized test
child now takes exclusive tenant then family locks, validates the record and
performs the two restoration renames without the parent's move flags. A
one-bit change in the saved original causes the shared validation gate to
refuse before mutation; the parent compares every entry's bytes and the
complete eleven-file inventory before and after that refusal. After the bit
is restored, the child restores the valid fixture. The marker blocks another
reader until the parent independently verifies all five table bytes, the
record bytes and complete inventory, then removes the record and marker.
The old session remains intact.

The authoritative test project rebuilt on Windows and WSL/Linux GTK2; the
focused suite passed 41 cases, zero errors/failures and three skips each:
two unset optional BDE fixtures, plus the Unix-only C-locale test on Windows
or non-C locale on Linux. Linux used authenticated private Xvfb and private
tmpfs. Both child renames succeeded on the tested filesystems; OS-refusal and
mid-restore interruption handling were not exercised in this slice. The
test-only GUID authorization and MD5 record do not prove trusted provenance.
No durable or general recovery, OS-crash or power-loss safety, real tenant,
actual SQLDB writer, product build or full suite was established.

After removing the two unused hidden file browsers from the edit frame, the
focused `TTestAHW52PersonEditFrame` suite passed 16 tests on Windows and Linux,
including the production main-form streaming check. The Linux runner used a
session-local `libsqlite3.so` link to the installed `libsqlite3.so.0` runtime.
The latest complete FPCUnit runs before the tenant-session contract changes
passed on Windows (**928 tests, 1 ignored**) and Linux GTK2 (**934 tests, 4
ignored**), with 0 errors/failures. After the changes, product and test
projects rebuilt and the full `TTestAHW52ReadOnlyPersonSearch` suite passed
66 tests on each platform, with 0 errors/failures and 4 fixture/locale skips.
Linux used an isolated Lazarus profile and a separate unit-output directory,
leaving the stale shared `DBParadoxFileReader.ppu` untouched. Tests used
authenticated Xvfb inside an isolated mount namespace. No PDF-export tests
were skipped in the complete Linux suite.

The focused PDF writer, Unit15 and Unit23 suites passed **6, 27 and 17 tests**
on each platform. Linux ignored one Unit15 and two Unit23 Windows-only form
tests; all export cases executed. A regression verifies distinct prepared
FOKO pages render to distinct canvas content. AW52-0025's independent
multi-page PDF inspection verified metadata, page sizes, nonblank raster
output, all Unit15 synthetic rows and distinct FOKO page images. The generic
canvas writer is raster-only at 96 DPI,
so text is not searchable and font appearance depends on LCL rendering.
Unit15's native prepared-report export is vector-based. Subsequently,
AW52-0031 replaced its canvas route on both platforms with the shared FOKO
prepared-view renderer: the focused Unit15/FOKO/PDF-writer suites ran
29/17/6 cases each with no failures or errors (Linux ignored one/two/zero
Windows-only cases). The authoritative product build does not integrate these
builders; canvas tests do not establish preview, printer behavior, real FOKO
DBF access, provider conformance or live-tenant visual equivalence.

Unit18's save-dialog, export and save-button suites passed 25 Windows tests.
They cover source creation, simulated iteration and write failures, failed
publication, successful replacement and byte compatibility in a spaced
Unicode directory. A separate Linux workflow probe exercised staged failure
and success cases, byte compatibility and Unix mode 0600 without the
Windows-only Unit18 form. Cleanup is best effort; network-filesystem rename
behavior and power-loss durability were not tested.

An intermediate provider revision had compiler and text-read failures during
diagnosis. The component changed independently; the final runs used a later,
unmodified snapshot whose 20 source files matched the live component by
SHA-256 after testing. No diagnostic workarounds were used in those runs.
The encrypted fixture establishes neither password authentication nor
complete protected dummy-table coverage; see AW52-0018.

The credential setup suite passed eight Windows tests, including a random,
synthetic Credential Manager target that was removed afterwards. On Linux,
seven common cases and an isolated no-service failure case passed; the two
service-dependent cases were skipped in that run and passed separately with
a private encrypted test keyring. A second Secret Service client retrieved
the synthetic password, which survived a daemon restart. Both platforms also
passed the modal-dialog background-save test with synthetic Unicode input.
No real user credential was read or modified.

### Reproducible build commands

Run from the Genealogy project root. Set `AW52_LAZARUS_DIR` to the Lazarus
installation directory containing `lazbuild` (or `lazbuild.exe`).
Windows and Linux profiles must have the project packages registered;
the Linux test profile additionally needs HtmlViewer/FrameViewer09.

```powershell
if ([string]::IsNullOrWhiteSpace($env:AW52_LAZARUS_DIR)) {
  throw 'Set AW52_LAZARUS_DIR to the Lazarus installation directory.'
}
$lazbuild = Join-Path $env:AW52_LAZARUS_DIR 'lazbuild.exe'
& $lazbuild --no-write-project FPC\AHNWIN52.lpi
if ($LASTEXITCODE -ne 0) { throw 'AhnWin52 product build failed.' }
& $lazbuild --no-write-project FPC\AhnWin52Tests.lpi
if ($LASTEXITCODE -ne 0) { throw 'AhnWin52 test-project build failed.' }
.\bin\x86_64-win64\AhnWin52Tests.exe --all --format=plain
```

```bash
set -euo pipefail
: "${AW52_LAZARUS_DIR:?Set to the Lazarus installation directory}"
: "${AW52_LAZARUS_PROFILE:?Set to an isolated profile with required packages}"
: "${AW52_PRODUCT_UNITDIR:?Set to a fresh writable unit-output directory}"
: "${AW52_SQLITE_TEST_LIBDIR:?Set to a fresh temporary library directory}"
mkdir -p "$AW52_PRODUCT_UNITDIR" "$AW52_SQLITE_TEST_LIBDIR"
"$AW52_LAZARUS_DIR/lazbuild" --no-write-project \
  --primary-config-path="$AW52_LAZARUS_PROFILE" \
  --opt=-FU"$AW52_PRODUCT_UNITDIR" FPC/AHNWIN52.lpi
"$AW52_LAZARUS_DIR/lazbuild" \
  --no-write-project --primary-config-path="$AW52_LAZARUS_PROFILE" \
  FPC/AhnWin52Tests.lpi
SQLITE_RUNTIME="$(ldconfig -p | awk '/libsqlite3\.so\.0 / { print $NF; exit }')"
: "${SQLITE_RUNTIME:?Could not locate the installed libsqlite3.so.0 runtime}"
ln -sfn "$SQLITE_RUNTIME" "$AW52_SQLITE_TEST_LIBDIR/libsqlite3.so"
LD_LIBRARY_PATH="$AW52_SQLITE_TEST_LIBDIR${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
  ./bin/x86_64-linux/AhnWin52Tests --all --format=plain
```

The isolated Linux profile must contain DBParadox and CmpSQLTable package
links. The `-FU` override keeps product PPUs outside the shared output tree;
do not delete or overwrite stale shared PPUs. The SQLite alias is a
session-local workaround when the installed runtime provides
`libsqlite3.so.0` but FPC looks for `libsqlite3.so`.

For an isolated WSL build, set `AW52_LAZARUS_PROFILE_SOURCE` to the profile
that already contains the DBParadox/CmpSQLTable links and
`AW52_HTMLVIEWER_ROOT` to the supplied HtmlViewer checkout (containing
`source` and `package`). Copy them to a temporary location before registering
the package so the shared profile and checkout remain unchanged:

```bash
set -euo pipefail
: "${AW52_LAZARUS_DIR:?Set to the Lazarus installation directory}"
: "${AW52_LAZARUS_PROFILE_SOURCE:?Set to a profile with provider package links}"
: "${AW52_HTMLVIEWER_ROOT:?Set to the HtmlViewer checkout root}"
work="$(mktemp -d)"
cp -a "$AW52_LAZARUS_PROFILE_SOURCE" "$work/config"
mkdir "$work/HtmlViewer"
cp -a "$AW52_HTMLVIEWER_ROOT/source" "$AW52_HTMLVIEWER_ROOT/package" \
  "$work/HtmlViewer/"
"$AW52_LAZARUS_DIR/lazbuild" --lazarusdir="$AW52_LAZARUS_DIR" \
  --primary-config-path="$work/config" \
  --add-package-link "$work/HtmlViewer/package/FrameViewer09.lpk"
"$AW52_LAZARUS_DIR/lazbuild" --lazarusdir="$AW52_LAZARUS_DIR" \
  --primary-config-path="$work/config" --build-all FPC/AhnWin52Tests.lpi
```

Run the isolated build from the Genealogy project root. A clean machine must
register the provider packages before running the build; do not assume the
user profile is configured.

### CI availability

The repository root is `Public_Genealogy`, three levels above `Source`. Git
reports the worktree as `D:\Projekte\Lazarus\Public_Genealogy`; a remote
named `origin` is configured. There is no `.github\workflows` directory at
that root. The remote hosting and dependency-registration policy have not
been verified; no hosted runner is proposed.

The WSL system has only C-style installed locales. A local locale can be
generated and used without changing system locale configuration:

```bash
mkdir -p "$HOME/.cache/ahnwin52-locales"
localedef --no-archive -i de_DE -f UTF-8 "$HOME/.cache/ahnwin52-locales/de_DE.utf8"
LOCPATH="$HOME/.cache/ahnwin52-locales" LC_ALL=de_DE.UTF-8 locale charmap
```

An earlier isolated preview runner (`files\AhnWin52LinuxPreviewTests.lpi` in
the current Copilot session) ran under WSL GTK2/X11 with this locale and both
optional fixture variables unset: 16 tests, 0 errors, 0 failures, 2 ignored.
The prior complete test-project run also ran the focused
`TTestAHW52ReadOnlyPersonSearch` suite: 17 tests, 0 errors, 0 failures, 2
ignored, including the missing spaced/Unicode-path retention regression.
The focused suite subsequently passed 25 tests with 2 ignored on both
platforms, including surname-only and given-name-only searches, filtered
result navigation, and textual date components such as `vo.r.1900` and CP850
characters. A Windows product GUI smoke used a synthetic tenant to verify
given-name-only prefix search and its filtered list. Synthetic source tables
cover four-byte integer and autoincrement
keys, duplicate-title ordering, and rejection of incorrect key types and
widths. The earlier Unicode tenant-selection regression remains covered.
These runs do not establish source-title collation because fixture tests were
ignored. The latest full test-project runs passed 767 Windows tests with 14
ignored and 772 Linux tests with 26 ignored; PDF coverage is complete in
AW52-0025, while fixture-dependent reads remain unverified. Keep the broader
Linux gate open until the required non-BDE fixture cases are addressed.
BDE-only cases are not prerequisites.

For the source-key fix, the Windows and Linux product and test projects built.
Read-only probes loaded the user-supplied sample tenant on both platforms;
the Windows product also opened it with `--read-only`. The hashes of
`AWD.DB`, `MRG.DB` and `sour2.DB` and the directory entries were unchanged.
No sample genealogy records were logged. These checks do not prove source
collation or all record values are correct.

### Empty-start application smoke

Launch the built product from a disposable working directory with
`AHNWIN52_DATA_DIRECTORY` removed from the child environment. The window
opens as a read-only preview with no tenant; its **Datei** menu opens the
directory picker. Windows smoke tests cancelled the picker, selected a
synthetic `AWD.DB` tenant in a spaced Unicode path, searched person 10 and
closed normally. They also selected a tenant after the configured-tenant
warning. Linux GTK2 smoke tests cancelled and used the native picker to select
and search a synthetic tenant in a spaced Unicode path on an isolated Xvfb
display. Both platforms checked blank values,
`--read-only` with and without a synthetic directory, and recovery after
missing configured directories or `MRG.DB`. The synthetic table remained
unchanged and no sidecars appeared. Windows additionally checked argument
validation for `--read-only` and `--set-passwd`. This does not establish
legacy-main-form integration or a complete tenant-switch/permission workflow.
The session evidence includes `files\startup-windows-gui-final.log`,
`files\startup-linux-gui-final.log` and the synthetic Linux search screenshot
`files\startup-linux-search.png`. Xvfb and its prerequisites were extracted
only into the session workspace, not installed system-wide.

Mark tests as **pass**, **fail**, **blocked** or **skipped with reason**. A
missing environment, optional fixture or unsupported driver is not a pass.
Record exact commands, tool versions, fixture type/provenance, exit status,
relevant output, test count, skipped count and evidence path.

## Test layers

### Delphi test transfer and traceability

Use [AW52-0045](Tickets/AW52-0045.md) to map every test under
`Delphi_Ahnenwin\Tests` to an equivalent FPCUnit test, a case to port, or an
explicit Delphi-only, platform-specific or unimplemented-feature status.
Prefer existing equivalent FPCUnit assertions over duplicate tests. Preserve
reference expectations when porting; investigate failures rather than
removing expectations to match current 5.2 behavior. VCL/BDE golden tests
remain separate reference evidence unless replaced by controlled, disposable
LCL/DBParadox tests. Record current commands, platform, ignored cases and
display prerequisites in the [evidence matrix](Evidence-Matrix.md); a build
or synthetic test run alone does not prove 5.1a parity.

1. **Unit/contract tests:** deterministic services, path resolution,
   tenant-switch lifecycle, encoding, mapping and provider-independent behavior.
2. **Synthetic integration tests:** generated disposable full Paradox file
   families; no production genealogy data. Verify actual reopen and provider
   behavior rather than only testing mocks/builders.
3. **Reference observations:** isolated original and reconstruction copies;
   never open the same data copy concurrently. Separate manual observations
   from automated tests. BDE comparison is not a prerequisite.
4. **UI/platform tests:** menu workflows, permission errors, startup outside
   the install directory and OS/widgetset-specific behavior. Use separate
   platform adapters where GUI automation differs.
5. **Release smoke tests:** install to read-only location; open/switch readable
   tenant; search/navigate; verify no files appear beside the executable.
   Exercise write workflows only after their own gates pass.

## Required cases

- Paths with spaces and Unicode, arbitrary current directory, missing files,
  inaccessible directories, long paths as supported, and read-only install.
- Current evidence does **not** satisfy these path cases: the preview resolves
  a selected tenant directory but lacks permission/arbitrary-CWD integration
  runs; the normal close path now writes per-user `par2.cfg` and no longer
  deletes matching CWD files. Other paths, including a hard-coded file-list
  directory in a form resource, need review. Test a read-only installation
  only after remaining writes/deletions have safe, explicit ownership; do not
  use a production directory for the probe.
- Readable but non-writable tenant; writable tenant; failed open and failed
  switch; cancellation; active tenant remains correct; no state/data leakage
  after repeated switching.
- Search/name encoding and existing preview edge cases; family references and
  deterministic navigation. Preserve unsupported/ambiguous data diagnostics.
- Full Paradox file-family read/write/reopen: primary and secondary indexes,
  memo sidecars, encoding/collation, duplicate keys, provider errors, locking,
  cancellation and injected partial failure.
- Backup consistency, manifest/integrity verification, destination permission
  and overwrite behavior. Restore into an existing tenant with warning,
  cancellation, corrupt archive, insufficient space, handled partial
  replacement, prior-tenant recovery from its verified backup and successful
  reopen checks. Do not require automatic crash recovery by default.
- GEDCOM 5.5.1 parse/validation, escaping, encoding, dates, unsupported fields,
  identity mapping, duplicates/conflicts and round trip. Export must prove no
  tenant mutation. Import must prove preview, explicit confirmation, rollback
  and post-import relationships before activation.

## Safe fixture rules

Use synthetic or explicitly approved disposable fixtures only. Do not copy
production genealogy data into tickets, logs, screenshots, commits or shared
agent context. Before a write/restore probe, create and verify a fresh complete
test-copy backup and inventory. Keep original and reconstruction on separate
copies. Compare hashes/manifests before and after; discard a fixture if its
state is uncertain. Do not infer safety from application close or a successful
command alone.

The user approved `C:\ProgramData\AHNENWIN Test`,
`C:\ProgramData\AHNENWIN_Muster` and `C:\ProgramData\AHNENWIN_Test2` as
backed-up dummy tenants. Use verified copies, never the originals, and do not
record their password or record contents. Automated credential tests must use
synthetic test-only passwords, not the user's password.

In earlier Windows and WSL/Linux runs, the integrated data module read unprotected
`ndh.db` from two sets of copied dummy tables, and explicitly rejected
protected `AWD.DB` and DBF. A separate Linux UID-1000 probe read a copy in a
mode-`0555` directory with mode-`0444` files. The checked originals and
copies retained their hashes and expected inventories. This is bounded
evidence, not full platform conformance.

On both platforms, projected autoincrement fields were also read from copies
of `occ.db`, `lfbh.db` and `ahntab.DB` in two dummy tenants. The six copied
tables and their originals retained their hashes, with no created sidecars.
The configured application remains read-only. Later component tests cover
bounded synthetic writes with one four-byte autoincrement primary key; this
does not establish support for those copied tables or application writes.

AW52-0041's DataModule-owned synthetic SQLite marriage-operation suite passed
eight tests on Windows and WSL/Linux, without skips. It verifies pair success,
second-row rollback and safe refusal of an ambient transaction. This is not
DBParadox marriage-write, real-tenant or full-suite evidence; the operation
is not exposed in the UI. The product and test projects rebuilt on both
platforms; focused dependent DataModule suites also passed, with one Linux
permission-dependent skip.

Set `TDBParadoxConnection.ReadOnlyAccess` for non-mutating reads; SQLDB's
`ReadOnly` flag alone does not prevent the default writable provider from
creating lock files or recovering journals. The read-only mode coordinates
only DBParadox family locks. Stop non-DBParadox writers before
reading, because their concurrent modifications are not detectable through
that protocol.

## Configured read-only pictures gallery

Windows and WSL/Linux product and test projects rebuilt after wiring the
configured gallery through a tenant-bound `IAHW52PictureGalleryRepository`.
The focused `TTestAHW52PicturesFrame` suite passed all 11 cases on both
platforms. Windows skipped its Linux-only mode-bit permission probe; Linux
had no skips and used the existing WSLg display. The tests load generated
JPEGs in slots 2 and 26, check missing/corrupt-person isolation and unchanged
source bytes, and verify that the production repository refuses a symlinked
image file. No real tenant, real-world image, full suite or screenshot was
used.

The configured UI and ViewModel receive person identity and image payloads,
not storage paths. The current file repository confines the legacy filename
convention and filesystem operations to the infrastructure adapter; a
media-table implementation can replace it through the same interface.
Per-image and aggregate byte limits and pre-decode JPEG dimensions are
enforced, but they do not prove JPEG integrity: synthetic probes show that
the decoder accepts some truncated streams. Image swapping and tenant
switching remain disabled.

## Completion gates

A ticket is Done only when its acceptance criteria pass on the required
platform(s), tests were freshly built/run, failures and skips are explained,
and results/evidence are recorded. Provider integration is not complete until
the relevant fixture is reopened and verified. Build success, resource
streaming, synthetic mocks or static review alone do not prove feature
behavior, cross-platform support or safe writes.
