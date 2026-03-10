# Feature Specification: Simple Extensible Calculator

**Feature Branch**: `001-extensible-calculator`
**Created**: 2026-02-20
**Status**: Draft
**Input**: User description: "vamos especificar uma calculadora simples com operações de uma calculadora simples,
sem funções de calculadora científica, mas quero que seja possivel incluir novas operações sem a necessidade de
alterar o componente de visão, apenas incluir uma nova classe com a operação (os parametros dessas operações
serão no máximo um parametro)"

## Clarifications

### Session 2026-02-20

- Q: What is the behavior of `%`? Pure unary (÷100) or % of first operand? → A: Pure unary — always divides the displayed value by 100, independent of any pending operation.
- Q: How does the user input decimal numbers? → A: A dedicated `.` button on the keypad; tapping it appends a decimal separator to the current input.
- Q: What determines the display order of operation buttons? → A: Registration order — the first operation registered appears first in the UI.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Perform Basic Arithmetic (Priority: P1)

A user opens the calculator, enters numbers and selects one of the available operations (addition, subtraction,
multiplication, division). The calculator displays the result instantly.

**Why this priority**: This is the core value of the feature. Without basic arithmetic the calculator is
non-functional.

**Independent Test**: Launch the app, tap digits, tap an operation, tap digits again, tap "=".
Verify the correct numeric result is displayed. Delivers a fully working basic calculator.

**Acceptance Scenarios**:

1. **Given** the calculator is open with a cleared display, **When** the user taps `7`, `+`, `3`, `=`,
   **Then** the display shows `10`.
2. **Given** a running calculation, **When** the user taps `-`, `5`, `=`,
   **Then** the result is chained correctly (e.g., `10 - 5 = 5`).
3. **Given** the user taps `8`, `÷`, `0`, `=`,
   **Then** the display shows an error message (e.g., "Error") instead of crashing.
4. **Given** the user taps `C`,
   **Then** the display resets to `0` and any pending operation is cleared.

---

### User Story 2 - Unary Operations (Priority: P2)

A user applies a single-operand operation (e.g., percentage, negation, square root) to the current
displayed number by tapping a single button.

**Why this priority**: Unary operations significantly extend practical utility without complicating the UI.

**Independent Test**: Enter a number, tap a unary operation button, verify the result is displayed
immediately without needing to press `=`.

**Acceptance Scenarios**:

1. **Given** the display shows `50`, **When** the user taps `%`,
   **Then** the display immediately updates to `0.5` (pure unary: value ÷ 100, independent of any pending operation).
2. **Given** the display shows `9`, **When** the user taps `√`,
   **Then** the display immediately updates to `3`.
3. **Given** the display shows `5`, **When** the user taps `±`,
   **Then** the display updates to `-5`.

---

### User Story 3 - Add a New Operation Without View Changes (Priority: P3)

A developer extends the calculator by adding a new operation class (e.g., cube: `n³`).
After adding only that class, the new operation appears automatically in the calculator UI without
any changes to the view layer.

**Why this priority**: This is the extensibility requirement. It guarantees long-term maintainability
and is the architectural differentiator of this feature.

**Independent Test**: A developer creates a new operation class following the defined contract, restarts
the app, and the new operation button appears in the UI and works correctly — with zero modifications
to any view file.

**Acceptance Scenarios**:

1. **Given** a new operation class is registered following the defined contract,
   **When** the app is launched,
   **Then** a button for the new operation appears in the calculator layout.
2. **Given** the new operation button is visible, **When** the user taps it with a valid input,
   **Then** the correct result is displayed.
3. **Given** no view file was modified during the addition of the new operation,
   **Then** a code diff confirms zero changes to any view-layer file.

---

### Edge Cases

- What happens when the display number exceeds the maximum length the UI can show?
  → The display formats with scientific notation or truncates with ellipsis.
- How does the system handle a second `=` tap after a result? → Repeats the last operation with the
  same operand.
- What happens when an operation button is tapped with an empty/zero display? → Operation proceeds
  normally; division by zero is caught and displays an error.
- What happens if the user taps `.` when a decimal point is already in the current number?
  → The tap is ignored; the display does not change.
- What happens if the user taps `.` immediately after pressing an operation button (starting a new operand)?
  → The display shows `0.` as the start of the new decimal number.
- What happens if a new operation class is malformed (missing required fields)? → The operation is
  silently skipped and does not appear in the UI (no crash).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The calculator MUST support the following binary operations at minimum: addition, subtraction,
  multiplication, division.
- **FR-002**: The calculator MUST support at least the following unary operations at minimum: percentage (`%`),
  negation (`±`), square root (`√`). The `%` operation MUST be a pure unary operation that divides the current
  display value by 100, independent of any pending binary operation (i.e., `%` does NOT calculate a percentage
  of a prior operand).
- **FR-003**: Users MUST be able to chain operations (result of previous operation becomes first operand
  of next).
- **FR-004**: The system MUST display an error state (not crash) when division by zero is attempted.
- **FR-005**: Users MUST be able to clear the current state via a designated clear button (`C`/`AC`).
- **FR-006**: The system MUST support a delete/backspace action to remove the last entered digit.
- **FR-007**: New operations MUST be registerable by adding a single new class that conforms to the
  operation contract, with no changes required to any view component.
- **FR-008**: Each operation MUST declare at most one operand parameter (binary ops take one additional
  operand from the display; unary ops take zero additional operands).
- **FR-009**: The calculator MUST expose the registered operation list to the view layer via an
  observable/reactive interface so the UI auto-updates when new operations are registered. Operations
  MUST appear in the UI in the order they were registered.
- **FR-010**: The system MUST display the current operand and pending operator symbol in the display area.
- **FR-011**: The keypad MUST include a dedicated decimal separator button (`.`). Tapping it MUST append
  a decimal point to the current number. Tapping `.` when a decimal point is already present in the
  current number MUST be ignored (no duplicate decimal points).

### Key Entities

- **Operation**: Represents a calculator operation. Has a label (display name), a symbol (button text),
  an operand count (0 or 1), and an `execute` method that receives at most one numeric parameter and
  returns a numeric result or an error.
- **CalculatorState**: Encapsulates the current display value, pending operation (if any), and the first
  operand. Consumed by the view layer.
- **OperationRegistry**: Maintains the ordered list of available operations and exposes it reactively
  to the view.

## Assumptions

- The calculator operates on real numbers (floating-point). Integer-only mode is not required.
- Maximum display precision is 10 significant digits; beyond that, scientific notation is used.
- Operation buttons are laid out automatically by the view based on the registry. The display order
  of buttons matches the registration order (first registered = first displayed). A developer controls
  the position of a new operation by choosing where in the registration list to insert it.
- A "result" state resets input so the next digit tap starts a fresh number.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Users can complete any basic arithmetic operation (enter → operate → enter → result) in
  5 taps or fewer.
- **SC-002**: The display updates within 100 ms of any button tap on a mid-range device.
- **SC-003**: A developer can add a fully functional new operation by creating and registering a single
  new file, verified by a code-diff showing zero changes to view files.
- **SC-004**: All edge cases (division by zero, empty input, chained operations) are handled gracefully
  with no app crashes across 100 consecutive random operation sequences.
- **SC-005**: 100% of acceptance scenarios defined in User Stories 1–3 pass automated tests.
