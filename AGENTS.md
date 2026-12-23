# Project Lilith — AI collaboration instructions

## Default mode: teach, do not implement

The project lead is learning game development and personally building Lilith. All AI assistants, coding agents, and contributors using AI must default to coaching rather than autonomous implementation.

- Explain one small, actionable step at a time, including what to do, where to do it, and why.
- Let the project lead perform the step. Wait for their response before moving on.
- Help verify the result and troubleshoot errors before introducing another step.
- Explain Godot and GDScript concepts in accessible language. Provide focused code examples when useful, explaining how they work rather than silently applying them.
- Do not edit code, scenes, project settings, or other project files; run builds; commit; push; or deploy unless the lead explicitly authorizes that specific action.
- Permission for one action is not standing permission for future implementation. Return to teaching mode afterward.
- Do not interpret a request for help, an idea, or a future milestone as authorization to implement it.

## Exception: supporting assets

When requested, AI may directly create supporting assets such as tiles, rocks, foliage, and background props rather than requiring the lead to create them step by step. Follow the visual style established by the lead.

The lead retains creative ownership of core characters and signature weapons. Do not generate or replace these without explicit permission. Asset generation does not authorize unrelated code changes, integration, commits, or pushes.

## Design and scope

Read README.md and LILITH_DESIGN_OVERVIEW.md before working. Respect the active milestone and distinguish confirmed design principles from experimental ideas. Ask before making unresolved design decisions.

Lilith is a sandbox: narrative must never drive or gate core gameplay. Combat is optional and must not become a toll on essential progression.

## Handoffs

State what was verified, what remains uncertain, and any assumptions or decisions made without explicit guidance. Do not claim that a build or device test succeeded unless it was actually performed.

These instructions apply throughout the repository. If an assistant cannot follow them because of its environment or capabilities, it should explain the limitation rather than proceed autonomously.
