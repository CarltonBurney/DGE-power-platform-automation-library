# MSP-05 — Password reset approval triage

Evaluates synthetic password-reset cases and routes them to human review. Never resets an account. **Public synthetic demonstration only.** No credentials, customer information, external messages, account modifications, security changes or external writes. No live platform integration or native solution import is claimed.

## Shared specification and fixture

- [spec.json](spec.json): first-match decision rules, input contract, output contract and integration boundary.
- [fixture.json](fixture.json): synthetic rows with independently specified expected routes.
- 10 fixture cases. Reject empty, malformed or duplicate-ID batches. An input status such as approved or verified stands for separately reviewed evidence; a real system must establish it through an authorized process, never trust an arbitrary user-supplied flag.

| Case | Expected route |
|---|---|
| DEMO-MSP-05-01 | HOLD_SCOPE |
| DEMO-MSP-05-02 | STOP_IDENTITY |
| DEMO-MSP-05-03 | STOP_DENIED |
| DEMO-MSP-05-04 | HOLD_VERIFICATION |
| DEMO-MSP-05-05 | HOLD_EVIDENCE |
| DEMO-MSP-05-06 | REVIEW_PRIVILEGED |
| DEMO-MSP-05-07 | REVIEW_SECURITY |
| DEMO-MSP-05-08 | HOLD_EVIDENCE |
| DEMO-MSP-05-09 | HOLD_APPROVAL |
| DEMO-MSP-05-10 | REFER_APPROVED_RESET_CHANNEL |

## Live integration (proposed, not implemented)

Use a customer's approved identity verification and account-recovery channel (e.g., authorized Microsoft Entra self-service password reset or another approved identity provider). The workflow receives reviewed evidence status only; a form checkbox or AI statement is not identity proof. No passwords, recovery codes, tokens, reset links, temporary credentials, API reset calls or MFA bypass. A real reset mechanism belongs in the authorized identity provider; privileged accounts follow a separate verified procedure.

Keep per-client data isolated, never publish private evidence, and do not add write operations to this demo. Verify licensing, least-privilege authentication, schema, authorization, failure handling and retry/idempotency before implementing real operations.

## PAIOS assistance

Open [the public PAIOS companion](../../paios/README.md), supply spec.json, fixture.json and this guide, and ask: "Help me recreate MSP-05, one step at a time, using the synthetic fixture. Explain unexpected results using evidence, never enable external writes, and stop if authorization is unclear." Instructions are advisory, not runtime enforcement.

## Recreate the advisory demo in Power Automate

1. In your authorized development environment create an unmanaged solution and instant manually triggered cloud flow named DGE MSP-05 Demo.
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
      "identity": {
        "type": "string"
      },
      "privileged": {
        "type": "string"
      },
      "risk": {
        "type": "string"
      },
      "approval": {
        "type": "string"
      }
    },
    "required": [
      "id",
      "scope",
      "identity",
      "privileged",
      "risk",
      "approval"
    ]
  }
}
```

4. Add Filter array named Valid_Rows, From = body('Parse_Rows'), advanced expression (prefix @ if required by the designer):
```
and(not(empty(trim(coalesce(item()?['id'],'')))),contains(createArray('authorized','unknown'),coalesce(item()?['scope'],'')),contains(createArray('verified','failed','unknown'),coalesce(item()?['identity'],'')),contains(createArray('yes','no','unknown'),coalesce(item()?['privileged'],'')),contains(createArray('clear','elevated','unknown'),coalesce(item()?['risk'],'')),contains(createArray('approved','pending','denied'),coalesce(item()?['approval'],'')))
```
5. Add Select ID_Keys, From = body('Parse_Rows'), map ID to item()?['id']. Add a Condition using:
```
and(greater(length(body('Parse_Rows')),0),equals(length(body('Valid_Rows')),length(body('Parse_Rows'))),equals(length(body('ID_Keys')),length(union(body('ID_Keys'),body('ID_Keys')))))
```
If false, terminate Failed before producing any result. The Parse JSON action must also fail on malformed types or missing required properties.
6. In the true branch, add Select named Advisory_Decisions, From = body('Parse_Rows'). Map id = item()?['id']; route and reason from the expressions below, external_writes = false (Boolean expression, not text). 
Route:
```
if(equals(item()?['scope'],'unknown'),'HOLD_SCOPE',if(equals(item()?['identity'],'failed'),'STOP_IDENTITY',if(equals(item()?['approval'],'denied'),'STOP_DENIED',if(equals(item()?['identity'],'unknown'),'HOLD_VERIFICATION',if(equals(item()?['privileged'],'unknown'),'HOLD_EVIDENCE',if(equals(item()?['privileged'],'yes'),'REVIEW_PRIVILEGED',if(equals(item()?['risk'],'elevated'),'REVIEW_SECURITY',if(equals(item()?['risk'],'unknown'),'HOLD_EVIDENCE',if(equals(item()?['approval'],'pending'),'HOLD_APPROVAL','REFER_APPROVED_RESET_CHANNEL')))))))))
```
Reason:
```
if(equals(item()?['scope'],'unknown'),'Account scope unconfirmed',if(equals(item()?['identity'],'failed'),'Identity verification failed',if(equals(item()?['approval'],'denied'),'Reset approval denied',if(equals(item()?['identity'],'unknown'),'Use approved identity verification',if(equals(item()?['privileged'],'unknown'),'Privilege status unconfirmed',if(equals(item()?['privileged'],'yes'),'Privileged account requires separate procedure',if(equals(item()?['risk'],'elevated'),'Elevated reset risk',if(equals(item()?['risk'],'unknown'),'Risk not evaluated',if(equals(item()?['approval'],'pending'),'Wait for approved review','Refer to authorized reset or self-service process, not automatic reset')))))))))
```
7. Run manually and compare the Select output against the fixture expected routes; no ticket updates, identity changes, security changes or notifications. Test empty array, duplicate IDs and missing or invalid values using test copies. Confirm the run stops before the Select result.
8. Only after runtime verification export the actual solution from Solutions and import into a clean authorized test environment. No native solution ZIP is included yet.

[power-automate-expressions.json](power-automate-expressions.json) is a reproducible designer configuration, not an import package. WDL expressions generated from the same ordered rules as n8n; Power Automate runtime verification remains pending.
