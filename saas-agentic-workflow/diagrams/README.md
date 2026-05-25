# Diagrams

This folder contains architecture diagrams in formats that work well on GitHub and with official design/modeling tools.

## Files

- `c4-container.mmd` — C4-style container diagram in Mermaid.
- `sequence-workflow.mmd` — workflow execution sequence diagram in Mermaid.
- `agentic-state-machine.mmd` — durable workflow state machine in Mermaid.
- `structurizr-workspace.dsl` — Structurizr DSL workspace for the C4 model.
- `saas-agentic-workflow-architecture.html` — standalone dark-themed SVG architecture diagram.

## Render options

### Mermaid

GitHub renders Mermaid diagrams directly in Markdown code fences. You can also use the Mermaid CLI:

```bash
npm install -g @mermaid-js/mermaid-cli
mmdc -i c4-container.mmd -o c4-container.svg
mmdc -i sequence-workflow.mmd -o sequence-workflow.svg
mmdc -i agentic-state-machine.mmd -o agentic-state-machine.svg
```

### Structurizr DSL

Use Structurizr Lite or the Structurizr CLI:

```bash
docker run -it --rm -p 8080:8080 -v "$PWD":/usr/local/structurizr structurizr/lite
```

Then open `http://localhost:8080` and load this workspace.
