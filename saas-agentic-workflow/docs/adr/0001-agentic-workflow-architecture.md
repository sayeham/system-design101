# ADR 0001: Use durable orchestration for agentic SaaS workflows

## Status

Accepted

## Context

Agentic workflows are long-running, probabilistic, and can include external side effects. A naive implementation could run everything inside a single API request or a single background worker loop. That approach becomes risky when workflows need retries, approvals, auditability, cancellation, or replay.

## Decision

Use a durable Agent Orchestrator that persists workflow run state and emits tasks to a queue-backed Agent Worker Pool. All model calls, tool calls, approvals, and state transitions are recorded with correlation IDs.

## Consequences

### Positive

- Workflow runs survive process restarts and worker failures.
- Users can inspect run timelines and artifacts.
- High-risk tool calls can pause for human approval.
- Failed steps can be retried or resumed safely.
- Auditors can inspect model/tool decisions after the fact.

### Negative

- More services and data model complexity.
- Requires careful idempotency for queue processing and external side effects.
- Requires versioned workflow definitions so historical runs remain reproducible.

## Alternatives considered

### Single synchronous API request

Rejected because workflows can exceed request timeouts and require approvals.

### Single background job with in-memory state

Rejected because failures lose state and make audits difficult.

### Fully managed workflow engine only

Possible for production, but this design keeps the architecture vendor-neutral. Temporal, AWS Step Functions, Google Workflows, Azure Durable Functions, or Netflix Conductor could implement the orchestrator role.
