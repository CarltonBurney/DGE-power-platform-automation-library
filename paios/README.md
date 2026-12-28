# PAIOS Workflow Assistant — public companion

This bounded, portable instruction profile demonstrates one application of Personal AI Orchestration (PAIOS): helping a human recreate, configure, validate and troubleshoot a workflow. It is **not** the private PAIOS operating system, a hosted agent, or an autonomous execution engine. Version 0.1 is a prompt-based prototype; model behavior depends on the chosen assistant and has not been benchmarked.

## Use with an AI assistant

1. Open [assistant-profile.json](assistant-profile.json). Copy its instructions into a new conversation or your configurable assistant's instruction field (where allowed).
2. Provide the [workflow specification](../workflows/ssl-certificate-monitor/spec.yaml), [implementation guide](../workflows/ssl-certificate-monitor/README.md) and synthetic [test fixture](../workflows/ssl-certificate-monitor/fixtures/sample-certificates.json). Use attachments or paste text; a model may not have repository access.
3. Ask: `Recreate MSP-01 on Microsoft Power Automate using the shared specification. Lead me one step at a time, ask before changing anything, and start with the synthetic fixture.`
4. For troubleshooting, provide sanitized error messages and expected versus actual results. Use the [example](examples/ssl-troubleshooting.md) as a starting point.
5. Keep control of credentials and deployments in your own environment. Review proposed actions, execute approved steps, and record actual evidence before marking any test passed.

## Operating pattern

```mermaid
flowchart LR
  H[Human goal] --> P[PAIOS guidance profile]
  S[Workflow spec and fixture] --> P
  E[Sanitized error evidence] --> P
  P --> R[Proposed steps and tests]
  R --> G{Human approval}
  G -->|Approved| X[Human executes]
  G -->|Revise| H
  X --> E
```

The same approach works across both DGE repositories. It keeps business intent separate from vendor implementation. The companion does not require any PAIOS core access, connector permissions, API keys or model-specific integration. Do not attach former employer or customer data, secrets, or proprietary internal configuration.

## Status

Instruction profile and illustrative scenario supplied. No live AI-assisted deployment, independent model evaluation, or automated troubleshooting success has been claimed. The profile is intentionally advisory rather than enforced runtime policy; a human must verify and approve actions.
