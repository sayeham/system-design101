# Agentic Workflow Platform for a SaaS Company

## Problem statement

Design a multi-tenant SaaS platform that lets business users create, run, monitor, and audit agentic AI workflows. A workflow can use LLMs, tools, retrieval, approvals, background jobs, and integrations such as Slack, Gmail, Jira, Salesforce, GitHub, or internal APIs.

Example workflows:

- Customer support ticket triage and draft response generation.
- Sales account research and CRM enrichment.
- Engineering incident investigation assistant.
- Finance invoice extraction with human approval.
- Marketing campaign content generation with brand checks.

## Goals

- Support multiple tenant companies with strict data isolation.
- Let users build reusable workflow templates and run them on demand or on schedules.
- Orchestrate multi-step agent tasks with tool calls, retries, approvals, and audit trails.
- Provide observability for token usage, latency, failures, and workflow quality.
- Keep human-in-the-loop control for high-risk actions.
- Integrate with enterprise identity, billing, RBAC, and compliance controls.

## Non-goals

- Building a foundation model from scratch.
- Replacing every SaaS integration with a custom connector on day one.
- Guaranteeing fully autonomous execution for all workflows without approvals.

## Quick architecture

```mermaid
flowchart LR
    User[Business User] --> Web[Web App]
    Admin[Company Admin] --> Web
    Web --> API[API Gateway / BFF]
    API --> Auth[Identity + RBAC]
    API --> Workflow[Workflow Service]
    API --> Catalog[Agent Template Catalog]
    Workflow --> Orchestrator[Agent Orchestrator]
    Orchestrator --> Queue[(Event Bus / Job Queue)]
    Queue --> Workers[Agent Worker Pool]
    Workers --> LLM[LLM Gateway]
    Workers --> Tools[Tool Execution Sandbox]
    Workers --> Retrieval[RAG Service]
    Retrieval --> Vector[(Vector DB)]
    Workflow --> Postgres[(Tenant Metadata DB)]
    Workers --> ObjectStore[(Artifacts / Logs)]
    Tools --> Integrations[External SaaS APIs]
    Orchestrator --> Approval[Human Approval Service]
    API --> Observability[Usage, Audit, Metrics]
```

## Repository map

- [Full architecture write-up](./docs/architecture.md)
- [ADR: Agentic workflow architecture](./docs/adr/0001-agentic-workflow-architecture.md)
- [Mermaid C4 container diagram](./diagrams/c4-container.mmd)
- [Mermaid sequence diagram](./diagrams/sequence-workflow.mmd)
- [Agent state machine](./diagrams/agentic-state-machine.mmd)
- [Structurizr DSL workspace](./diagrams/structurizr-workspace.dsl)
- [Standalone HTML architecture diagram](./diagrams/saas-agentic-workflow-architecture.html)
- [OpenAPI contract](./api/openapi.yaml)
- [AsyncAPI event contract](./api/asyncapi.yaml)

## High-level requirements

### Functional requirements

- Tenant onboarding, user management, SSO, and RBAC.
- Create, version, publish, and run agent workflow templates.
- Execute agent plans with LLM calls, retrieval, tool calls, guardrails, and approvals.
- Provide execution timeline, logs, traces, cost, and artifact history.
- Support synchronous API-triggered runs and asynchronous scheduled/event-triggered runs.
- Allow integrations through OAuth, API keys, and scoped service accounts.

### Non-functional requirements

- **Availability:** 99.9% for control plane; worker failures should not lose workflow state.
- **Scalability:** Horizontally scale workers by tenant load and queue depth.
- **Security:** Encrypt data at rest/in transit; isolate tenant data; least-privilege tool execution.
- **Compliance:** Immutable audit trail, retention controls, PII redaction, data residency options.
- **Observability:** End-to-end tracing for each run, tool call, prompt, response, and approval.
- **Cost control:** Per-tenant budgets, model routing, caching, and token accounting.

## Core design choices

- **Workflow state machine over ad-hoc loops:** Durable state enables retries, replay, approvals, and auditability.
- **LLM Gateway:** Centralizes provider routing, prompt logging, rate limits, policy checks, and cost tracking.
- **Tool sandbox:** Prevents arbitrary agent actions from directly touching production systems.
- **Event-driven workers:** Queue-backed execution decouples user traffic from long-running agent tasks.
- **Human approval checkpoints:** Required for irreversible or high-risk external side effects.
