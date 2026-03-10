# Research: Simple Extensible Calculator

**Feature**: 001-extensible-calculator
**Date**: 2026-02-20

## Decision 1: State Management Pattern

- **Decision**: `ChangeNotifier` + `Provider`
- **Rationale**: Lightest officially-supported Flutter reactive pattern — no extra dependencies beyond
  what a minimal Flutter app needs. The calculator state is simple (one active value,
  one pending op, one operand), making a complex state library unnecessary.
- **Alternatives considered**:
  - `Bloc/Cubit` — well-structured but adds boilerplate; overkill for a calculator.
  - `Riverpod` — excellent but adds an external package; violates Principle V (Simplicity & YAGNI)
    for this scope.
  - `StatefulWidget` only — does not support the extensibility requirement (view must auto-react
    to the operation registry, which lives outside the widget tree).

## Decision 2: Operation Registry Pattern

- **Decision**: A `CalculatorOperationRegistry` singleton (or `ChangeNotifier`) that holds a list
  of `CalculatorOperation` objects. The registry is populated at app startup via a static list in
  `main.dart`. The view listens to the registry and auto-rebuilds the operation buttons.
- **Rationale**: Decouples operation definitions from the view completely. Adding a new operation
  means only: (1) create a new class implementing `CalculatorOperation`, (2) add one line to the
  registry list in `main.dart`. Zero view changes.
- **Alternatives considered**:
  - Reflection/annotation scanning — not supported in Dart's AOT mode; introduces complexity.
  - Plugin/package per operation — architectural overkill for the scale described.
  - Hard-coded switch/if in view — violates FR-007 and the extensibility requirement directly.

## Decision 3: Operation Interface Design

- **Decision**: An abstract class `CalculatorOperation` with fields `symbol` (String), `label`
  (String), `isUnary` (bool), and a method `execute({required double a, double? b}) → double`.
  - Unary operations call `execute(a: currentDisplay)` (b is null).
  - Binary operations call `execute(a: firstOperand, b: currentDisplay)` when `=` is pressed.
- **Rationale**: At most one parameter (per requirement FR-008) maps cleanly to an optional `b`.
  The single abstract class keeps the contract minimal and discoverable.
- **Alternatives considered**:
  - Two separate abstract classes (`UnaryOperation`, `BinaryOperation`) — cleaner typing but
    adds indirection; a single `isUnary` flag is sufficient given the simple UI layout.

## Decision 4: Project Structure

- **Decision**: Single Flutter project, feature code in `lib/calculator/`.
- **Rationale**: The calculator *is* the app. No separate backend, no multi-module setup needed.
  Follows Principle V (Simplicity).
- **Alternatives considered**: Separate Dart package for operation contracts — premature abstraction
  for a standalone app.

## Decision 5: Error Handling

- **Decision**: Operations return `double` and throw a `CalculatorException` for invalid inputs
  (e.g., division by zero, square root of negative). The `CalculatorState` catches exceptions
  and sets an `isError` flag with an `errorMessage` string. The view displays the error message.
- **Rationale**: Keeps `execute()` return type clean (`double`), avoids `Result` types (which
  aren't idiomatic Dart without fp packages), and centralizes error display in one place.
