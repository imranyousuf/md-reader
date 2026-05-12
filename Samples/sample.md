# Mermaid Markdown Sample

This file exercises Markdown rendering and Mermaid visualization.

```mermaid
flowchart LR
    File[Markdown file] --> Parser[Marked renderer]
    Parser --> Mermaid[Mermaid renderer]
    Mermaid --> Preview[Native Mac preview pane]
```

| Feature | Status |
| --- | --- |
| Markdown preview | Ready |
| Mermaid code fences | Ready |
| Bare `.mmd` diagrams | Ready |

```mermaid
stateDiagram-v2
    [*] --> Editing
    Editing --> Previewing
    Previewing --> Editing
    Previewing --> Saved
    Saved --> [*]
```
