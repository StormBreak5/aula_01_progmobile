# Widget Contract: BhaskaraScreen

**Type**: Flutter Widget / State Contract  
**Phase 1 output** | Branch: `001-bhaskara-formula`

---

## Overview

`BhaskaraScreen` is a full-page Flutter widget pushed via `Navigator.push` from the main
calculator screen when the user taps the Bhaskara button. It owns a scoped `BhaskaraState`
instance via `ChangeNotifierProvider`.

---

## Widget API

### `BhaskaraScreen` (StatelessWidget)

No constructor parameters required. `BhaskaraState` is provided by an ancestor `Provider`.

```
BhaskaraScreen
└── ChangeNotifierProvider<BhaskaraState>
    └── Consumer<BhaskaraState>
        ├── _StepIndicator         — shows current step (A / B / C / Result)
        ├── _BhaskaraDisplay       — shows current input label + displayValue or result
        └── _BhaskaraButtonGrid    — digit buttons + Confirm + Reset + Back (← navigator pop)
```

---

## State Contract: `BhaskaraState`

### Public interface

| Method | Signature | Description |
|--------|-----------|-------------|
| `inputDigit` | `void inputDigit(String digit)` | Append a digit to `displayValue` |
| `inputDecimal` | `void inputDecimal()` | Append `.` if not already present |
| `backspace` | `void backspace()` | Remove last character |
| `confirm` | `void confirm()` | Store current value and advance to next step; validates; calculates on step 3 |
| `reset` | `void reset()` | Clear all state; return to `enteringA` |

### Exposed getters (used by UI)

| Getter | Type | Description |
|--------|------|-------------|
| `step` | `BhaskaraInputStep` | Current wizard step |
| `displayValue` | `String` | Text currently shown for the active input slot |
| `coefficientA` | `double?` | Confirmed A (readable in B/C/result steps) |
| `coefficientB` | `double?` | Confirmed B (readable in C/result steps) |
| `result` | `BhaskaraResult?` | Full result object (non-null when step == result) |
| `errorMessage` | `String?` | Error text for display (A=0 / no real roots) |

---

## BhaskaraState: `confirm()` behaviour (step-by-step contract)

| Current step | Condition | Next step | Side effect |
|---|---|---|---|
| `enteringA` | parsed value == 0 | `result` | `errorMessage` = "A não pode ser zero" |
| `enteringA` | parsed value != 0 | `enteringB` | `coefficientA` = parsed; displayValue reset to '0' |
| `enteringB` | always | `enteringC` | `coefficientB` = parsed; displayValue reset to '0' |
| `enteringC` | always | `result` | Calculate delta, x1, x2; set `result` |

---

## `BhaskaraResult` value object

```dart
class BhaskaraResult {
  final double delta;
  final double? x1;     // null when delta < 0
  final double? x2;     // null when delta < 0
  final bool hasRealRoots;
}
```

---

## Navigation Contract

- `BhaskaraScreen` is pushed using `Navigator.push(context, MaterialPageRoute(...))`.
- The Bhaskara button lives in `CalculatorButtonGrid._fixedRow` (the C / ⌫ / . row).
- `BhaskaraScreen` always has a back/close button (AppBar back arrow or dedicated button)
  that calls `Navigator.pop(context)`.

---

## Display labels per step

| Step | Input label | Example display |
|---|---|---|
| `enteringA` | "Coeficiente A:" | `2` |
| `enteringB` | "Coeficiente B:" | `5` |
| `enteringC` | "Coeficiente C:" | `-3` |
| `result` (Δ ≥ 0) | "Resultado" | `Δ=49  X'=0.5  X"=-3` |
| `result` (Δ < 0) | "Resultado" | `Δ=-11  Sem raízes reais` |
| `result` (A=0) | "Erro" | `A não pode ser zero` |
