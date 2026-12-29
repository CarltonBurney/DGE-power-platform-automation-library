# MSP-01: SSL certificate monitor — Power Automate build guide

This is a source-controlled configuration guide, not an exported Power Automate solution. The companion [n8n project](https://github.com/CarltonBurney/DGE-n8n-automation-library/tree/main/workflows/ssl-certificate-monitor) contains the TLS probe and the matching synthetic input and report implementation.

## Create the demo cloud flow

1. Open Power Automate in a developer/test environment. Create an unmanaged solution named DGE SSL Monitor, publisher prefix dge.
2. Add an instant cloud flow triggered manually. Name it MSP-01 SSL Monitor Demo.
3. Add a Compose action named Certificate_Records. Enter the JSON array in [sample-certificates.json](fixtures/sample-certificates.json) as an array using the expression editor with json('...') and the file contents inside quotes.
4. Add Data Operation - Select named Classify. Set From to outputs('Certificate_Records'). Map domain, days_left, expiry, error and status. The status expression below uses integer days_left (or null); reject malformed records before using it for real data. Use item()?['error'] for input error and map expiry and days_left without substituting fictional values.

```
if(or(not(empty(item()?['error'])),equals(item()?['days_left'],null)),'ERROR',
if(less(item()?['days_left'],0),'EXPIRED',
if(lessOrEquals(item()?['days_left'],7),'CRITICAL',
if(lessOrEquals(item()?['days_left'],30),'WARNING',
if(lessOrEquals(item()?['days_left'],60),'INFO','OK')))))
```

5. Add six Filter array actions (Expired, Critical, Warning, Info, OK, Error). Set From to body('Classify'); for each, use equals(item()?['status'],'EXPIRED') etc. Add an Alerts filter with this condition:

```
contains(createArray('EXPIRED','CRITICAL','WARNING','ERROR'),item()?['status'])
```

6. Add a Compose named Report, with generated_at = utcNow(), total = length(body('Classify')), counts from lengths of the six filter arrays, alerts = body('Alerts'), and results = body('Classify'). For the demo, the output should contain six records, one of each status and four alerts.
7. Run manually. Inspect the output and record non-sensitive test evidence.

No email, ticket, or notification is sent by the demo.

## Live integration

- Deploy the shared read-only probe behind an authorized, authenticated HTTPS endpoint. The n8n local Docker probe intentionally does not expose its HTTP service publicly.
- Set endpoint and schedule as solution environment variables; configure HTTP authentication using authorized credentials rather than embedding secrets.
- Replace the fixture Compose with response results from the HTTP probe, validate shape and types, and stop with an auditable error if the request fails or data is malformed.
- Optionally add Teams or email notifications after a reviewed alerts filter. Deduplicate notifications before turning them on.
- The probe's verified TLS handshake can fail for expired/untrusted certificates; report that as ERROR, never as OK.

## ConnectWise Automate inventory

See the [manual bulk-load and proposed API integration guide](connectwise-automate.md) for authorized endpoint extraction, staging, review, and per-client allowlists. The present probe does not automatically import inventory or poll ConnectWise APIs.

## Acceptance

Use the shared specification, six sample records, threshold boundary tests and connector-error test. Expected report contract: generated_at, total, counts, alerts and results. Credentials and real customer records must remain outside the repository.

## Packaging

Create and test the actual solution in Power Automate, then export from Solutions. Verify an import into a clean environment before publishing a versioned ZIP. This build guide does not substitute for that export.

Documentation: https://learn.microsoft.com/en-us/power-automate/create-flow-solution
