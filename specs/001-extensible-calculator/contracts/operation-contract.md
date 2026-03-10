# Operation Contract: CalculatorOperation

**Feature**: 001-extensible-calculator
**Date**: 2026-02-20
**Type**: Abstract Class Contract (Dart)

## Summary

This document defines the contract that every calculator operation MUST implement.
It is intentionally language-concept-level (not executable code) to remain in the
design layer. The implementation lives in `lib/calculator/operations/`.

---

## Contract: `CalculatorOperation` (abstract class)

### Required Properties

| Property | Type | Description |
|----------|------|-------------|
| `symbol` | String | Short label shown on the button (e.g., `+`, `√`, `%`). Max 4 chars. |
| `label` | String | Human-readable name (e.g., `"Add"`, `"Square Root"`). |
| `isUnary` | bool | `true` = operates on the current display value only (zero extra parameters). `false` = binary operation (requires a second operand). |

### Required Method

```
execute({required double a, double? b}) → double
```

| Parameter | When present | Description |
|-----------|-------------|-------------|
| `a` | always | The current display value (for unary) or the first stored operand (for binary). |
| `b` | binary only | The second operand (current display value when `=` is pressed). Must be `null` for unary operations. |

**Return**: The numeric result of the operation.

**Throws**: `CalculatorException` for all domain errors (division by zero, imaginary results, etc.).
MUST NOT throw generic `Exception` or `Error`.

---

## Contract Compliance Rules

1. The concrete class MUST be `final` or effectively sealed — it MUST NOT be intended for further
   subclassing.
2. `execute` MUST be pure — no side effects, no state mutation outside of the return value.
3. If `isUnary == true`, implementations MUST ignore `b` (or assert it is `null`).
4. If `isUnary == false`, implementations MUST use both `a` and `b`; if `b` is `null`, throw
   `CalculatorException("Second operand required")`.

---

## Registration Contract

To register a new operation, add exactly one entry to the registry initialization list in
`main.dart` (or an equivalent startup configuration file). No other file may be modified.

```
// Example of registration (concept — not executable):
registry.register(MyNewOperation());
```

---

## Example: Adding a Cube Operation

To add `n³` without touching any view file:

1. Create `lib/calculator/operations/cube_operation.dart` implementing `CalculatorOperation`:
   - `symbol`: `"x³"`
   - `label`: `"Cube"`
   - `isUnary`: `true`
   - `execute(a, b?)`: returns `a * a * a`
2. In `main.dart` (or startup): `registry.register(CubeOperation())`.
3. The button `x³` appears automatically in the UI.

**Files changed**: 1 new file + 1 line added to `main.dart`. Zero view changes.
