# Architecture: Agentic Workflow Platform for SaaS

## 1. Context

A SaaS company wants to offer agentic automation to its customers. Customers define workflows that combine LLM reasoning, retrieval, tool use, external integrations, and human approval.

The system has two planes:

- **Control plane:** Tenant management, workflow design, template publishing, RBAC, billing, configuration, audit browsing.
- **Execution plane:** Durable orchestration of workflow runs, agent workers, model calls, retrieval, tool execution, and event processing.

## 2. Personas

- **Business user:** Starts workflows, reviews results, approves risky steps.
- **Workflow builder:** Creates templates, prompts, tools, policies, and test cases.
- **Tenant admin:** Manages users, SSO, budgets, audit, integrations, and data policies.
- **Platform operator:** Operates reliability, cost, abuse prevention, provider health, and incident response.

## 3. System components

### Web App

- Workflow builder UI.
- Run history and trace explorer.
- Approval inbox.
- Admin settings, integrations, billing, and analytics.

### API Gateway / BFF

- Authenticates requests.
- Enforces tenant context and RBAC.
- Provides a stable API for UI and external customers.
- Performs request validation and idempotency handling.

### Identity and RBAC Service

- SAML/OIDC SSO support.
- Organization, workspace, role, group, and permission model.
- Tenant-scoped API keys and service accounts.

### Workflow Service

- Stores workflow definitions and versions.
- Validates workflow graphs.
- Creates workflow run records.
- Exposes run status, timeline, and artifact references.

### Agent Orchestrator

- Owns durable run state.
- Expands workflow steps into executable tasks.
- Persists state transitions.
- Handles retries, timeouts, compensation, approvals, and cancellation.

### Agent Worker Pool

- Pulls tasks from queue.
- Executes planner, evaluator, retriever, and tool-use steps.
- Emits run events and metrics.
- Scales horizontally by queue depth and tenant priority.

### LLM Gateway

- Routes requests to OpenAI, Anthropic, local models, or fallback providers.
- Applies provider-specific retries, rate limits, and circuit breakers.
- Redacts sensitive fields where required.
- Tracks tokens, latency, model, prompt hash, and cost per tenant.

### Retrieval Service

- Ingests documents with tenant isolation.
- Chunks, embeds, indexes, and retrieves relevant context.
- Stores embeddings in tenant-partitioned vector indexes.

### Tool Execution Sandbox

- Executes tool calls with explicit allowlists and scoped credentials.
- Separates read-only tools from mutating tools.
- Requires approval tokens for high-risk actions.
- Records input, output, side effects, and external request IDs.

### Human Approval Service

- Creates approval tasks for users or groups.
- Supports approve, reject, request changes, and timeout policies.
- Resumes the orchestrator after decision.

### Observability and Audit

- Immutable audit events for workflow definition changes, executions, model calls, tool calls, approvals, and admin actions.
- Metrics: run success rate, latency, queue depth, tool error rate, token cost, provider errors.
- Distributed traces across API, orchestration, workers, tools, and model calls.

## 4. Data model

Important entities:

- `Tenant`: customer organization.
- `User`: member of a tenant.
- `Role`: permission bundle.
- `IntegrationConnection`: OAuth/API-key connection metadata.
- `WorkflowTemplate`: logical workflow definition.
- `WorkflowVersion`: immutable version of a workflow graph.
- `WorkflowRun`: one execution instance.
- `RunStep`: step state, attempts, inputs, outputs, timings.
- `AgentMessage`: planner/tool/model messages with redaction metadata.
- `ToolInvocation`: tool name, input, output, approval status, side-effect metadata.
- `ApprovalRequest`: human review task.
- `Artifact`: generated files, reports, extracted data, or final outputs.
- `AuditEvent`: immutable security and compliance event.

## 5. Agentic execution flow

1. User starts a workflow from the UI or API.
2. API Gateway authenticates the user and resolves tenant context.
3. Workflow Service validates inputs and creates a `WorkflowRun`.
4. Agent Orchestrator persists initial state and enqueues first tasks.
5. Agent Worker pulls a task from the queue.
6. Worker requests context from Retrieval Service if needed.
7. Worker calls LLM Gateway for planning or generation.
8. Worker proposes tool calls.
9. Tool Sandbox validates policy, credentials, and risk level.
10. If high-risk, Human Approval Service creates an approval task.
11. After approval, Tool Sandbox executes the action and emits result events.
12. Orchestrator advances state until success, failure, cancellation, or timeout.
13. UI shows run timeline, artifacts, metrics, and audit trail.

## 6. Scaling strategy

- API and Web are stateless and horizontally scalable.
- Orchestrator uses durable state and optimistic locking to avoid duplicate step transitions.
- Workers scale independently by queue partition, tenant tier, and task type.
- Queue topics can be split by workload: `planning`, `retrieval`, `tool-call`, `approval-resume`, `evaluation`.
- LLM Gateway uses model/provider pools, rate-limit buckets, and backpressure.
- Vector DB can partition by tenant or by workspace depending on tenant size.

## 7. Reliability strategy

- Idempotency keys for run creation and external mutating tools.
- Exactly-once effect pattern for external side effects: store intent, request approval, execute once, record external ID.
- Retries with exponential backoff for transient tool/model errors.
- Dead-letter queues for poisoned tasks.
- Run state snapshots allow replay and debugging.
- Circuit breakers per LLM provider and per integration.

## 8. Security strategy

- Tenant ID is mandatory on all data and events.
- Row-level security or tenant-specific schemas for metadata DB.
- Separate encryption keys per tenant for sensitive secrets and artifacts.
- Tool credentials are stored in a secrets manager, never in workflow definitions.
- Prompt and model logs support redaction policies.
- Mutating tool calls require explicit policies and optional approvals.
- Sandbox egress allowlists restrict external destinations.
- Admin/audit APIs require elevated permissions and strong authentication.

## 9. Cost management

- Token budget per tenant, workflow, and run.
- Model routing policies: cheap model for classification, stronger model for complex planning.
- Prompt/result caching for deterministic or repeated retrieval tasks.
- Usage dashboards and budget alerts.
- Queue throttling when a tenant exceeds limits.

## 10. Observability

Each workflow run should have a correlation ID propagated through:

- API request.
- Orchestrator state transitions.
- Queue messages.
- Worker logs.
- LLM Gateway calls.
- Tool Sandbox invocations.
- Audit events.

Recommended metrics:

- Workflow run count by status.
- P50/P95/P99 run duration.
- Step retry count.
- Queue depth and age.
- Tool success/failure rate.
- Provider latency and error rate.
- Token usage and estimated cost.
- Approval wait time.

## 11. Trade-offs

### Stateful orchestrator vs simple worker loop

- Stateful orchestration is more complex, but it enables retries, audit, approvals, cancellation, replay, and deterministic run timelines.

### Central LLM Gateway vs direct model calls from workers

- Gateway adds operational complexity and latency, but centralizes policy, cost, provider routing, observability, and rate limits.

### Tenant-partitioned vector stores vs shared index

- Shared indexes are simpler and cheaper, but tenant partitioning gives stronger isolation and easier deletion/data residency controls.

### Human approval for risky actions

- Adds latency, but reduces blast radius and makes enterprise adoption easier.

## 12. Future improvements

- Workflow simulation and dry-run mode.
- Offline evaluation harness for agent quality.
- Prompt/version A/B testing.
- Multi-agent collaboration patterns.
- Customer-managed keys.
- Regional execution plane for data residency.
- Marketplace for verified tool connectors and workflow templates.
