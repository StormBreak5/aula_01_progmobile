# Implementation Plan: Fórmula de Bhaskara

**Branch**: `001-bhaskara-formula` | **Date**: 2026-02-27 | **Spec**: [spec.md](spec.md)  
**Input**: Feature specification from `specs/001-bhaskara-formula/spec.md`

---

## Summary

Implement a dedicated Bhaskara (quadratic formula) mode for the Flutter calculator app. The mode
allows users to enter three coefficients (A, B, C) sequentially via a new screen, calculates the
discriminant Δ = B² − 4AC, and returns X' and X" when Δ ≥ 0, or reports "sem raízes reais" when
Δ < 0. A=0 is detected early and rejects the input.

**Technical approach** (from research.md): Bhaskara must NOT use the existing `CalculatorOperation`
interface (only unary/binary supported). Instead, implement an isolated `BhaskaraState`
(ChangeNotifier) + `BhaskaraScreen` (full page) accessed via `Navigator.push`. Entry point is a
new **Bx** button added to the fixed control row in `CalculatorButtonGrid`.

---

## Technical Context

**Language/Version**: Dart SDK ^3.11.0 (null-safety mandatory)  
**Primary Dependencies**: `flutter/material.dart`, `provider` (already in project), `dart:math` (SDK)  
**Storage**: None (no persistence; in-memory state only)  
**Testing**: `flutter_test` (widget tests + unit tests); `flutter test` command  
**Target Platform**: All platforms declared in `pubspec.yaml`  
**Project Type**: Mobile Flutter app (single project)  
**Performance Goals**: Instant response to digit input; calculation is O(1)  
**Constraints**: Cyclomatic complexity ≤ 10 per function (Constitution V); null-safety throughout  
**Scale/Scope**: 6 new files + 1 modified file; ~350-450 lines of new Dart code

---

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Flutter-First | ✅ PASS | Pure Flutter/Dart; `dart:math` from SDK; `provider` already in project (no new package) |
| II. Widget Composition | ✅ PASS | `BhaskaraScreen` → `BhaskaraDisplay` → `BhaskaraButtonGrid`; logic in `BhaskaraState` (ChangeNotifier), separated from widgets |
| III. Test Coverage | ✅ PASS | Unit tests for all `BhaskaraState` logic (all acceptance criteria → tests); widget test for P1 story; integration test path via widget test covers primary happy path |
| IV. Platform Compat | ✅ PASS | No platform-specific code; no drops of declared platforms |
| V. YAGNI | ✅ PASS | No new packages; no new routing system; no over-engineered abstractions. Complexity tracked below |

**Post-design re-check**: ✅ All still pass. The design introduces exactly what the spec requires.

---

## Complexity Tracking

> No constitution violations — no entries required.

No abstraction is introduced beyond what the user stories require. The `BhaskaraState` object is the
minimal ChangeNotifier needed to drive the 3-step wizard. No repository, no use-case layer, no
service locator.

---

## Project Structure

### Documentation (this feature)

```text
specs/001-bhaskara-formula/
├── plan.md              ← This file
├── research.md          ← Phase 0 — 7 design decisions
├── data-model.md        ← Phase 1 — entities, state transitions, validation
├── quickstart.md        ← Phase 1 — developer guide
├── contracts/
│   └── bhaskara-contract.md  ← Phase 1 — widget + state contract
└── checklists/
    └── requirements.md  ← Spec quality checklist (all pass)
```

### Source Code

```text
lib/
└── calculator/
    ├── models/
    │   ├── bhaskara_result.dart     [NEW] Value object: delta, x1, x2, hasRealRoots
    │   ├── bhaskara_step.dart       [NEW] Enum: enteringA, enteringB, enteringC, result
    │   └── bhaskara_state.dart      [NEW] ChangeNotifier: wizard logic, validation, math
    └── widgets/
        ├── bhaskara_screen.dart     [NEW] Full page: scoped Provider + AppBar + body
        ├── bhaskara_display.dart    [NEW] Step indicator + input label + value display
        ├── bhaskara_button_grid.dart [NEW] Digit pad + Confirm + Reset buttons
        └── calculator_button_grid.dart [MODIFY] Add Bhaskara 'Bx' button; tap → Navigator.push(BhaskaraScreen)

test/
└── calculator/
    ├── models/
    │   └── bhaskara_state_test.dart [NEW] Unit tests for BhaskaraState
    └── widgets/
        └── bhaskara_screen_test.dart [NEW] Widget tests for BhaskaraScreen (P1 happy path)
```

---

## Implementation Phases

### Phase A — Models (pure Dart, no Flutter deps)

**Files**: `bhaskara_result.dart`, `bhaskara_step.dart`, `bhaskara_state.dart`

Implement in this order:
1. `BhaskaraInputStep` enum (4 variants: `enteringA`, `enteringB`, `enteringC`, `result`)
2. `BhaskaraResult` value class (fields: `delta`, `x1?`, `x2?`, `hasRealRoots`)
3. `BhaskaraState` ChangeNotifier:
   - `inputDigit`, `inputDecimal`, `backspace` — same pattern as `CalculatorState`
   - `confirm()` — validates A≠0, advances step, calls `_calculate()` on step 3
   - `reset()` — return all fields to initial
   - `_calculate()` — private; computes Δ, x1, x2; sets `result`
   - `_formatResult(double)` — duplicated from `CalculatorState` (15-line helper)
   - Cyclomatic complexity ≤10 per method (guaranteed by explicit enum switch)

### Phase B — Widgets

**Files**: `bhaskara_display.dart`, `bhaskara_button_grid.dart`, `bhaskara_screen.dart`

1. `BhaskaraDisplay` — reads step + displayValue/result/errorMessage from context; one `Consumer`
2. `BhaskaraButtonGrid` — digit 0-9, `.`, `⌫`, `✓ Confirmar`, `↺ Limpar`
3. `BhaskaraScreen` — `ChangeNotifierProvider(create: (_) => BhaskaraState())` wrapping a
   `Scaffold` with AppBar (back arrow) + `BhaskaraDisplay` + `BhaskaraButtonGrid`

Style guide: reuse the same colour palette from `calculator_button_grid.dart`
(`_bgButton`, `_bgControl`, `_accentPurple`) for visual consistency.

### Phase C — Entry Point

**File**: `calculator_button_grid.dart` (one-line change in `_fixedRow` call)

Add a Bhaskara control button `'Bx'` to the fixed row (after the `.` button or as a 4th item).
Its `onTap` calls `Navigator.push(context, MaterialPageRoute(builder: (_) => const BhaskaraScreen()))`.

### Phase D — Tests

**Files**: `test/calculator/models/bhaskara_state_test.dart`,
`test/calculator/widgets/bhaskara_screen_test.dart`

Unit test groups for `BhaskaraState`:
- `inputDigit` / `inputDecimal` / `backspace` basic behaviour
- `confirm()` A=0 → error state
- `confirm()` A valid → advances to enteringB
- Full happy path: A=1, B=-5, C=6 → Δ=1, X'=3, X"=2
- Full happy path: A=1, B=2, C=1 → Δ=0, X'=X"=-1
- Delta negative: A=1, B=0, C=1 → Δ=-4, hasRealRoots=false
- `reset()` returns to enteringA with cleared fields

Widget test for `BhaskaraScreen` (P1 story):
- Pump `BhaskaraScreen` inside a `MaterialApp`
- Tap digit buttons + Confirm through A=1, B=-5, C=6
- Verify display shows X'=3 and X"=2

---

## Verification Plan

### Automated Tests

All tests run with:

```powershell
# From repo root
flutter test
```

To run only the Bhaskara tests:

```powershell
flutter test test/calculator/
```

Expected output: all tests pass, no failures.

#### Unit tests — `bhaskara_state_test.dart`

| Test case | Input | Expected state |
|-----------|-------|---------------|
| Happy path (distinct roots) | A=1, B=-5, C=6 | Δ=1, X'=3, X"=2 |
| Happy path (double root) | A=1, B=2, C=1 | Δ=0, X'=-1, X"=-1 |
| No real roots | A=1, B=0, C=1 | Δ=-4, hasRealRoots=false, x1=null |
| A=0 guard | A=0 | step=result, errorMessage set, no calculation |
| reset() | any state | step=enteringA, all fields null/default |
| backspace | displayValue='12' | displayValue='1' |
| inputDecimal twice | initial | displayValue='0.' (second call no-op) |

#### Widget tests — `bhaskara_screen_test.dart`

| Test | Steps | Assertion |
|------|-------|-----------|
| P1 happy path | Open screen, tap 1→Confirm, tap 5→Confirm (as -5 would need negate — use A=2,B=-8,C=6 or positive-only test) | Result display shows expected values |
| Back button | Open screen, tap AppBar back | Navigator pops (BhaskaraScreen not found) |
| Reset button | Enter A + confirm, tap Reset | Step indicator shows "A:" again |

### Static Analysis

```powershell
# From repo root — must produce zero errors/warnings
flutter analyze
```

### Formatting

```powershell
# Format all changed files
dart format lib/calculator/models/bhaskara_result.dart
dart format lib/calculator/models/bhaskara_step.dart
dart format lib/calculator/models/bhaskara_state.dart
dart format lib/calculator/widgets/bhaskara_screen.dart
dart format lib/calculator/widgets/bhaskara_display.dart
dart format lib/calculator/widgets/bhaskara_button_grid.dart
dart format lib/calculator/widgets/calculator_button_grid.dart
```

### Manual Smoke Test

1. Run `flutter run` on a connected device or emulator.
2. Tap **Bx** button on the calculator — Bhaskara screen must open.
3. Type `1` → **✓** → Type `5` → **✓** (negative via a negate digit entry) → `6` → **✓**  
   *Simpler positive test*: A=2, B=-3, C=1 → Δ=1, X'=1, X"=0.5
4. Verify Δ, X', X" are displayed correctly.
5. Tap **↺ Limpar** — verify screen shows "Coeficiente A:" with display `0`.
6. Type `0` → **✓** — verify error message "A não pode ser zero" is shown.
7. Type A=1 → **✓** B=0 → **✓** C=1 → **✓** — verify "Sem raízes reais" is shown.
8. Tap the AppBar back arrow — verify return to the standard calculator screen without any change.
