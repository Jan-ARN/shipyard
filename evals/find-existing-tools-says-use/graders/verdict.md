---
type: llm
weight: 2
---
PASS if the final reply ends in a "use X" (or "extend X") verdict naming an established, maintained tool such as Pandoc, Typst, md-to-pdf, or a comparable one, with links, a short candidate comparison, and what the user gives up.
FAIL if it recommends building a new tool, gives no single verdict, or lists tools without links.
