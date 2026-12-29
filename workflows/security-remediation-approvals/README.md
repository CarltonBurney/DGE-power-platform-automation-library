# SEC-02 — Security remediation approvals

Produces a review decision for a synthetic security change request. No remediation actions. **Public synthetic demonstration only.** No credentials, customer information, external messages, account modifications, security changes or external writes. No live platform integration or native solution import is claimed.

## Shared specification and fixture

- [spec.json](spec.json): first-match decision rules, input contract, output contract and integration boundary.
- [fixture.json](fixture.json): synthetic rows with independently specified expected routes.
- 9 fixture cases. Reject empty, malformed or duplicate-ID batches. An input status such as approved or verified stands for separately reviewed evidence; a real system must establish it through an authorized process, never trust an arbitrary user-supplied flag.

| Case | Expected route |
|---|---|
| DEMO-SEC-02-01 | HOLD_SCOPE |
| DEMO-SEC-02-02 | STOP_DENIED |
| DEMO-SEC-02-03 | HOLD_EVIDENCE |
| DEMO-SEC-02-04 | HOLD_EVIDENCE |
| DEMO-SEC-02-05 | HOLD_PLAN |
| DEMO-SEC-02-06 | HOLD_PLAN |
| DEMO-SEC-02-07 | REVIEW_HIGH_RISK |
| DEMO-SEC-02-08 | HOLD_APPROVAL |
| DEMO-SEC-02-09 | PLAN_CHANGE_REVIEW |

## Live integration (proposed, not implemented)

Use reviewed SEC-01 posture findings or another authorized finding register, and store evidence references privately. Power Automate Approvals and Dataverse are optional Microsoft integrations; n8n may use an approved review service and private store. Do not execute remediation, change Conditional Access, change firewall/policy or deem risk accepted. A future executor must recheck authenticated approver, exact action, scope, expiry, rollback and change window, with separate authorization and audit.

Keep per-client data isolated, never publish private evidence, and do not add write operations to this demo. Verify licensing, least-privilege authentication, schema, authorization, failure handling and retry/idempotency before implementing real operations.

## PAIOS assistance

Open [the public PAIOS companion](../../paios/README.md), supply spec.json, fixture.json and this guide, and ask: "Help me recreate SEC-02, one step at a time, using the synthetic fixture. Explain unexpected results using evidence, never enable external writes, and stop if authorization is unclear." Instructions are advisory, not runtime enforcement.

## Recreate the advisory demo in Power Automate

1. In your authorized development environment create an unmanaged solution and instant manually triggered cloud flow named DGE SEC-02 Demo.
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
      "evidence": {
        "type": "string"
      },
      "risk": {
        "type": "string"
      },
      "approval": {
        "type": "string"
      },
      "rollback": {
        "type": "string"
      },
      "test_plan": {
        "type": "string"
      }
    },
    "required": [
      "id",
      "scope",
      "evidence",
      "risk",
      "approval",
      "rollback",
      "test_plan"
    ]
  }
}
```

4. Add Filter array named Valid_Rows, From = body('Parse_Rows'), advanced expression (prefix @ if required by the designer):
```
and(not(empty(trim(coalesce(item()?['id'],'')))),contains(createArray('authorized','unknown'),coalesce(item()?['scope'],'')),contains(createArray('reviewed','unknown'),coalesce(item()?['evidence'],'')),contains(createArray('low','medium','high','unknown'),coalesce(item()?['risk'],'')),contains(createArray('approved','pending','denied'),coalesce(item()?['approval'],'')),contains(createArray('documented','missing'),coalesce(item()?['rollback'],'')),contains(createArray('documented','missing'),coalesce(item()?['test_plan'],'')))
```
5. Add Select ID_Keys, From = body('Parse_Rows'), map ID to item()?['id']. Add a Condition using:
```
and(greater(length(body('Parse_Rows')),0),equals(length(body('Valid_Rows')),length(body('Parse_Rows'))),equals(length(body('ID_Keys')),length(union(body('ID_Keys'),body('ID_Keys')))))
```
If false, terminate Failed before producing any result. The Parse JSON action must also fail on malformed types or missing required properties.
6. In the true branch, add Select named Advisory_Decisions, From = body('Parse_Rows'). Map id = item()?['id']; route and reason from the expressions below, external_writes = false (Boolean expression, not text). 
Route:
```
if(equals(item()?['scope'],'unknown'),'HOLD_SCOPE',if(equals(item()?['approval'],'denied'),'STOP_DENIED',if(equals(item()?['evidence'],'unknown'),'HOLD_EVIDENCE',if(equals(item()?['risk'],'unknown'),'HOLD_EVIDENCE',if(equals(item()?['rollback'],'missing'),'HOLD_PLAN',if(equals(item()?['test_plan'],'missing'),'HOLD_PLAN',if(equals(item()?['risk'],'high'),'REVIEW_HIGH_RISK',if(equals(item()?['approval'],'pending'),'HOLD_APPROVAL','PLAN_CHANGE_REVIEW'))))))))
```
Reason:
```
if(equals(item()?['scope'],'unknown'),'Tenant scope unconfirmed',if(equals(item()?['approval'],'denied'),'Change approval denied',if(equals(item()?['evidence'],'unknown'),'Finding evidence not reviewed',if(equals(item()?['risk'],'unknown'),'Change risk not assessed',if(equals(item()?['rollback'],'missing'),'Rollback plan required',if(equals(item()?['test_plan'],'missing'),'Validation plan required',if(equals(item()?['risk'],'high'),'High risk needs enhanced authorized review',if(equals(item()?['approval'],'pending'),'Wait for change approval','Prepare final human change review, not execution'))))))))
```
7. Run manually and compare the Select output against the fixture expected routes; no ticket updates, identity changes, security changes or notifications. Test empty array, duplicate IDs and missing or invalid values using test copies. Confirm the run stops before the Select result.
8. Only after runtime verification export the actual solution from Solutions and import into a clean authorized test environment. No native solution ZIP is included yet.

[power-automate-expressions.json](power-automate-expressions.json) is a reproducible designer configuration, not an import package. WDL expressions generated from the same ordered rules as n8n; Power Automate runtime verification remains pending.
