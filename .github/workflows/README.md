# Testing CI changes

The integration tests live in [`ci.yml`](ci.yml) ("Package Integration Tests"). It runs on:

- `pull_request_target` (opened, reopened, synchronize, labeled)
- `push` to `main`
- `workflow_dispatch` (manual)

## Why a PR can't test its own `ci.yml`

`pull_request_target` always uses the **workflow file from the base branch (`main`)**, not from the PR. We use it so that PRs from forks can access the warehouse secrets.

So the workflow file itself is the one thing a PR run does not test:

| Changed in the PR | Exercised by the PR's own CI run? |
| --- | --- |
| `macros/`, `integration_tests/`, `tox.ini`, `dev-requirements.txt` | Yes. The job checks out the PR's code (`github.event.pull_request.head.sha`). |
| `.github/workflows/ci.yml` (triggers, `with:` inputs, fork label gate) | **No.** `main`'s copy is used until the PR merges. |

A green check on a PR that edits `ci.yml` says nothing about those edits.

## Testing a `ci.yml` change before merging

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

### What didn't work

Opening a throwaway PR against a temporary base branch that contains the new `ci.yml` did not start a `pull_request_target` run. The cause is unknown, so don't rely on this approach.

## Verifying after merge

The `pull_request_target` behavior can only be fully checked once the change is on `main`. As of 2026-11-25 this was verified to work:

- A same-repo PR checks out the PR head, not `main`.
- A fork PR without the `ci:approve-public-fork-ci` label fails the `check-run-approval` job and skips the tests.
- Adding the label to a fork PR starts the tests, which check out the fork PR's head.
- Pushing new commits to a fork PR removes the label, so the gate fails again and no tests run until a maintainer re-applies it.

Re-run this checklist after any change to the triggers, the label gate, or the `ref` input.
