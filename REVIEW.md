# Review rules

For anyone reviewing a pull request here, person or model. Review from the diff and the code, in a fresh session, without the author's explanation.

## What counts as Important

The worst outcome in this repo is an agent run that spends without a limit, or a public route that changes data without the operator key. Mark any change that could cause it Important, along with broken behavior, lost data, a leaked secret and a weakened check.

## Always check

- State-changing and paid routes check the operator key.
- Fetch tools keep the private-network (SSRF) block.
- Untrusted page text is escaped before it is shown and treated as data by the agent.
- SQL is parameterized.
- A change to `.github/`, `.claude/`, `scripts/check.sh` or a test that makes a check easier to pass is Important unless the pull request says why.
- New behavior and bug fixes come with a test that fails without the change.

## How to report

- Every finding names the file and line, and what goes wrong for whom. If you did not confirm it, say so.
- Style is a Nit, with at most five per review. Do not repeat a finding already answered.
- Skip `package-lock.json`.
