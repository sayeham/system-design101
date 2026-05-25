# System Design 101

A portfolio-friendly collection of system design case studies for GitHub.

## Case studies

- [Agentic Workflow Platform for a SaaS Company](./saas-agentic-workflow/README.md)

## Design tools used

This repository uses common, GitHub-friendly architecture formats:

- **C4 Model / Structurizr DSL** for official architecture modeling.
- **Mermaid** for diagrams rendered directly by GitHub Markdown.
- **OpenAPI 3.1** for service API contracts.
- **AsyncAPI 3.0** for event-driven workflow contracts.
- **Architecture Decision Records (ADR)** for documenting trade-offs.

## Recommended folder convention

Each design should include:

- `README.md` — executive summary and quick navigation.
- `docs/architecture.md` — full system design write-up.
- `docs/adr/` — key decisions and trade-offs.
- `diagrams/` — Mermaid, Structurizr, and visual diagram files.
- `api/` — API and event contracts.
