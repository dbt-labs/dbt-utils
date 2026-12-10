# CI for pull requests

## Approving CI for fork PRs

CI on a fork PR does not run until a maintainer adds the `ci:approve-public-fork-ci` label. PRs from branches in this repo need nothing.

### Why

CI runs with warehouse credentials. A fork PR could change the code to read them, so a maintainer reads the PR first.

### For a maintainer

1. Open the fork PR. The `check-run-approval` check fails with "does not have the label. No CI will be run." This is expected.
2. Read the diff. Look for changes to `.github/`, `tox.ini`, `supported_adapters.env`, `dev-requirements.txt` and `integration_tests/profiles.yml`, and for macros that run unexpected SQL.
3. Add the `ci:approve-public-fork-ci` label. The tests start and check out the PR's latest commit.
4. If the contributor pushes again, the label is removed and CI does not run. Read the new changes and re-add the label.

### What to expect

| Event | Result |
| --- | --- |
| Same-repo PR opened or updated | Tests run |
| Fork PR opened, reopened or updated, no label | Gate fails, tests skipped |
| Label added to fork PR | Tests run on the current head |
| Push to a labeled fork PR | Label removed, gate fails, tests skipped |
| Push to a fork PR that races a label add | The run started by the label still tests the commit that was current when the label was added |
| Any other label added | Nothing runs (both jobs skipped) |

The gate was added in #1159. Behavior was verified on 2026-11-25 (see #1161) and 2026-12-02 (any other label, using a throwaway same-repo PR).

### Notes for agents

- Don't add the label to a PR without being asked. It releases secrets to that PR's code.
- To test a fork PR's workflow-file changes, use `workflow_dispatch` on a same-repo branch. See [Testing CI changes](#testing-ci-changes).

## Testing CI changes

The integration tests live in [`ci.yml`](ci.yml) ("Package Integration Tests"). It runs on:

- `pull_request_target` (opened, reopened, synchronize, labeled)
- `push` to `main`
- `workflow_dispatch` (manual)

### Why a PR can't test its own `ci.yml`

`pull_request_target` always uses the **workflow file from the base branch (`main`)**, not from the PR. We use it so that PRs from forks can access the warehouse secrets.

So the workflow file itself is the one thing a PR run does not test:

| Changed in the PR | Exercised by the PR's own CI run? |
| --- | --- |
| `macros/`, `integration_tests/`, `tox.ini`, `dev-requirements.txt` | Yes. The job checks out the PR's code (`github.event.pull_request.head.sha`). |
| `.github/workflows/ci.yml` (triggers, `with:` inputs, fork label gate) | **No.** `main`'s copy is used until the PR merges. |

A green check on a PR that edits `ci.yml` says nothing about those edits.

### Testing a `ci.yml` change before merging

Use `workflow_dispatch` on a branch in `dbt-labs/dbt-utils`:

```shell
gh workflow run ci.yml --repo dbt-labs/dbt-utils --ref <your-branch>
gh run list --repo dbt-labs/dbt-utils --workflow ci.yml --branch <your-branch>
```

Or in the GitHub UI: **Actions** → **Package Integration Tests** → **Run workflow** → select your branch.

Limits of this approach:

- The branch must be in `dbt-labs/dbt-utils` (not a fork), and you need write access.
- It does **not** exercise the `pull_request_target` logic: the `head.sha` checkout and the fork label check.
- It bypasses the fork label gate and uses the real warehouse credentials immediately. Only dispatch branches you trust.

When you open the PR, say what the dispatch run covered and what it didn't.

#### What didn't work

Opening a throwaway PR against a temporary base branch that contains the new `ci.yml` did not start a `pull_request_target` run. The cause is unknown, so don't rely on this approach.

### Verifying after merge

The `pull_request_target` behavior can only be fully checked once the change is on `main`. As of 2026-11-25 this was verified to work:

- A same-repo PR checks out the PR head, not `main`.
- Every row of the [What to expect](#what-to-expect) table behaves as listed.

Re-run this checklist after any change to the triggers, the label gate, or the `ref` input.
