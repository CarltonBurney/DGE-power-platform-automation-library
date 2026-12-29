# SEC-01 — Microsoft 365 tenant posture and enterprise AI readiness

**SEC-01A:** Microsoft 365 tenant security and configuration evidence. **SEC-01B:** enterprise AI and Microsoft Copilot readiness. Both are tracks of the existing SEC-01 workflow, not additional counted portfolio candidates. This is a clean-room public development starter: no customer data or prior employer report; no live tenant queries have run.

## Before collection

Use the [authorization checklist](authorization-checklist.md). Confirm the tenant, scope, approved read-only roles, permissions, license coverage, retention and evidence owners. Do not assume a customer has authorized access merely because a credential works. The assessment does not authorize remediation.

## Microsoft references

- [Secure Score](https://learn.microsoft.com/en-us/microsoft-365/security/defender/microsoft-secure-score)
- [Microsoft 365 Lighthouse baselines](https://learn.microsoft.com/en-us/microsoft-365/lighthouse/m365-lighthouse-deploy-standard-tenant-configurations-overview)
- [Purview Compliance Manager](https://learn.microsoft.com/en-us/purview/compliance-manager-assessments)
- [Microsoft AI Readiness Assessment](https://learn.microsoft.com/en-us/assessments/94f1c697-9ba7-4d47-ad83-7c6bd94b1505)
- [Copilot readiness report](https://learn.microsoft.com/en-us/microsoft-365/admin/activity-reports/microsoft-365-copilot-readiness)
- [Copilot requirements](https://learn.microsoft.com/en-us/copilot/microsoft-365/microsoft-365-copilot-requirements)
- [SharePoint Copilot readiness](https://learn.microsoft.com/en-gb/microsoft-365/copilot/get-ready-copilot-sharepoint-advanced-management)
- [Purview DSPM](https://learn.microsoft.com/en-us/Purview/data-security-posture-management-learn-about)
- [AI adoption guidance](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ai/strategy/)

## Manual evidence collection

Start with the [control matrix](control-matrix.md). A read-only authorized reviewer uses the applicable admin portals to collect minimally necessary configuration metadata and records evidence references; do not fetch email/file content or prompts for this starter. Store raw evidence in restricted customer storage, not this repository or consumer AI prompts. Do not activate suggested policies, enable a feature, change licensing or deploy a Lighthouse baseline as part of assessment.

## Proposed read-only Graph collection

Use the tenant-specific approved connection and Microsoft Graph v1.0, one scope at a time. The following endpoints and least-privileged Graph permission names are documented; supported delegated roles, license prerequisites, tenant/cloud restrictions and consent still need verification before use.

| GET route | Permission | Interpretation |
|---|---|---|
| /security/secureScores?$top=1 | SecurityEvents.Read.All | Sort/check returned observation dates; score evidence only, not a complete posture review |
| /identity/conditionalAccess/policies | Policy.Read.All | Policy configuration metadata; a count is not proof of enforcement |
| /reports/authenticationMethods/userRegistrationDetails | AuditLog.Read.All | Registration report; excludes disabled users and does not prove MFA enforcement |

Sources: [Secure Scores API](https://learn.microsoft.com/en-us/graph/api/security-list-securescores), [Conditional Access policies API](https://learn.microsoft.com/en-us/graph/api/conditionalaccessroot-list-policies), [Registration details API](https://learn.microsoft.com/en-us/graph/api/authenticationmethodsroot-list-userregistrationdetails).

For automation, use a separate authorized connector or approved service component providing these read-only requests. Store secrets in approved credential mechanisms, never in flow expressions or GitHub. Validate tenant context before reading, follow documented pagination, handle throttling and partial results, and mark unavailable/403/206 responses unknown instead of failing security controls by assumption. Do not request write permissions. Portal-only evidence and broader workload controls remain human reviewed.

## Power Automate demo build

1. In a test environment create an unmanaged solution and manually triggered flow named SEC-01 Assessment Demo. Add a Compose named Assessment_Rows and supply the synthetic JSON array from [synthetic-assessment.json](fixtures/synthetic-assessment.json) (use json('...') in the expression editor if entering as a string).
2. Validate the row shape and allowed status values; pass/fail must have an evidence reference, not_applicable requires documented reviewer rationale, missing evidence is unknown. In this demo all data is synthetic and already normalized. Do not trust raw API values as pass/fail decisions.
3. Create four Filter array actions: Pass_Rows, Fail_Rows, Unknown_Rows and NA_Rows, From outputs('Assessment_Rows'), matching item()?['status'] to pass, fail, unknown and not_applicable respectively. Add a fifth Critical_Blockers filter with expression:
   
   ```
   and(equals(item()?['critical'],true),or(equals(item()?['status'],'fail'),equals(item()?['status'],'unknown')))
   ```
4. Add a Compose Report: total = length(outputs('Assessment_Rows')); each status count = length(body('Pass_Rows')) etc.; blockers = length(body('Critical_Blockers')); pilot_recommendation = if(greater(length(body('Critical_Blockers')),0),'HOLD','HUMAN_REVIEW'). Include all findings and data provenance. No automatic "ready" decision.
5. Run manually; verify eight rows, two pass, two fail, four unknown, zero not applicable, four critical blockers, HOLD. These are expected synthetic results, not real tenant evidence. No notification or tenant access in this demo.
6. In a later implementation, map sanitized Graph and portal evidence to reviewed control records, retain timestamps and per-tenant boundaries in restricted Dataverse or SharePoint and use Power BI for authorized reporting. Use a separate remediation-approval workflow (SEC-02), not automatic policy writes. Export and verify a native solution ZIP only from an actual Power Platform environment.

## Reusable assessment dashboard

[Power BI reporting starter](power-bi/README.md) includes a history CSV, Power Query validation and DAX measures to compare repeat assessment runs without rebuilding the report.

## PAIOS companion

Open the [PAIOS assistant](../../paios/README.md), attach this guide, the [specification](spec.json) and synthetic fixture. Ask it to interview the assessor one control at a time, separate facts from assumptions and identify missing evidence; use human review for any status or pilot recommendation. No credentials or actual tenant exports in public or unapproved AI conversations.

## Lab options

[Microsoft 365 Developer Program FAQ](https://learn.microsoft.com/en-us/office/developer-program/microsoft-365-developer-program-faq) and [sandbox setup](https://learn.microsoft.com/en-us/office/developer-program/microsoft-365-developer-program-get-started): eligible members may receive an E5 dev sandbox; qualification and billing-account verification required. Copilot add-on not assumed. [Power Apps Developer Plan](https://learn.microsoft.com/en-us/power-apps/maker/developer-plan) offers a development/testing environment subject to eligibility and current managed environment rules. Do not buy licenses without owner approval. A separately authorized test tenant is also acceptable. Real environment validation and connector testing are pending. 
