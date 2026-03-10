---
description: "Task list for Simple Extensible Calculator implementation"
---

# Tasks: Simple Extensible Calculator

**Input**: Design documents from `specs/001-extensible-calculator/`
**Prerequisites**: plan.md ✅, spec.md ✅, data-model.md ✅, contracts/ ✅, research.md ✅, quickstart.md ✅

**Tests**: Not explicitly requested — test tasks are NOT included.

**Organization**: Tasks are grouped by user story for independent implementation and testing.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (US1, US2, US3)

## Path Conventions

- Single Flutter project: `lib/`, `test/` at repository root
- All calculator code under `lib/calculator/`

---

## Phase 1: Setup

**Purpose**: Project initialization and shared infrastructure

- [x] T001 Add `provider` dependency to `pubspec.yaml` and run `flutter pub get`
- [x] T002 [P] Create directory structure: `lib/calculator/models/`, `lib/calculator/operations/`, `lib/calculator/registry/`, `lib/calculator/widgets/`
- [x] T003 [P] Configure `analysis_options.yaml` to enable strict lints (already has `flutter_lints`; verify no overrides suppress null-safety or prefer-const rules)

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core contracts and shared infrastructure that ALL user stories depend on

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [x] T004 Create abstract class `CalculatorOperation` in `lib/calculator/models/calculator_operation.dart` with properties `symbol` (String), `label` (String), `isUnary` (bool) and method `execute({required double a, double? b}) → double`
- [x] T005 [P] Create `CalculatorException` in `lib/calculator/models/calculator_exception.dart` with `message` field; extends `Exception`
- [x] T006 Create `CalculatorOperationRegistry` in `lib/calculator/registry/calculator_operation_registry.dart` as a `ChangeNotifier` holding `List<CalculatorOperation> operations`, with `register(CalculatorOperation op)` method that appends to the list and calls `notifyListeners()`; silently skip duplicates (same `symbol`)
- [x] T007 Create `CalculatorState` in `lib/calculator/models/calculator_state.dart` as a `ChangeNotifier` with fields: `displayValue` (String, default `"0"`), `firstOperand` (double?), `pendingOperation` (CalculatorOperation?), `isError` (bool), `errorMessage` (String), `isResultState` (bool)
- [x] T008 Implement all `CalculatorState` input methods: `inputDigit(String digit)`, `inputDecimal()` (guards against duplicate `.`), `clear()`, `backspace()`; call `notifyListeners()` after each mutation
- [x] T009 Implement `CalculatorState.applyBinaryOperation(CalculatorOperation op)` — stores `firstOperand` and `pendingOperation`; updates display to show operator symbol
- [x] T010 Implement `CalculatorState.computeResult()` — calls `pendingOperation.execute(a: firstOperand!, b: parsedDisplay)`, updates `displayValue`, sets `isResultState=true`; catches `CalculatorException` and sets `isError=true`, `errorMessage`
- [x] T011 Implement `CalculatorState.applyUnaryOperation(CalculatorOperation op)` — calls `op.execute(a: parsedDisplay)`, updates `displayValue` immediately; catches `CalculatorException`
- [x] T012 Wire `Provider` in `lib/main.dart`: provide both `CalculatorOperationRegistry` and `CalculatorState` via `MultiProvider`; register the 7 built-in operations in order: Add, Subtract, Multiply, Divide, Percent, Negate, SquareRoot

**Checkpoint**: Foundation ready — all user story phases can now begin

---

## Phase 3: User Story 1 — Basic Arithmetic (Priority: P1) 🎯 MVP

**Goal**: User can perform addition, subtraction, multiplication, division with digit input and see results.

**Independent Test**: Launch app, tap `7` `+` `3` `=` → display shows `10`. Tap `C` → display resets to `0`. Division by zero shows error. (No view changes needed from here.)

### Implementation for User Story 1

- [x] T013 [P] [US1] Create `AddOperation` in `lib/calculator/operations/add_operation.dart` implementing `CalculatorOperation` (`symbol: "+"`, `isUnary: false`, `execute: a + b!`)
- [x] T014 [P] [US1] Create `SubtractOperation` in `lib/calculator/operations/subtract_operation.dart` (`symbol: "−"`, `isUnary: false`, `execute: a - b!`)
- [x] T015 [P] [US1] Create `MultiplyOperation` in `lib/calculator/operations/multiply_operation.dart` (`symbol: "×"`, `isUnary: false`, `execute: a * b!`)
- [x] T016 [P] [US1] Create `DivideOperation` in `lib/calculator/operations/divide_operation.dart` (`symbol: "÷"`, `isUnary: false`; `execute`: throw `CalculatorException("Cannot divide by zero")` if `b == 0`, else `a / b!`)
- [x] T017 [US1] Create `CalculatorDisplay` widget in `lib/calculator/widgets/calculator_display.dart`; `Consumer<CalculatorState>` — shows `displayValue` or `errorMessage` when `isError` is true; also shows `pendingOperation.symbol` when set
- [x] T018 [US1] Create `CalculatorButtonGrid` widget in `lib/calculator/widgets/calculator_button_grid.dart`; `Consumer<CalculatorOperationRegistry>` — renders digit buttons (0–9), `.` button, `C`, `⌫`, `=`, and one button per registered operation in registry order; dispatches to `CalculatorState` methods
- [x] T019 [US1] Create `CalculatorScreen` widget in `lib/calculator/widgets/calculator_screen.dart`; composes `CalculatorDisplay` + `CalculatorButtonGrid` in a `Scaffold`
- [x] T020 [US1] Update `lib/main.dart` to use `CalculatorScreen` as the home widget

**Checkpoint**: User Story 1 is fully functional and independently testable — basic calculator works end-to-end

---

## Phase 4: User Story 2 — Unary Operations (Priority: P2)

**Goal**: User can tap `%`, `±`, `√` to immediately transform the current display value without pressing `=`.

**Independent Test**: Enter `9`, tap `√` → display shows `3`. Enter `50`, tap `%` → display shows `0.5`. Enter `5`, tap `±` → display shows `-5`.

### Implementation for User Story 2

- [x] T021 [P] [US2] Create `PercentOperation` in `lib/calculator/operations/percent_operation.dart` (`symbol: "%"`, `isUnary: true`, `execute: a / 100`)
- [x] T022 [P] [US2] Create `NegateOperation` in `lib/calculator/operations/negate_operation.dart` (`symbol: "±"`, `isUnary: true`, `execute: -a`)
- [x] T023 [P] [US2] Create `SquareRootOperation` in `lib/calculator/operations/square_root_operation.dart` (`symbol: "√"`, `isUnary: true`; `execute`: throw `CalculatorException("Cannot take square root of negative")` if `a < 0`, else `sqrt(a)` using `dart:math`)
- [x] T024 [US2] Verify `CalculatorButtonGrid` already routes `isUnary == true` operations to `CalculatorState.applyUnaryOperation()` (from T018); add/fix routing if missing

**Checkpoint**: Unary operations fully functional — Stories 1 & 2 independently testable

---

## Phase 5: User Story 3 — Extensible Operation Registration (Priority: P3)

**Goal**: A developer adds a new operation class + one registration line → button appears automatically, zero view changes.

**Independent Test**: Create `CubeOperation` (`symbol: "x³"`, `isUnary: true`, `execute: a*a*a`), register it in `main.dart` → restart app → `x³` button appears and works. `git diff` shows only 2 files changed: the new operation file + `main.dart`.

### Implementation for User Story 3

- [x] T025 [US3] Create example extensibility demo: `lib/calculator/operations/cube_operation.dart` implementing `CalculatorOperation` (`symbol: "x³"`, `label: "Cube"`, `isUnary: true`, `execute: a * a * a`) — serves as the canonical example for future developers
- [x] T026 [US3] Register `CubeOperation` in `lib/main.dart` after the 7 built-in operations to validate the zero-view-change extensibility contract
- [x] T027 [US3] Verify the `CalculatorOperationRegistry.register()` silently skips malformed operations: add guard in `lib/calculator/registry/calculator_operation_registry.dart` using try/catch around the registration call

**Checkpoint**: All 3 user stories independently functional

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Improvements affecting all stories, final quality pass

- [x] T028 [P] Add `dart format lib/` pass — fix any formatting violations
- [x] T029 [P] Run `flutter analyze` and resolve all warnings/errors (zero-warning policy per constitution)
- [x] T030 Update `README.md` with project overview and reference to `specs/001-extensible-calculator/quickstart.md` for developer onboarding
- [x] T031 Validate display edge cases end-to-end: display cap (10 significant digits → scientific notation), second `=` repeats last op, double `.` ignored, `0.` when decimal starts new operand after operation tap
- [x] T032 [P] Update `specs/001-extensible-calculator/quickstart.md` if any file paths changed during implementation

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: No dependencies — start immediately
- **Phase 2 (Foundational)**: Depends on Phase 1 — BLOCKS all user stories
- **Phase 3 (US1)**: Depends on Phase 2 — no dependencies on US2/US3
- **Phase 4 (US2)**: Depends on Phase 2 — no dependencies on US1/US3
- **Phase 5 (US3)**: Depends on Phase 2 — no dependencies on US1/US2
- **Phase 6 (Polish)**: Depends on all desired user stories being complete

### User Story Dependencies

- **US1 (P1)**: Independent after Phase 2 — no story cross-dependencies
- **US2 (P2)**: Independent after Phase 2 — shares `CalculatorState.applyUnaryOperation()` from T011
- **US3 (P3)**: Independent after Phase 2 — validates registry infrastructure from T006/T012

### Within Each User Story

- Operation classes → before State wiring → before Widget rendering
- Foundation (T004–T012) must be complete before any story implementation

### Parallel Opportunities

- T002, T003 (setup) can run in parallel
- T013, T014, T015, T016 (binary operation classes) can all run in parallel
- T021, T022, T023 (unary operation classes) can all run in parallel
- T025 (cube demo) + T028 (format) can run in parallel with T029 (analyze)
- US1, US2, US3 can run in parallel by different developers once Phase 2 is done

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (T004–T012)
3. Complete Phase 3: US1 (T013–T020)
4. **STOP and VALIDATE**: `flutter run` → test basic arithmetic manually
5. Deploy/demo if ready

### Incremental Delivery

1. Phase 1+2 → Foundation ready
2. Phase 3 → Basic calculator working (MVP)
3. Phase 4 → Add unary operations
4. Phase 5 → Validate extensibility contract
5. Phase 6 → Polish and ship

### Parallel Team Strategy

With 2+ developers after Phase 2:
- Developer A: Phase 3 (US1 — widgets + binary ops)
- Developer B: Phase 4 (US2 — unary ops) + Phase 5 (US3 — extensibility demo)

---

## Notes

- [P] tasks = different files, no shared state dependencies
- [Story] label maps each task to its user story for traceability
- `CalculatorButtonGrid` (T018) is the ONLY view file — it MUST NOT be modified when adding new operations
- Commit after each phase checkpoint for clean git history
- `dart format` + `flutter analyze` MUST pass before merging (constitution Principle II + Dart Standards)
