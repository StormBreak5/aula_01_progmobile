# Data Model: Simple Extensible Calculator

**Feature**: 001-extensible-calculator
**Date**: 2026-02-20

## Entity: CalculatorOperation (abstract)

Represents a single calculable operation. All built-in and user-defined operations implement this.

| Field / Method | Type | Notes |
|----------------|------|-------|
| `symbol` | `String` | Short button label (e.g., `+`, `÷`, `√`) |
| `label` | `String` | Descriptive name (e.g., `"Add"`, `"Square Root"`) |
| `isUnary` | `bool` | `true` → takes only current value; `false` → binary (needs two operands) |
| `execute(a, b?)` | `double` | Performs calculation; throws `CalculatorException` on invalid input |

**Validation rules**:
- `symbol` MUST be non-empty, max 4 characters.
- `execute` MUST NOT mutate any external state.
- `execute` MUST throw `CalculatorException` (not generic `Exception`) for domain errors.

**Concrete implementations (built-in)**:

| Class | isUnary | execute logic |
|-------|---------|---------------|
| `AddOperation` | false | `a + b` |
| `SubtractOperation` | false | `a - b` |
| `MultiplyOperation` | false | `a * b` |
| `DivideOperation` | false | `b == 0 → throw; else a / b` |
| `PercentOperation` | true | `a / 100` |
| `NegateOperation` | true | `-a` |
| `SquareRootOperation` | true | `a < 0 → throw; else sqrt(a)` |

---

## Entity: CalculatorOperationRegistry

Maintains the ordered list of registered operations. Notifies listeners when the list changes.

| Field | Type | Notes |
|-------|------|-------|
| `operations` | `List<CalculatorOperation>` | Ordered list; order determines button layout |
| `register(op)` | method | Appends an operation; notifies listeners |

**Validation rules**:
- Duplicate `symbol` values are silently ignored (no crash, no duplicate button).
- An operation class that throws during construction is caught and not registered.

---

## Entity: CalculatorState

Encapsulates all runtime state of the calculator. Extends `ChangeNotifier`.

| Field | Type | Default | Notes |
|-------|------|---------|-------|
| `displayValue` | `String` | `"0"` | Current value shown to user |
| `firstOperand` | `double?` | `null` | Stored after first operand entry |
| `pendingOperation` | `CalculatorOperation?` | `null` | Binary op waiting for second operand |
| `isError` | `bool` | `false` | True when last operation produced an error |
| `errorMessage` | `String` | `""` | Human-readable error description |
| `isResultState` | `bool` | `false` | True after `=` pressed; next digit starts fresh |

**State transitions**:

```
[Clear] → initial state (displayValue="0", all nulls)
[Digit input] → append to displayValue (if isResultState, reset first)
[Binary Op tap] → store firstOperand = parse(displayValue), pendingOperation = op
[= tap] → execute(firstOperand, parse(displayValue)), show result; set isResultState=true
[Unary Op tap] → execute(parse(displayValue)); show result immediately
[Error] → set isError=true, errorMessage=message, clear operands
```

---

## Entity: CalculatorException

Domain exception for invalid calculator operations.

| Field | Type | Notes |
|-------|------|-------|
| `message` | `String` | Human-readable error (e.g., `"Cannot divide by zero"`) |
