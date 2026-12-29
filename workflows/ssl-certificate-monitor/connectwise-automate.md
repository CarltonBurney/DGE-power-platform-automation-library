# ConnectWise Automate integration — MSP-01
     
**Status:** Manual inventory-to-bulk-load pattern described by the maintainer from his prior MSP experience. This guide is a generic reconstruction, not a copy of an employer procedure. The API integration is a proposed design and has not been exercised against a ConnectWise tenant. No former employer or customer data is included.

ConnectWise Automate (RMM) supplies inventory and client/location context. The SSL monitor independently checks the configured HTTPS endpoints. ConnectWise PSA (formerly Manage) is a separate, optional ticketing integration.

## Option A — manual inventory and bulk load

1. In the authorized Automate control center or web client, select the approved client/location scope. Use the available computer/network device inventories, saved searches, reports or vetted custom endpoint fields. Record the hostname/address and client/location/asset IDs for each candidate. Menu names and export support vary by version and permissions.
2. Export supported search/report results or copy the selected records into a local CSV or Excel table. Confirm actual HTTPS/TLS DNS names (e.g., a web portal or VPN gateway); an agent computer name or IP address alone does not establish the public certificate hostname. Do not automatically turn all managed computers into scan targets.
3. Map the exported columns to the DGE staging format in [sample-connectwise-inventory.csv](fixtures/sample-connectwise-inventory.csv). This is a synthetic DGE template, **not** a native Automate export schema. Set approved only after the authorized owner confirms the hostname, tenant/location, reachability and purpose. Mark retired endpoints disabled.
4. Review rows; retain only approved and enabled records with supported port 443. Lowercase hostnames, remove a trailing DNS dot, reject URL paths, IP literals, wildcards, empty and malformed names. Deduplicate within the same client/location while maintaining asset relationships. Do not combine different tenants' reports.
5. Partition into separate approved lists per client/location as appropriate. The synthetic file should select only portal.example.invalid and vpn.example.invalid for DEMO-01; they are fictional names for demonstration, not scan targets.
6. For each real authorized list of 1–10 public DNS hostnames, configure the shared TLS probe's MONITOR_DOMAINS environment setting in its hosting environment and restart/redeploy the probe with that setting. Point the Power Automate flow at the approved authenticated HTTPS probe, then run manually. Keep the CSV securely outside GitHub. The current starter has a static operator-configured allowlist: it does not directly import CSV, accept arbitrary target URLs, dynamically reload inventory, or carry client IDs in its report. Maintain the mapping privately and label each run with its client/location.
7. Validate the results and review errors. Do not activate a schedule until scope, output and authorization have been verified. Never bypass certificate validation.

## Option B — scheduled ConnectWise Automate inventory poll (proposed)

```mermaid
flowchart LR
  A[Automate inventory] --> B[Read-only retrieval]
  B --> C[Map and validate candidates]
  C --> D{Human approves changes}
  D -->|Approved| E[Per-client allowlist]
  D -->|Reject| F[Keep last approved list]
  E --> G[SSL probe and report]
  G -. future .-> H[ConnectWise PSA ticket]
```

### Prerequisites

- Authorized test tenant, installed Automate version and hosted/on-premises details.
- Approved access to the Automate-specific API documentation in the [ConnectWise Developer Network](https://developer.connectwise.com/). The [Getting Started guide](https://developer.connectwise.com/Best_Practices/Getting_Started) describes registration and API access. Confirm the documented inventory resource, authentication mechanism, permission model, response schema, page limits and rate limits for that deployment before building. Do not substitute PSA endpoints/credentials or invent Automate route names.
- Read-only integration identity, approved client/location scope, credential storage, secure HTTPS, and private staging storage. Do not log credentials or publish customer addresses.

### Build sequence (Power Automate)

1. Add a separate scheduled solution-aware cloud flow: Recurrence -> HTTP action or authorized custom connector -> pagination as documented -> Parse JSON -> Select -> Filter array -> private staging destination.
2. Store configuration in solution environment variables and secrets in approved credential/connection mechanisms. Verify connector licensing, network accessibility and data-loss-prevention policy.
3. Use Scopes and run-after conditions to distinguish complete retrieval from failed authorization, timeout or partial-page failure. Record sanitized counts/errors. Stage only validated candidate changes for human review.
4. Map returned fields to the DGE staging format using a version-specific mapping reviewed against real sanitized sample responses. Reject unknown client/location, unsupported ports, malformed or unapproved hostnames. Compare proposed additions, removals and changes against the last approved inventory; never infer authorization from a record's presence.
5. Human approves changes. Preserve last approved list if retrieval or review fails; flag stale inventory for investigation. Do not silently delete targets after an empty/partial response.
6. The current probe requires manual deployment of the updated static allowlist (maximum ten per instance). **Future extension:** approved versioned per-client inventory, bounded queues and isolated probe workers with destination/network policy, per-tenant reports and secure rollout/rollback. Do not directly feed untrusted API data into outbound requests. No automatic allowlist publication is implemented in this starter.
7. Test one approved client in a test environment before enabling any schedule.

## Acceptance tests before release

| Case | Expected |
|---|---|
| Synthetic CSV fixture | Exactly two eligible records from DEMO-01 |
| Duplicate hostname | Collapse only within its authorized scope, retain asset mapping |
| New candidate / unapproved or disabled row | Excluded from active allowlist |
| API 401/403, rate limit, partial pagination, empty/unexpected result | Visible failure or review; keep last approved inventory |
| Private/internal destination or unsupported port | Reject for current public-HTTPS starter; separate authorized design required |
| Certificate check fails | ERROR, never OK |
| Client report | No cross-client data leakage; retain owner mapping privately |
| Scheduling or ticketing | Disabled until explicit authorization and runtime tests |

## Troubleshoot with PAIOS

Open the [PAIOS Workflow Assistant](../../paios/README.md) and supply this guide, the shared spec and synthetic CSV. Ask: "Help me map my authorized Automate inventory to MSP-01 on Power Automate. Lead me one step at a time. Use sanitized fields only, distinguish API inventory failure from TLS probe failure, and do not change the active allowlist without my approval." For API difficulties, provide sanitized HTTP status, platform version, field names and expected/actual record counts; never supply secrets.

Optional PSA ticketing is architecturally separate and not implemented. Design ticket routing by approved client, alert deduplication, severity, and escalation only after the monitor and inventory integration are validated.
