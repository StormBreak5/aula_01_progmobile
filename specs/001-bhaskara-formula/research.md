# Research: Fórmula de Bhaskara

**Phase 0 output** | Branch: `001-bhaskara-formula`

---

## Decision 1: Fitting Bhaskara into the existing `CalculatorOperation` contract

**Decision**: Do NOT try to fit Bhaskara into the existing `CalculatorOperation` interface.

**Rationale**: `CalculatorOperation.execute({required double a, double? b})` supports at most two
operands. Bhaskara requires three distinct inputs (A, B, C) collected sequentially across three
interaction steps. Forcing it into the current interface would require either:
- A hack (encoding A+B+C into two values), or
- Breaking the contract (which every other operation and the whole registry system depends on).

Either path violates Constitution Principle V (YAGNI / no over-engineering) and introduces fragile
behaviour.

**Alternatives considered**:
| Alternative | Why rejected |
|---|---|
| Encode A/B into `a`, C into `b` | Lossy — impossible to recover three independent values from two; breaks semantics |
| Extend `CalculatorOperation` with `execute3` | Breaks the interface for all existing operations; over-engineering |
| Re-use `CalculatorState` with special flags | `CalculatorState` is already complex; adding a 3-step wizard to it would violate SRP |
| New `CalculatorOperation` subclass with side-channel state | Mixes stateless computation with stateful multi-step UI — fragile |

---

## Decision 2: Implementation pattern — dedicated `BhaskaraState` + `BhaskaraScreen`

**Decision**: Implement Bhaskara as an independent, isolated module with its own `ChangeNotifier`
(`BhaskaraState`) and its own screen widget (`BhaskaraScreen`).

**Rationale**:
- Constitution Principle II mandates business logic separated from presentation via a state
  management layer (`ChangeNotifier` / Provider are already in use — no new dependency).
- Constitution Principle V (YAGNI): only introduce what's needed; a dedicated model keeps scope
  minimal and cyclomatic complexity well under ≤10 per function.
- The existing `CalculatorScreen` / `CalculatorState` remains untouched — no regression risk.
- The navigator push/pop model in Flutter is the idiomatic way to present a distinct interaction
  mode; no new routing package is needed (MaterialApp.home is the root, `Navigator.push` is
  standard Flutter Navigation 1.0 available with zero additional dependencies).

**Alternatives considered**:
| Alternative | Why rejected |
|---|---|
| Bottom sheet or dialog over the calculator | Multi-step input inside a modal is poor UX; limited vertical space for three labelled fields + result |
| Tab inside same screen | Adds a tab scaffold; more UI complexity than needed; not minimal (YAGNI) |
| Separate MaterialApp route | Overkill; push/pop is sufficient for a single extra screen |

---

## Decision 3: Entry point — a dedicated button on the calculator's fixed control row

**Decision**: Add a '🔢' (or 'Bx') button to the fixed control row (alongside C / ⌫ / .) that
pushes `BhaskaraScreen` onto the navigator.

**Rationale**: The operation button row auto-generates from the registry, but Bhaskara is not a
`CalculatorOperation` and therefore must not be in the registry. Adding it to the fixed control
row is the minimal-friction approach: one button, already styled in the codebase, zero registry
changes. Only `calculator_button_grid.dart` needs a one-line change for the navigation tap.

**Alternatives considered**:
| Alternative | Why rejected |
|---|---|
| Register as a fake operation that opens a route | Misuse of the registry; pollutes the extensible operations list with a non-computation entry |
| Floating Action Button on CalculatorScreen | Changes the screen layout; breaks the existing dark-glass aesthetic |

---

## Decision 4: State transitions inside `BhaskaraState`

**Decision**: Model Bhaskara input as a 4-state enum:
`enteringA → enteringB → enteringC → result`

Reset and re-entry always return to `enteringA`.

**Rationale**: Explicit enum state is readable, testable, and keeps each `if` branch's cyclomatic
complexity at 1. The display label changes with the step ("Enter A:", "Enter B:", "Enter C:"),
giving users clear feedback (FR-002 compliance). All math is performed in a single `calculate()`
method called when leaving `enteringC`.

---

## Decision 5: Dart math for square root

**Decision**: Use `dart:math` (`math.sqrt`) — the same package that `SquareRootOperation` already
uses.

**Rationale**: Zero new dependencies; already in the project; pub.dev score is N/A (it is an SDK
library). Complies with Constitution Principle I (Flutter-First / SDK-preferred).

---

## Decision 6: `A = 0` handling

**Decision**: Validate A immediately after the user confirms it (on entering `enteringB`). If
`A == 0`, stay in a `result`-like state and show the error message "A não pode ser zero (não é
equação do 2° grau)", without collecting B or C.

**Rationale**: Failing fast saves the user two extra input steps and maps directly to FR-007.

---

## Decision 7: Number formatting

**Decision**: Reuse `CalculatorState._formatResult` logic. Extract or duplicate the formatting
function in `BhaskaraState` (the function is private, so duplication of the 15-line helper is
acceptable; extracting it to a shared utility is a future refactor if desired). Output will use
up to 10 significant digits and strip trailing zeros.

**Rationale**: Produces consistent display between the main calculator and the Bhaskara mode.
Duplication is minimal and YAGNI-compliant (no new shared utility package needed).
