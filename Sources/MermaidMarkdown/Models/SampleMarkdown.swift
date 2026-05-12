enum SampleMarkdown {
    static let content = """
    # Architecture Notes

    A compact Markdown notebook with Mermaid diagrams for system sketches, flows, and handoff notes.

    ```mermaid
    flowchart TD
        A[Draft] --> B{Review}
        B -- Needs changes --> A
        B -- Approved --> C[Publish]
        C --> D[Archive]
    ```

    ## Review Loop

    ```mermaid
    sequenceDiagram
        participant Author
        participant Reviewer
        participant Notes
        Author->>Notes: Update proposal
        Reviewer->>Notes: Add comments
        Author->>Reviewer: Resolve open questions
        Reviewer-->>Author: Approve
    ```

    | Area | Owner | State |
    | --- | --- | --- |
    | Parser | Core | Stable |
    | Preview | UI | Active |
    | Export | Tools | Planned |
    """
}
