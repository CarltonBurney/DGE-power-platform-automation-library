# MSP-04 — Employee onboarding

Evaluates only synthetic onboarding evidence. No provisioning or external writes. **Public synthetic demonstration only.** No credentials, customer information, external messages, account modifications, security changes or external writes. No live platform integration or native solution import is claimed.

## Shared specification and fixture

- [spec.json](spec.json): first-match decision rules, input contract, output contract and integration boundary.
- [fixture.json](fixture.json): synthetic rows with independently specified expected routes.
- 8 fixture cases. Reject empty, malformed or duplicate-ID batches. An input status such as approved or verified stands for separately reviewed evidence; a real system must establish it through an authorized process, never trust an arbitrary user-supplied flag.

| Case | Expected route |
|---|---|
| DEMO-MSP-04-01 | HOLD_SCOPE |
| DEMO-MSP-04-02 | STOP_DENIED |
| DEMO-MSP-04-03 | HOLD_EVIDENCE |
| DEMO-MSP-04-04 | HOLD_APPROVAL |
| DEMO-MSP-04-05 | HOLD_EVIDENCE |
| DEMO-MSP-04-06 | REVIEW_PRIVILEGED |
| DEMO-MSP-04-07 | REVIEW_CUSTOM |
| DEMO-MSP-04-08 | PLAN_STANDARD |

## Live integration (proposed, not implemented)

Stage a verified HR record and manager approval from a scoped HR system, a signed review record, or manual intake. Microsoft path: Entra identity, SharePoint/Dataverse and approvals; alternative path: approved identity provider and configurable private store. The demo creates no users, groups, mailboxes, licenses, passwords or privileged grants. A later provisioning adapter must independently verify approvals, separation of duties, unique identity, role mapping and rollback/disable policy.

Keep per-client data isolated, never publish private evidence, and do not add write operations to this demo. Verify licensing, least-privilege authentication, schema, authorization, failure handling and retry/idempotency before implementing real operations.

## PAIOS assistance

Open [the public PAIOS companion](../../paios/README.md), supply spec.json, fixture.json and this guide, and ask: "Help me recreate MSP-04, one step at a time, using the synthetic fixture. Explain unexpected results using evidence, never enable external writes, and stop if authorization is unclear." Instructions are advisory, not runtime enforcement.

## Recreate the advisory demo in Power Automate

1. In your authorized development environment create an unmanaged solution and instant manually triggered cloud flow named DGE MSP-04 Demo.
2. Add Compose named Fixture_Rows. Paste only the rows array from [fixture.json](fixture.json) into the expression editor using json('...') with the JSON array inside single quotes. Do not include the expected array.
3. Add Parse JSON named Parse_Rows, Content = outputs('Fixture_Rows'), schema below (also in power-automate-expressions.json).
   
```json
{
  "type": "array",
  "items": {
    "type": "object",
    "properties": {
      "id": {
        "type": "string"
      },
      "scope": {
        "type": "string"
      },
      "hr_record": {
        "type": "string"
      },
      "manager_approval": {
        "type": "string"
      },
      "access_profile": {
        "type": "string"
      },
      "privileged": {
        "type": "string"
      }
    },
    "required": [
      "id",
      "scope",
      "hr_record",
      "manager_approval",
      "access_profile",
      "privileged"
    ]
  }
}
```

4. Add Filter array named Valid_Rows, From = body('Parse_Rows'), advanced expression (prefix @ if required by the designer):
```
and(not(empty(trim(coalesce(item()?['id'],'')))),contains(createArray('authorized','unknown'),coalesce(item()?['scope'],'')),contains(createArray('verified','unknown'),coalesce(item()?['hr_record'],'')),contains(createArray('approved','pending','denied'),coalesce(item()?['manager_approval'],'')),contains(createArray('standard','custom'),coalesce(item()?['access_profile'],'')),contains(createArray('yes','no','unknown'),coalesce(item()?['privileged'],'')))
```
5. Add Select ID_Keys, From = body('Parse_Rows'), map ID to item()?['id']. Add a Condition using:
```
and(greater(length(body('Parse_Rows')),0),equals(length(body('Valid_Rows')),length(body('Parse_Rows'))),equals(length(body('ID_Keys')),length(union(body('ID_Keys'),body('ID_Keys')))))
```
If false, terminate Failed before producing any result. The Parse JSON action must also fail on malformed types or missing required properties.
6. In the true branch, add Select named Advisory_Decisions, From = body('Parse_Rows'). Map id = item()?['id']; route and reason from the expressions below, external_writes = false (Boolean expression, not text). 
Route:
```
if(equals(item()?['scope'],'unknown'),'HOLD_SCOPE',if(equals(item()?['manager_approval'],'denied'),'STOP_DENIED',if(equals(item()?['hr_record'],'unknown'),'HOLD_EVIDENCE',if(equals(item()?['manager_approval'],'pending'),'HOLD_APPROVAL',if(equals(item()?['privileged'],'unknown'),'HOLD_EVIDENCE',if(equals(item()?['privileged'],'yes'),'REVIEW_PRIVILEGED',if(equals(item()?['access_profile'],'custom'),'REVIEW_CUSTOM','PLAN_STANDARD')))))))
```
Reason:
```
if(equals(item()?['scope'],'unknown'),'Employer scope unconfirmed',if(equals(item()?['manager_approval'],'denied'),'Manager approval denied',if(equals(item()?['hr_record'],'unknown'),'HR record not verified',if(equals(item()?['manager_approval'],'pending'),'Wait for manager review',if(equals(item()?['privileged'],'unknown'),'Privilege intent unconfirmed',if(equals(item()?['privileged'],'yes'),'Privileged access requires security review',if(equals(item()?['access_profile'],'custom'),'Custom role mapping requires human review','Prepare standard onboarding checklist for human review')))))))
```
7. Run manually and compare the Select output against the fixture expected routes; no ticket updates, identity changes, security changes or notifications. Test empty array, duplicate IDs and missing or invalid values using test copies. Confirm the run stops before the Select result.
8. Only after runtime verification export the actual solution from Solutions and import into a clean authorized test environment. No native solution ZIP is included yet.

[power-automate-expressions.json](power-automate-expressions.json) is a reproducible designer configuration, not an import package. WDL expressions generated from the same ordered rules as n8n; Power Automate runtime verification remains pending.
