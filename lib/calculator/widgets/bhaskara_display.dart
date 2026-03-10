import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/bhaskara_state.dart';
import '../models/bhaskara_step.dart';

// ── Colours (match calculator_button_grid.dart palette) ───────────────────
const _bgDisplay = Color(0xFF0D0D1A);
const _accentPurple = Color(0xFF9B59B6);
const _accentAmber = Color(0xFFFF9F0A);
const _accentRed = Color(0xFFE74C3C);
const _textPrimary = Colors.white;

/// Displays the current wizard step label along with the active coefficient
/// input value, or the computed result / error message in the result step.
class BhaskaraDisplay extends StatelessWidget {
  const BhaskaraDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<BhaskaraState>();
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 180),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      decoration: BoxDecoration(
        color: _bgDisplay,
        borderRadius: BorderRadius.circular(16),
      ),
      child: s.step == BhaskaraInputStep.result
          ? _buildResult(s)
          : _buildInput(s),
    );
  }

  // ── Input view ────────────────────────────────────────────────────────────

  Widget _buildInput(BhaskaraState s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepIndicator(step: s.step),
        const SizedBox(height: 12),
        Text(
          _labelFor(s.step),
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          s.displayValue,
          style: const TextStyle(
            color: _textPrimary,
            fontSize: 40,
            fontWeight: FontWeight.w300,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // ── Result view ───────────────────────────────────────────────────────────

  Widget _buildResult(BhaskaraState s) {
    if (s.errorMessage != null) {
      return _buildError(s.errorMessage!);
    }
    final r = s.result!;
    return _buildSuccess(s, r);
  }

  Widget _buildError(String message) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Erro',
          style: TextStyle(
            color: _accentRed,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          message,
          style: const TextStyle(
            color: _textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w300,
          ),
        ),
      ],
    );
  }

  Widget _buildSuccess(BhaskaraState s, result) {
    final hasRoots = result.hasRealRoots as bool;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Resultado',
          style: TextStyle(
            color: _accentPurple,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        _resultRow('Δ', s.formatResult(result.delta as double), _textPrimary),
        if (hasRoots) ...[
          const SizedBox(height: 6),
          _resultRow("X'", s.formatResult(result.x1 as double), _accentAmber),
          const SizedBox(height: 6),
          _resultRow('X"', s.formatResult(result.x2 as double), _accentAmber),
        ] else ...[
          const SizedBox(height: 10),
          const Text(
            'Sem raízes reais',
            style: TextStyle(
              color: _accentAmber,
              fontSize: 20,
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      ],
    );
  }

  Widget _resultRow(String label, String value, Color valueColor) {
    return Row(
      children: [
        SizedBox(
          width: 36,
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const Text(' = ', style: TextStyle(color: Colors.grey, fontSize: 18)),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 28,
              fontWeight: FontWeight.w300,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _labelFor(BhaskaraInputStep step) => switch (step) {
    BhaskaraInputStep.enteringA => 'Coeficiente A:',
    BhaskaraInputStep.enteringB => 'Coeficiente B:',
    BhaskaraInputStep.enteringC => 'Coeficiente C:',
    BhaskaraInputStep.result => '',
  };
}

// ── Step indicator ────────────────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  final BhaskaraInputStep step;
  const _StepIndicator({required this.step});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _dot(BhaskaraInputStep.enteringA, 'A'),
        _line(),
        _dot(BhaskaraInputStep.enteringB, 'B'),
        _line(),
        _dot(BhaskaraInputStep.enteringC, 'C'),
      ],
    );
  }

  Widget _dot(BhaskaraInputStep s, String label) {
    final active = step == s;
    final done = step.index > s.index;
    final color = done
        ? _accentPurple
        : active
        ? _accentAmber
        : Colors.grey.shade700;
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _line() =>
      Expanded(child: Container(height: 2, color: Colors.grey.shade800));
}
