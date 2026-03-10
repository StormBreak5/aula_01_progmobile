---
description: "Task list for Fórmula de Bhaskara implementation"
---

# Tasks: Fórmula de Bhaskara

**Input**: Design documents from `specs/001-bhaskara-formula/`  
**Branch**: `001-bhaskara-formula`  
**Prerequisites**: [plan.md](plan.md) · [spec.md](spec.md) · [data-model.md](data-model.md) · [contracts/bhaskara-contract.md](contracts/bhaskara-contract.md) · [quickstart.md](quickstart.md)

**Tests**: Constitution III mandates unit tests + widget tests per P1 story. Included below.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no shared write dependencies)
- **[Story]**: Which user story this task belongs to ([US1], [US2], [US3])
- Paths follow Flutter project convention: `lib/` for source, `test/` for tests

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Create all new directories and verify the existing project compiles cleanly before changes.

- [x] T001 Create directory `test/calculator/` with subdirs `models/` and `widgets/` (mirrors `lib/calculator/` structure required by Constitution III)
- [x] T002 [P] Verify clean baseline: run `flutter analyze` and `flutter test` from repo root — confirm zero errors before any new code is added

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core data types that ALL user stories depend on. Must be complete before Phase 3+.

**⚠️ CRITICAL**: No user story work can begin until this phase is complete.

- [x] T003 [P] Create `lib/calculator/models/bhaskara_step.dart` — implement `enum BhaskaraInputStep { enteringA, enteringB, enteringC, result }` with a doc comment on each variant
- [x] T004 [P] Create `lib/calculator/models/bhaskara_result.dart` — implement `final class BhaskaraResult` with fields `final double delta`, `final double? x1`, `final double? x2`, `final bool hasRealRoots`; add a `const` named constructors `withRoots({required double delta, required double x1, required double x2})` and `noRoots({required double delta})`

**Checkpoint**: Foundation ready — enum and result value object exist, no widget code needed yet.

---

## Phase 3: User Story 1 — Inserir Coeficientes e Calcular as Raízes (Priority: P1) 🎯 MVP

**Goal**: User can open Bhaskara mode, enter A / B / C sequentially, and see Δ, X' and X" on screen.

**Independent Test**: Enter A=1, B=-5, C=6 → display must show Δ=1, X'=3, X"=2.

### Unit Tests for User Story 1

- [x] T005 [P] [US1] Create `test/calculator/models/bhaskara_state_test.dart` — write failing unit tests for the **happy path** (distinct roots): `BhaskaraState` confirm A=1, B=-5, C=6 → result.delta=1, result.x1=3, result.x2=2, result.hasRealRoots=true
- [x] T006 [P] [US1] In `test/calculator/models/bhaskara_state_test.dart` — add failing unit tests for the **double-root case**: confirm A=1, B=2, C=1 → result.delta=0, result.x1=-1, result.x2=-1, result.hasRealRoots=true
- [x] T007 [P] [US1] In `test/calculator/models/bhaskara_state_test.dart` — add failing unit tests for **digit input / backspace**: `inputDigit('5')` populates displayValue='5'; `backspace()` returns to '0'; `inputDecimal()` idempotent
- [x] T008 [P] [US1] Create `test/calculator/widgets/bhaskara_screen_test.dart` — write failing widget test: pump `BhaskaraScreen` inside `MaterialApp`, tap `1` → `✓`, tap `5` → `✓`, tap `6` → `✓`, verify text '3' (X') and '2' (X") appear on screen

### Implementation for User Story 1

- [x] T009 [US1] Create `lib/calculator/models/bhaskara_state.dart` — implement `class BhaskaraState extends ChangeNotifier` with: private fields (`_step`, `_displayValue`, `_coefficientA`, `_coefficientB`, `_result`, `_errorMessage`), public getters, `inputDigit`, `inputDecimal`, `backspace`, `confirm()` (step-advance logic per contract), `reset()`, private `_calculate()` using `dart:math` sqrt, private `_formatResult(double)` (duplicate of CalculatorState helper — 10 sig digits, strip trailing zeros)
- [x] T010 [US1] Create `lib/calculator/widgets/bhaskara_display.dart` — implement `class BhaskaraDisplay extends StatelessWidget`; uses `Consumer<BhaskaraState>` to show: (a) a step-indicator row "Coeficiente A / B / C / Resultado", (b) the current `displayValue` or formatted result (Δ=…, X'=…, X"=…), (c) error message when present — match dark-glass colour palette from `calculator_button_grid.dart`
- [x] T011 [US1] Create `lib/calculator/widgets/bhaskara_button_grid.dart` — implement `class BhaskaraButtonGrid extends StatelessWidget`; digit buttons 0-9 (reuse `_GlassBtn` style), `.`, `⌫`; a `✓ Confirmar` button (accent purple gradient); a `↺ Limpar` button (control colour); all taps dispatch to `context.read<BhaskaraState>()`
- [x] T012 [US1] Create `lib/calculator/widgets/bhaskara_screen.dart` — implement `class BhaskaraScreen extends StatelessWidget`; wraps a `ChangeNotifierProvider<BhaskaraState>(create: (_) => BhaskaraState())` around a `Scaffold` with `AppBar(title: Text('Bhaskara'), leading: BackButton())`, `BhaskaraDisplay` as body top section, `BhaskaraButtonGrid` as body bottom section
- [x] T013 [US1] Modify `lib/calculator/widgets/calculator_button_grid.dart` — add a `'Bx'` control button to the fixed row (after the `'.'` button); its `onTap` calls `Navigator.push(context, MaterialPageRoute(builder: (_) => const BhaskaraScreen()))` — wrap BhaskaraScreen import accordingly
- [x] T014 [US1] Run `flutter test test/calculator/models/bhaskara_state_test.dart` — all T005/T006/T007 tests must now PASS (green)
- [x] T015 [US1] Run `flutter test test/calculator/widgets/bhaskara_screen_test.dart` — T008 test must now PASS (green)
- [x] T016 [US1] Run `flutter analyze` and `dart format` on all new/modified files — zero lint warnings

**Checkpoint**: At this point US1 is fully functional and testable independently (`flutter run` → tap Bx → enter 1, -5, 6 → confirm → see Δ=1 X'=3 X"=2).

---

## Phase 4: User Story 2 — Delta Negativo (Priority: P2)

**Goal**: When coefficients yield Δ < 0, user sees Δ value and "Sem raízes reais" message instead of X' / X".

**Independent Test**: Enter A=1, B=0, C=1 → display must show Δ=-4 and "Sem raízes reais"; X' / X" must NOT be shown.

### Unit Tests for User Story 2

- [x] T017 [P] [US2] In `test/calculator/models/bhaskara_state_test.dart` — add failing unit tests for **no-real-roots case**: confirm A=1, B=0, C=1 → result.delta=-4, result.hasRealRoots=false, result.x1=null, result.x2=null
- [x] T018 [P] [US2] In `test/calculator/widgets/bhaskara_screen_test.dart` — add failing widget test: pump `BhaskaraScreen`, enter A=1, B=0, C=1 → confirm each → verify text "raízes reais" (or equivalent message substring) appears and no X' or X" values displayed

### Implementation for User Story 2

- [x] T019 [US2] In `lib/calculator/models/bhaskara_state.dart` (`_calculate()` method) — ensure that when `delta < 0`, `_result` is set via `BhaskaraResult.noRoots(delta: delta)` and `_result.hasRealRoots == false` (this may already be implemented from T009; confirm the branch is correct and tested)
- [x] T020 [US2] In `lib/calculator/widgets/bhaskara_display.dart` — ensure the display widget renders the "Δ negativo: sem raízes reais" message (styled with warning colour, e.g. amber/orange) when `result.hasRealRoots == false`, and does NOT render X' / X" lines
- [x] T021 [US2] Run `flutter test test/calculator/models/bhaskara_state_test.dart` — T017 must PASS
- [x] T022 [US2] Run `flutter test test/calculator/widgets/bhaskara_screen_test.dart` — T018 must PASS
- [x] T023 [US2] Run `flutter analyze` — confirm zero new warnings from US2 changes

**Checkpoint**: US1 and US2 both work. Entering A=1 B=0 C=1 shows "sem raízes reais"; A=1 B=-5 C=6 still shows X'=3 X"=2.

---

## Phase 5: User Story 3 — Limpar e Refazer o Cálculo (Priority: P3)

**Goal**: User can reset all inputs mid-flow or after a result and re-enter a new set of coefficients without leaving the Bhaskara screen.

**Independent Test**: After getting a result, tap ↺ → step indicator resets to "Coeficiente A:"; enter A=1 B=0 C=-4 → confirm → verify X'=2 X"=-2.

### Unit Tests for User Story 3

- [x] T024 [P] [US3] In `test/calculator/models/bhaskara_state_test.dart` — add failing unit tests for **reset from result state**: call confirm three times, then `reset()` → step == `enteringA`, displayValue == '0', result == null, errorMessage == null
- [x] T025 [P] [US3] In `test/calculator/models/bhaskara_state_test.dart` — add failing unit tests for **reset mid-flow** (from `enteringB`): confirm A, then `reset()` → step == `enteringA`, coefficientA == null
- [x] T026 [P] [US3] In `test/calculator/widgets/bhaskara_screen_test.dart` — add failing widget test: complete a full calculation, tap `↺ Limpar`, verify step indicator shows "Coeficiente A:" and displayValue is '0'

### Implementation for User Story 3

- [x] T027 [US3] In `lib/calculator/models/bhaskara_state.dart` — verify `reset()` clears ALL fields: `_step = BhaskaraInputStep.enteringA`, `_displayValue = '0'`, `_coefficientA = null`, `_coefficientB = null`, `_result = null`, `_errorMessage = null`, then `notifyListeners()` (likely already in T009; confirm and add test coverage)
- [x] T028 [US3] In `lib/calculator/widgets/bhaskara_button_grid.dart` — confirm `↺ Limpar` button calls `context.read<BhaskaraState>().reset()` (likely implemented in T011; verify existing button wiring is correct)
- [x] T029 [US3] Run `flutter test test/calculator/models/bhaskara_state_test.dart` — T024 and T025 must PASS
- [x] T030 [US3] Run `flutter test test/calculator/widgets/bhaskara_screen_test.dart` — T026 must PASS

**Checkpoint**: All three user stories functional and independently testable.

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Edge-case guard, code quality, A=0 validation, full-suite verification.

- [x] T031 [P] In `test/calculator/models/bhaskara_state_test.dart` — add unit test for **A=0 guard**: confirm A=0 → step == result, errorMessage contains "zero", result == null (no calculation performed)
- [x] T032 In `lib/calculator/models/bhaskara_state.dart` `confirm()` — ensure the A=0 guard sets `_step = BhaskaraInputStep.result`, `_errorMessage = 'A não pode ser zero (equação não é do 2° grau)'`, and calls `notifyListeners()` without touching B or C collection
- [x] T033 In `lib/calculator/widgets/bhaskara_display.dart` — ensure the A=0 error message is shown in the result display area (styled as error — e.g. red accent), and "↺ Limpar" button is visually prominent so the user can recover
- [x] T034 [P] Run full test suite `flutter test` — all tests must pass with zero failures
- [x] T035 [P] Run `flutter analyze` — zero errors and zero warnings across the entire project
- [x] T036 [P] Run `dart format lib/calculator/models/bhaskara_result.dart lib/calculator/models/bhaskara_step.dart lib/calculator/models/bhaskara_state.dart lib/calculator/widgets/bhaskara_screen.dart lib/calculator/widgets/bhaskara_display.dart lib/calculator/widgets/bhaskara_button_grid.dart lib/calculator/widgets/calculator_button_grid.dart` — no formatting changes should remain
- [x] T037 Manual smoke test per `quickstart.md` — A=2, B=-3, C=1 → Δ=1, X'=1, X"=0.5; A=0 → error; A=1, B=0, C=1 → sem raízes reais; back arrow returns to calculator
- [x] T038 Update `test/widget_test.dart` if it references `MyApp` (it currently does) — update to use the correct app class name `CalculatorApp` or confirm it already matches (the existing smoke test may be broken from the initial scaffold)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — start immediately
- **Foundational (Phase 2)**: Depends on Phase 1 — BLOCKS all user stories
- **US1 (Phase 3)**: Depends on Phase 2 — **write tests first (T005–T008), then implement (T009–T016)**
- **US2 (Phase 4)**: Depends on Phase 3 complete (reuses `BhaskaraState._calculate` and `BhaskaraDisplay`)
- **US3 (Phase 5)**: Depends on Phase 3 complete (`BhaskaraState.reset()` and `BhaskaraButtonGrid` already exist)
- **Polish (Phase 6)**: Depends on Phases 3, 4, 5 all complete

### User Story Dependencies

- **US1 (P1)**: No dependency on US2/US3 — implements the core wizard and all infrastructure
- **US2 (P2)**: Depends on US1 (reuses `BhaskaraState`, `BhaskaraDisplay`; only adds the no-roots rendering branch)
- **US3 (P3)**: Depends on US1 (reuses `BhaskaraState.reset()` and the `↺` button from T011)

### Within Each User Story

- Write tests first → confirm they FAIL → implement → confirm they PASS
- Models (`bhaskara_state.dart`) before widgets
- Display widget before screen widget before entry-point modification
- Run `flutter analyze` + `dart format` after each phase

### Parallel Opportunities

| Tasks that can run in parallel | Reason |
|-------------------------------|--------|
| T003 + T004 | Different files (enum vs result class) |
| T005, T006, T007, T008 | Different test group bodies in different files |
| T009 + T010 + T011 | Different files (state vs display vs button grid) |
| T017 + T018 | Different test files |
| T024 + T025 + T026 | Different test groups |
| T031 + T034 + T035 + T036 | Read-only or different files |

---

## Parallel Example: User Story 1

```text
# Write tests in parallel (different files / test groups):
Task T005: happy-path unit test in bhaskara_state_test.dart
Task T006: double-root unit test (same file, different group — series within file)
Task T008: widget test in bhaskara_screen_test.dart

# Implement models + widgets in parallel (different files):
Task T009: bhaskara_state.dart  (no widget deps)
Task T010: bhaskara_display.dart  (no state-impl deps — can stub state)
Task T011: bhaskara_button_grid.dart  (no state-impl deps — can stub)

# After T009–T012 done, entry point:
Task T013: calculator_button_grid.dart  (depends on bhaskara_screen.dart existing)
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup — create test dirs, verify baseline
2. Complete Phase 2: Foundational — enum + result value object
3. Complete Phase 3: User Story 1 — full Bhaskara happy path
4. **STOP and VALIDATE**: Run `flutter test`, `flutter analyze`, manual smoke test
5. Demo / share — core feature is usable

### Incremental Delivery

1. Setup + Foundational → skeleton ready
2. US1 → MVP: Bhaskara works for Δ ≥ 0
3. US2 → Δ < 0 handled gracefully
4. US3 → Reset flow polished
5. Polish → full quality gate

### Parallel Team Strategy

With 2+ developers (after Phase 2 complete):
- **Dev A**: T005–T009 (BhaskaraState logic and its unit tests)
- **Dev B**: T010–T012 (BhaskaraDisplay + BhaskaraButtonGrid + BhaskaraScreen widgets)
- Sync at T013 (entry point in calculator_button_grid.dart)

---

## Task Summary

| Phase | Tasks | Story | Count |
|-------|-------|-------|-------|
| Setup | T001–T002 | — | 2 |
| Foundational | T003–T004 | — | 2 |
| US1 (P1) 🎯 | T005–T016 | US1 | 12 |
| US2 (P2) | T017–T023 | US2 | 7 |
| US3 (P3) | T024–T030 | US3 | 7 |
| Polish | T031–T038 | — | 8 |
| **Total** | | | **38** |

**Parallel opportunities**: 14 tasks marked [P]  
**MVP scope**: Phases 1–3 only (T001–T016, 16 tasks)

---

## Notes

- `[P]` = different files, no incomplete dependencies — safe to parallelize
- Each user story phase is a complete, independently deployable increment
- Constitution III requires widget tests + unit tests before merging to main
- `test/widget_test.dart` (T038) may reference stale `MyApp` class — check before final test run
- Commit after each checkpoint for clean history per development workflow in constitution
