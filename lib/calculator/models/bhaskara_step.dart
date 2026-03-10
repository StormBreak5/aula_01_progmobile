/// Represents the current step in the Bhaskara coefficient-entry wizard.
///
/// The wizard progresses sequentially:
/// [enteringA] → [enteringB] → [enteringC] → [result].
///
/// Calling `reset()` on [BhaskaraState] always returns to [enteringA].
enum BhaskaraInputStep {
  /// User is entering coefficient A (the leading coefficient).
  enteringA,

  /// User is entering coefficient B (coefficient of the linear term).
  enteringB,

  /// User is entering coefficient C (the constant term).
  enteringC,

  /// Calculation complete; either roots or an error message are displayed.
  result,
}
