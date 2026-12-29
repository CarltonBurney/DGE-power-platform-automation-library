# DGE Power Platform Automation Library

**Maintainer:** Carlton J. Burney | Design Group Enterprises

A configurable portfolio of planned Power Automate solutions, Power Platform integrations, architecture and test evidence for MSPs, enterprise IT and business operations.

## Start here

| Project | Status |
|---|---|
| [MSP-01: SSL certificate monitor](workflows/ssl-certificate-monitor/README.md) | Build guide, shared specification and synthetic fixture; not yet exported or tested in Power Automate |
| [SEC-01: M365 tenant posture and AI readiness](workflows/m365-tenant-posture/README.md) | Build guide, authorization checklist, control matrix and synthetic fixture; live testing pending |
| [Portfolio catalog](docs/catalog.md) | 24 candidate workflows, including MSP-01 |
| [Publication standard](docs/release-standard.md) | Defined |

The [n8n companion library](https://github.com/CarltonBurney/DGE-n8n-automation-library) shares the same workflow IDs, business specifications, test cases and output contracts. Both libraries are independently deployable and do not depend on PAIOS core internals.

The earlier [Power Platform Automation Framework](https://github.com/CarltonBurney/power-platform-automation-framework) remains the architecture reference.

## ConnectWise Automate (MSP integration)

[Manual inventory export and proposed API polling guide](workflows/ssl-certificate-monitor/connectwise-automate.md). Includes a synthetic CSV staging template and PAIOS integration guidance. Live ConnectWise API polling is not yet implemented or tested.

## Repeatable Microsoft assessment dashboard

[Power BI reporting starter](workflows/m365-tenant-posture/power-bi/README.md) includes reusable model expressions, synthetic history and report layout with repeat assessment support. Native Power BI report creation and validation remain pending.

## PAIOS Workflow Assistant

[Try the public companion](paios/README.md) to recreate or configure a workflow, diagnose errors, and translate business logic between n8n and Power Automate. Includes a portable JSON instruction profile and illustrative troubleshooting session. It is a human-guided prototype, not the private PAIOS core or a live agent.

## Release status

No Power Automate solution ZIP is included in this initial commit. An actual solution must be created, tested and exported from an appropriately licensed Power Platform environment before being described as import-ready. No production deployment, customer data, credentials or measured ROI is claimed.

[GitHub](https://github.com/CarltonBurney) · [LinkedIn](https://www.linkedin.com/in/carlton-burney-342b6179)
