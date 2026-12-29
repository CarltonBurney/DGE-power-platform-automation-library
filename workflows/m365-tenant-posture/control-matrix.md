# Assessment control matrix — DGE starter

Original DGE control prompts, not verbatim Microsoft questionnaires, not a compliance certification. Customize after reviewing original documentation and licensing. For each control, record scope, evidence age, source, owner, status and remediation suggestion.

| Track | Control family | Evidence / source | Interpretation |
|---|---|---|---|
| Posture | Identity and MFA | Entra authentication methods registration, Conditional Access policy review and scoped validation | Registration is not enforcement; review exceptions, emergency accounts and policy coverage |
| Posture | Privileged access | Entra roles and PIM configuration where licensed | Review least privilege and standing privileged access |
| Posture | Overall security | Defender Secure Score | Compare relevant improvements; never treat score as incident absence or compliance |
| Posture | Endpoint management | Intune compliance/configuration and Defender status | Evidence must cover intended devices; unavailable signals are unknown |
| Posture | Email security | Exchange/Defender email protection, authentication configuration | Review applicable protection and domain records |
| Posture | Collaboration | SharePoint/OneDrive/Teams sharing and guest settings | Review access exposure and owner-approved exceptions |
| Posture | Compliance | Purview Compliance Manager, sensitivity labels, DLP, audit, retention | Validate actual coverage; a documented policy does not prove effective enforcement |
| Posture | MSP baseline | Microsoft 365 Lighthouse deployment plan, if eligible | Compare existing tasks read-only; no assignment or deployment |
| AI readiness | Strategy | Sponsor, criteria, pilot users, use cases and value measures | Validate accountable owners |
| AI readiness | Governance | AI inventory, acceptable use, security controls, human escalation | Approvals must be documented |
| AI readiness | Data foundations | SharePoint Advanced Management / Purview DSPM results | Identify and prioritize oversharing; do not assume clean results without evidence |
| AI readiness | Copilot rollout | Microsoft Copilot readiness report and requirements | Verify licenses, app requirements, identity and mailbox where applicable |
| AI readiness | People and experience | Training/support plan, adoption feedback, accessibility | Evaluate pilot readiness |
| AI readiness | Infrastructure | Network, data boundaries, approved integrations, operational owners | Verify workload-specific prerequisites |
| AI readiness | Model and agent management | Model/tool register, tool permissions, approval gates, monitoring and lifecycle | Check intended agent capabilities and changes; human validates recommendations |

Readiness is not equivalent to a high Secure Score or license eligibility. Critical unresolved access, governance or oversharing items block a ready recommendation under this DGE starter policy.
