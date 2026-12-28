# Solution publication standard

1. Preserve the paired workflow ID, business specification, input/output contract and acceptance tests.
2. Build in a dedicated development environment using synthetic data and solution-aware cloud flows.
3. Configure connection references, environment variables and any required Dataverse components. Never include client secrets or tenant identifiers.
4. Test positive paths, thresholds, malformed inputs, connector failures, access denials and human approval gates. Save non-sensitive execution evidence.
5. Export an unmanaged solution for technical evaluation only after verifying portability. Export a managed solution for controlled deployment when appropriate.
6. Import into a clean test environment, configure authorized connections, and verify flows remain inactive until reviewed.
7. Version the export and document connector licensing and backend dependencies; add release notes and validation evidence.
8. Include no client data, proprietary employer material or PAIOS core code.

Microsoft reference: https://learn.microsoft.com/en-us/power-automate/export-flow-solution and https://learn.microsoft.com/en-us/power-automate/import-flow-solution
