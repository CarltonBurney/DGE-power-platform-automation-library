# Reusable Power BI assessment reporting starter

A source-controlled model and report construction kit for SEC-01A (tenant posture) and SEC-01B (enterprise AI readiness). It is **not yet a native .pbix, .pbit or .pbip report**. Power BI Desktop authoring and runtime validation remain required. The CSV is synthetic only, and no real tenant data is collected.

## Build once; refresh per assessment run

```mermaid
flowchart LR
  A[Authorized tenant evidence] --> B[Power Automate normalize and human review]
  B --> C[Private append-only assessment history]
  C --> D[Power BI semantic model]
  D --> E[Current posture and AI readiness]
  D --> F[Historical trend and remediation queue]
```

1. Download [assessment-history.demo.csv](assessment-history.demo.csv). On Windows Power BI Desktop, create a blank report. In Power Query create a text parameter named AssessmentCsvPath holding the local CSV path. Add a blank query named Assessments, paste [Assessments.pq](Assessments.pq) into Advanced Editor, then Close & Apply. Validate types, errors and row counts.
2. Create each [DAX measure](measures.dax) individually in the Assessments table. Format the two ratios as percentages. Evidence coverage shows assessed pass/fail fraction; pass rate among reviewed controls excludes unknowns and is **not** Microsoft's Secure Score or a compliance rating.
3. Build the report pages below. Save a PBIX with demo data; then export a PBIT template without data or save a PBIP project for source control after validation. Never publish real tenant data in a portable demo.
4. For a real assessment, replace the CSV source with a customer-approved Dataverse table or secure SharePoint source. Require a validated control-policy catalog with one explicit record per expected control (uncollected items are unknown). The included 8-row gate is demo-version-specific; replace it with a reviewed expected-control-set comparison in production, not a hard-coded 8. Do not use the demo pilot result as an authorization decision.
5. Power Automate writes a new immutable snapshot after review, using tenant_id/run_id/control_id as idempotency key. Reject duplicates and partial/unapproved snapshots; do not overwrite previous findings. Keep one assessed_at and policy_version per tenant/run. Record the authorization and evidence index in protected storage. Rerun by creating a new run ID with the same control version. Treat a policy version change as a new comparison baseline.
6. Refresh in Desktop during lab tests. For service use, publish privately only after configuring approved workspace/license, credentials/gateway if needed, scheduled refresh, failure monitoring and tenant-specific access. Do not create a public publish-to-web link for client data. Prefer separate customer models/workspaces; if multi-tenant MSP reporting is needed, implement tenant mapping and row-level security, test each role and viewer, and restrict workspace admin/member access. Report slicers alone are not security boundaries.

## Report pages

| Page | Visuals | Filter behavior |
|---|---|---|
| Executive assessment | Tenant and run single-select slicers; cards for Passed, Failed, Unknown, Critical Blockers, Evidence Coverage, Pilot Recommendation; status bar by track | One tenant and run. No control/status slicers or cross-highlighting affecting the pilot gate. |
| Tenant posture | Matrix of control, status, evidence ref, note; count by status | Same tenant/run, track = posture |
| AI readiness | Matrix for AI controls; critical gaps; evidence coverage | Same tenant/run, track = ai_readiness |
| Improvement timeline | Line chart with assessed_at and Critical Blockers/Evidence Coverage; axis by date and run ID if dates repeat | One tenant and policy version; remove single-run filter for trend; never aggregate unrelated customers |
| Remediation review | Table of failed and unknown controls, critical indication, evidence reference | Separate human-reviewed SEC-02 change approval; no automated changes |

## Demo acceptance

24 data rows: DEMO-A run A-001 (8 controls, 2 pass, 2 fail, 4 unknown, 4 critical blockers); A-002 (8 controls, 5 pass, 0 fail, 3 unknown, 2 critical blockers); DEMO-B B-001 (8 controls, 4 pass, 2 fail, 2 unknown, 2 critical blockers). Expected gate HOLD for all three. Add a duplicated row or malformed status in a test copy and verify refresh stops. Confirm the two DEMO-A snapshots remain distinct and the second shows fewer blockers. Run only in a lab before using real evidence.

References: [Power BI projects](https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-overview) and [Power BI adoption templates guidance](https://learn.microsoft.com/en-us/power-bi/guidance/powerbi-adoption-roadmap-mentoring-and-user-enablement).

PAIOS helps the reviewer explain changes, identify missing evidence, prepare a remediation proposal and verify a repeat test; it does not approve deployment or accept risk automatically.
