# MSP-02 — ConnectWise ticket triage

Routes sanitized synthetic tickets for human review; never interprets customer text as instructions. **Public synthetic demonstration only.** No credentials, customer information, external messages, account modifications, security changes or external writes. No live platform integration or native solution import is claimed.

## Shared specification and fixture

- [spec.json](spec.json): first-match decision rules, input contract, output contract and integration boundary.
- [fixture.json](fixture.json): synthetic rows with independently specified expected routes.
- 8 fixture cases. Reject empty, malformed or duplicate-ID batches. An input status such as approved or verified stands for separately reviewed evidence; a real system must establish it through an authorized process, never trust an arbitrary user-supplied flag.

| Case | Expected route |
|---|---|
| DEMO-MSP-02-01 | HOLD_SCOPE |
| DEMO-MSP-02-02 | ESCALATE_URGENT |
| DEMO-MSP-02-03 | ESCALATE_URGENT |
| DEMO-MSP-02-04 | HOLD_EVIDENCE |
| DEMO-MSP-02-05 | QUEUE_IDENTITY |
| DEMO-MSP-02-06 | QUEUE_NETWORK |
| DEMO-MSP-02-07 | QUEUE_APPLICATION |
| DEMO-MSP-02-08 | QUEUE_GENERAL |

## Live integration (proposed, not implemented)

Use the customer's authorized ConnectWise PSA ticket inventory, not ConnectWise Automate device inventory, for ticket intake; verify PSA API documentation, tenant credentials, queue mappings and current plan. A read-only connector can stage sanitized ticket IDs, client scope, declared impact, priority, and category. Use Automate only as optional authorized asset context. Do not create/update/close tickets or send messages from this demo. An approved future write adapter must verify tenant ownership, queue mappings, duplicate events and human approval.

Keep per-client data isolated, never publish private evidence, and do not add write operations to this demo. Verify licensing, least-privilege authentication, schema, authorization, failure handling and retry/idempotency before implementing real operations.

## PAIOS assistance

Open [the public PAIOS companion](../../paios/README.md), supply spec.json, fixture.json and this guide, and ask: "Help me recreate MSP-02, one step at a time, using the synthetic fixture. Explain unexpected results using evidence, never enable external writes, and stop if authorization is unclear." Instructions are advisory, not runtime enforcement.

## Recreate the advisory demo in Power Automate

1. In your authorized development environment create an unmanaged solution and instant manually triggered cloud flow named DGE MSP-02 Demo.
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
      "impact": {
        "type": "string"
      },
      "priority": {
        "type": "string"
      },
      "category": {
        "type": "string"
      }
    },
    "required": [
      "id",
      "scope",
      "impact",
      "priority",
      "category"
    ]
  }
}
```

4. Add Filter array named Valid_Rows, From = body('Parse_Rows'), advanced expression (prefix @ if required by the designer):
```
and(not(empty(trim(coalesce(item()?['id'],'')))),contains(createArray('authorized','unknown'),coalesce(item()?['scope'],'')),contains(createArray('critical','normal','unknown'),coalesce(item()?['impact'],'')),contains(createArray('p1','p2','p3','p4'),coalesce(item()?['priority'],'')),contains(createArray('identity','network','application','other'),coalesce(item()?['category'],'')))
```
5. Add Select ID_Keys, From = body('Parse_Rows'), map ID to item()?['id']. Add a Condition using:
```
and(greater(length(body('Parse_Rows')),0),equals(length(body('Valid_Rows')),length(body('Parse_Rows'))),equals(length(body('ID_Keys')),length(union(body('ID_Keys'),body('ID_Keys')))))
```
If false, terminate Failed before producing any result. The Parse JSON action must also fail on malformed types or missing required properties.
6. In the true branch, add Select named Advisory_Decisions, From = body('Parse_Rows'). Map id = item()?['id']; route and reason from the expressions below, external_writes = false (Boolean expression, not text). 
Route:
```
if(equals(item()?['scope'],'unknown'),'HOLD_SCOPE',if(equals(item()?['impact'],'critical'),'ESCALATE_URGENT',if(equals(item()?['priority'],'p1'),'ESCALATE_URGENT',if(equals(item()?['impact'],'unknown'),'HOLD_EVIDENCE',if(equals(item()?['category'],'identity'),'QUEUE_IDENTITY',if(equals(item()?['category'],'network'),'QUEUE_NETWORK',if(equals(item()?['category'],'application'),'QUEUE_APPLICATION','QUEUE_GENERAL')))))))
```
Reason:
```
if(equals(item()?['scope'],'unknown'),'Client authorization unconfirmed',if(equals(item()?['impact'],'critical'),'Potential critical service impact',if(equals(item()?['priority'],'p1'),'Priority one requires urgent human review',if(equals(item()?['impact'],'unknown'),'Impact requires clarification',if(equals(item()?['category'],'identity'),'Identity support review',if(equals(item()?['category'],'network'),'Network support review',if(equals(item()?['category'],'application'),'Application support review','General support review')))))))
```
7. Run manually and compare the Select output against the fixture expected routes; no ticket updates, identity changes, security changes or notifications. Test empty array, duplicate IDs and missing or invalid values using test copies. Confirm the run stops before the Select result.
8. Only after runtime verification export the actual solution from Solutions and import into a clean authorized test environment. No native solution ZIP is included yet.

[power-automate-expressions.json](power-automate-expressions.json) is a reproducible designer configuration, not an import package. WDL expressions generated from the same ordered rules as n8n; Power Automate runtime verification remains pending.
