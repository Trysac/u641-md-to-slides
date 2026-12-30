# Static HTML slide generation with progressive enhancement

Status: accepted (generated, pending human review)

## Context

The tool must produce a single HTML file that works offline, supports keyboard navigation, and handles Markdown with speaker notes and local images.

## Decision

Use Kramdown for Markdown conversion, embed all CSS and JavaScript inline, embed local images as data URIs, and implement slide splitting with fenced-code awareness. The presentation mode is enabled by JavaScript, which adds a class to the body; without JavaScript, all slides are stacked.

## Consequences

The generated HTML is self-contained and secure by default. Local image paths are validated against a source directory to prevent path traversal. The output is deterministic, aiding tests and reproducibility.
