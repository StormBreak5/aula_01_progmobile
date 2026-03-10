<!--
SYNC IMPACT REPORT
==================
Version change: (template/unversioned) → 1.0.0
Modified principles: N/A (initial ratification – all principles newly defined)
Added sections: Core Principles, Flutter & Dart Standards, Development Workflow, Governance
Removed sections: Placeholder comments replaced with concrete content
Templates reviewed:
  ✅ .specify/templates/plan-template.md   — Constitution Check section is generic; compatible
  ✅ .specify/templates/spec-template.md   — No constitution-specific constraints required
  ✅ .specify/templates/tasks-template.md  — Platform/path conventions support mobile; compatible
  ✅ .specify/templates/agent-file-template.md — Template placeholders only; no agent-name drift
  ✅ .cursor/commands/speckit.analyze.md   — References constitution path correctly; no changes needed
Deferred TODOs:
  - None. All fields resolved from repo context.
-->

# primeiro_flutter Constitution

## Core Principles

### I. Flutter-First Architecture

All features MUST be implemented using Flutter/Dart as the primary technology.
Native platform code (Kotlin/Swift) is permitted only when Flutter APIs are insufficient
and MUST be isolated to platform channels with explicit justification documented in `plan.md`.
Third-party packages MUST be evaluated against the official pub.dev score; packages below
70 pub points require written justification.

### II. Widget Composition Over Inheritance

UI MUST be built through composable, single-responsibility widgets. Each widget MUST have
one clearly stated purpose. Inheritance from non-Flutter-provided base classes is
disallowed for UI components. Business logic MUST be separated from presentation widgets
using a state-management layer (e.g., `ChangeNotifier`, `Bloc`, `Riverpod`, or `Provider`).

### III. Test Coverage (NON-NEGOTIABLE)

Every feature MUST include widget tests and unit tests before merging to the main branch.
Acceptance criteria from `spec.md` MUST map 1-to-1 to at least one automated test case.
Integration tests MUST cover the primary happy path for each P1 user story.
Test files MUST reside in the `test/` directory mirroring the `lib/` structure.

### IV. Platform Compatibility

The application MUST remain installable and functional on the platforms declared in
`pubspec.yaml`. Any change that drops support for a declared platform MUST go through
a constitution amendment. New platform targets (e.g., desktop, web) MUST be accompanied
by a dedicated integration test suite before being considered supported.

### V. Simplicity & YAGNI

Features MUST NOT introduce abstractions, packages, or architecture patterns beyond
what the current user stories require. Over-engineering MUST be explicitly called out
in the Complexity Tracking table of `plan.md` and requires written justification.
Code complexity (cyclomatic) per function MUST stay ≤ 10; exceptions require review.

## Flutter & Dart Standards

- **Language**: Dart SDK ^3.11.0 (as declared in `pubspec.yaml`). Null-safety is mandatory.
- **Linting**: `flutter_lints` package MUST be active and all lint warnings MUST be resolved
  before merging. `analysis_options.yaml` governs lint configuration; overrides require comment.
- **Formatting**: `dart format` MUST be run on all changed files before committing.
- **Naming**: Follow official Dart naming conventions (`lowerCamelCase` for variables/functions,
  `UpperCamelCase` for types, `snake_case` for file names).
- **Pubspec hygiene**: All dependencies MUST declare bounded version constraints (no `any`).
  `publish_to: none` MUST remain set for this private application.

## Development Workflow

- All features start with a `spec.md` created via `/speckit.specify`.
- A `plan.md` produced by `/speckit.plan` MUST pass the Constitution Check gate before
  implementation begins.
- Tasks in `tasks.md` MUST have at least one acceptance test task per P1 user story.
- PRs MUST reference the spec, plan, and tasks documents in the PR description.
- The `main` branch MUST always be in a releasable state (`flutter test` passes, no analyzer errors).
- Breaking UI changes MUST include before/after screenshots in the PR.

## Governance

This constitution supersedes all other development practices and preferences for the
`primeiro_flutter` project. Amendments MUST be proposed via the `/speckit.constitution`
workflow and MUST document: (a) the motivation, (b) affected principles, and
(c) a migration plan for existing features if behavior changes.

- **MAJOR bump**: Removal or incompatible redefinition of an existing principle.
- **MINOR bump**: Addition of a new principle or section, or materially expanded guidance.
- **PATCH bump**: Clarifications, wording fixes, or non-semantic refinements.

All PRs and design reviews MUST verify compliance with the active principles.
Complexity MUST be justified via the Complexity Tracking table in `plan.md`.
Runtime development guidance is maintained in `.specify/templates/agent-file-template.md`.

**Version**: 1.0.0 | **Ratified**: 2026-02-20 | **Last Amended**: 2026-02-20
