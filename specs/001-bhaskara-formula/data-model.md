# Data Model: Fórmula de Bhaskara

**Phase 1 output** | Branch: `001-bhaskara-formula`

---

## Entities

### BhaskaraInputStep (enum)

Represents the current stage of the 3-step coefficient entry wizard.

| Variant | Meaning |
|---------|---------|
| `enteringA` | User is entering coefficient A |
| `enteringB` | User is entering coefficient B (A confirmed and valid) |
| `enteringC` | User is entering coefficient C (B confirmed) |
| `result` | Calculation complete; result or error is displayed |

---

### BhaskaraResult (sealed / discriminated union — implemented as a class with named constructors or a pair of nullable fields)

Represents the output of a Bhaskara calculation attempt.

| Field | Type | Nullable | Description |
|-------|------|----------|-------------|
| `delta` | `double` | No | Computed discriminant Δ = B² − 4AC |
| `x1` | `double?` | Yes | X' = (−B + √Δ) / 2A. Null when Δ < 0 |
| `x2` | `double?` | Yes | X" = (−B − √Δ) / 2A. Null when Δ < 0 |
| `hasRealRoots` | `bool` | No | True when Δ ≥ 0 |

---

### BhaskaraState (ChangeNotifier)

The single source of truth for the Bhaskara wizard. Exposed to the `BhaskaraScreen` widget tree via `Provider`.

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `step` | `BhaskaraInputStep` | `enteringA` | Current wizard step |
| `displayValue` | `String` | `'0'` | Current text in the input field |
| `coefficientA` | `double?` | `null` | Stored value of A after confirmation |
| `coefficientB` | `double?` | `null` | Stored value of B after confirmation |
| `result` | `BhaskaraResult?` | `null` | Computed result (non-null when step == result) |
| `errorMessage` | `String?` | `null` | Error text (A=0, or other domain error) |

---

## State Transitions

```
[enteringA] ──confirm()──► A == 0? ──yes──► [result] (errorMessage set)
                               │
                              no
                               │
                               ▼
                          [enteringB]
                               │
                          confirm()
                               │
                               ▼
                          [enteringC]
                               │
                          confirm()
                               │
                               ▼
                    calculate() is called
                    delta >= 0 → x1 & x2 set
                    delta <  0 → hasRealRoots=false
                               │
                               ▼
                           [result]

Any step ──reset()──► [enteringA] (all fields cleared)
```

---

## Validation Rules

| Rule | Trigger | Error message |
|------|---------|---------------|
| A cannot be zero | On confirm() when step == enteringA | "A não pode ser zero (equação não é do 2° grau)" |
| Empty input | On confirm() when displayValue == '0' or empty | Re-prompt (no-op; button may be disabled) |
| Delta < 0 | After calculate() | "Δ negativo: sem raízes reais" |

---

## Formatting

Results (X', X", Δ) are formatted using the same logic as `CalculatorState._formatResult`:
- Up to 10 significant digits
- Trailing zeros after the decimal point are stripped
- Exponential notation for `|value| >= 1e10` or `|value| < 1e-9`
