workspace "Agentic Workflow Platform for SaaS" "C4 model for a multi-tenant agentic workflow platform" {

    model {
        user = person "Business User" "Runs workflows and reviews outputs."
        builder = person "Workflow Builder" "Creates and versions agent templates."
        admin = person "Tenant Admin" "Manages SSO, users, budgets, integrations, and audit."

        llmProviders = softwareSystem "LLM Providers" "OpenAI, Anthropic, or local model providers." {
            tags "External"
        }
        externalSaas = softwareSystem "External SaaS APIs" "Slack, Gmail, Jira, Salesforce, GitHub, and internal customer APIs." {
            tags "External"
        }
        secrets = softwareSystem "Secrets Manager" "KMS-backed storage for integration credentials." {
            tags "External"
        }

        platform = softwareSystem "Agentic Workflow SaaS Platform" "Multi-tenant platform for designing, running, and auditing agentic workflows." {
            web = container "Web App" "Workflow builder, run history, approval inbox, and admin UI." "React / Next.js"
            api = container "API Gateway / BFF" "Authentication, tenant context, request validation, and idempotency." "REST / GraphQL"
            auth = container "Identity + RBAC Service" "SSO, roles, groups, permissions, and service accounts." "OIDC / SAML"
            workflow = container "Workflow Service" "Workflow definitions, versions, and run metadata." "Service"
            catalog = container "Agent Template Catalog" "Reusable templates, prompts, tool policies, and examples." "Service"
            orchestrator = container "Agent Orchestrator" "Durable run state, retries, approvals, cancellation, and compensation." "Workflow engine"
            queue = container "Event Bus / Job Queue" "Decouples orchestration from execution." "Kafka / SQS / Pub/Sub" {
                tags "Queue"
            }
            workers = container "Agent Worker Pool" "Planner, evaluator, retrieval, and tool-use execution." "Python / Node workers"
            llm = container "LLM Gateway" "Provider routing, rate limits, token accounting, policy, and logging." "Service"
            retrieval = container "RAG Service" "Chunking, embeddings, and tenant-scoped retrieval." "Service"
            sandbox = container "Tool Execution Sandbox" "Allowlisted tools, scoped credentials, side-effect controls." "Isolated runtime"
            approval = container "Human Approval Service" "Approval tasks, decisions, and timeouts." "Service"
            observability = container "Observability + Audit" "Metrics, traces, immutable audit events, and SIEM exports." "OpenTelemetry / SIEM"
            db = container "Tenant Metadata DB" "Tenants, users, workflows, runs, and steps." "PostgreSQL" {
                tags "Database"
            }
            vector = container "Vector DB" "Tenant-partitioned embeddings." "pgvector / Pinecone / Weaviate" {
                tags "Database"
            }
            artifacts = container "Artifact Store" "Logs, generated files, traces, and evidence." "S3 / GCS" {
                tags "Database"
            }
        }

        user -> web "Uses"
        builder -> web "Builds workflows"
        admin -> web "Administers tenant"
        web -> api "Calls" "HTTPS"
        api -> auth "Checks permissions"
        api -> workflow "Creates and queries workflow runs"
        api -> catalog "Manages templates"
        workflow -> db "Reads/writes"
        workflow -> orchestrator "Starts run"
        orchestrator -> queue "Enqueues tasks/events"
        queue -> workers "Delivers tasks"
        workers -> llm "Requests completions/embeddings"
        llm -> llmProviders "Routes model calls"
        workers -> retrieval "Requests context"
        retrieval -> vector "Searches"
        workers -> sandbox "Executes approved tool calls"
        sandbox -> externalSaas "Calls scoped APIs"
        sandbox -> secrets "Fetches credentials"
        orchestrator -> approval "Creates approval checkpoints"
        workers -> artifacts "Stores artifacts/logs"
        api -> observability "Emits audit events"
        orchestrator -> observability "Emits traces/events"
        workers -> observability "Emits metrics/logs"
    }

    views {
        systemContext platform "SystemContext" {
            include *
            autolayout lr
        }

        container platform "Containers" {
            include *
            autolayout lr
        }

        styles {
            element "Person" {
                shape person
                background #08427b
                color #ffffff
            }
            element "External" {
                background #999999
                color #ffffff
            }
            element "Database" {
                shape cylinder
                background #6b46c1
                color #ffffff
            }
            element "Queue" {
                shape pipe
                background #f59e0b
                color #000000
            }
        }
    }
}
