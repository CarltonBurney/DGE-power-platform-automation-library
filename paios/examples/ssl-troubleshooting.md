# Illustrative troubleshooting session: MSP-01

**Target:** Microsoft Power Automate · **Mode:** troubleshoot · **Environment:** offline demo

## Human request

> My certificate monitor marks a 7-day certificate as warning instead of critical. Help me recreate the issue and correct it without touching production.

## Example assistant response (illustrative, not a recorded model run)

1. Confirm the test is using synthetic fixture data and the report's computed days remaining are exactly 7.
2. Inspect the classification condition. The shared specification makes 7 days inclusive in the critical band. Check that expired is evaluated first, then critical (days <= 7), then warning (days <= 30), then info (days <= 60), then OK. A probe error must remain an error.
3. Proposed change: adjust the relevant condition and keep its ordering; do not change TLS trust or live configuration. Review the corresponding Condition action and expression in the solution designer.
4. Approval: ask the human to review and apply the minimal change to a test copy.
5. Verify boundary cases -1, 0, 7, 8, 30, 31, 60, 61 and a probe error against the shared specification; use the implementation guide to resolve the 0-day case from the actual expiration timestamp. Confirm no external notification occurs.
6. Rollback: restore the previous expression or version of the test workflow.

**Verification status:** illustrative only; no runtime test performed by this assistant. Record the actual test results with date, platform version and change reference.

## Next human action

Share the sanitized condition or expression and observed fixture report. Do not include credentials.
